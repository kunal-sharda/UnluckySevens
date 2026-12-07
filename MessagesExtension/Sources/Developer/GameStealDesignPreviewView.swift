#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Local visual trial. The Core result is computed only after a pick and is never published.
struct GameStealDesignPreviewView: View {
    let isKnight: Bool
    let motionPolicy: GameMotionPolicy
    @State private var spread = false
    @State private var selected: Int?
    @State private var revealed: ResourceV1?
    @State private var flip = false
    @State private var delivered = false
    @State private var finished = false
    @State private var errorText: String?

    private var sample: GameStealPreviewSample { GameStealPreviewSample.make(isKnight: isKnight) }
    private var count: Int { min(sample.handCount, 5) }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(finished ? 0 : 0.62)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                if !finished {
                    VStack(spacing: 8) {
                        Text(revealed == nil ? "Choose a card" : "You took \(revealed!.rawValue)")
                            .font(GameTheme.titleFont)
                            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        if revealed == nil {
                            Text("From \(sample.name)")
                                .font(.subheadline)
                                .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                        }
                    }
                    .offset(y: -150)
                    .opacity(delivered ? 0 : 1)

                    ForEach(0..<count, id: \.self) { index in
                        card(index: index, size: geometry.size)
                    }
                    if let errorText {
                        Text(errorText).foregroundStyle(.white).offset(y: 150)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("uls.preview.steal")
            .accessibilityValue(finished ? "finished" : (revealed != nil && flip ? "revealed" : "choosing"))
            .task {
                withAnimation(motionPolicy.resolvedAnimation(.easeOut(duration: 0.48))) { spread = true }
            }
            .task(id: selected) {
                guard selected != nil else { return }
                do {
                    try await Task.sleep(for: .milliseconds(motionPolicy.animatesSpatialMotion ? 240 : 0))
                    revealed = try sample.resource()
                    withAnimation(motionPolicy.resolvedAnimation(.easeInOut(duration: 0.42))) { flip = true }
                    try await Task.sleep(for: .milliseconds(2200))
                    withAnimation(motionPolicy.resolvedAnimation(.easeInOut(duration: 0.55))) { delivered = true }
                    try await Task.sleep(for: .milliseconds(motionPolicy.animatesSpatialMotion ? 600 : 100))
                    withAnimation(motionPolicy.resolvedAnimation(.easeOut(duration: 0.2))) { finished = true }
                } catch is CancellationError {
                    return
                } catch {
                    errorText = "Couldn’t preview this steal."
                }
            }
        }
    }

    private func card(index: Int, size: CGSize) -> some View {
        let position = CGFloat(index) - CGFloat(count - 1) / 2
        let chosen = selected == index
        let spatial = motionPolicy.animatesSpatialMotion
        let cardSize = CGSize(width: 78, height: 104)
        return Button {
            guard selected == nil else { return }
            withAnimation(motionPolicy.resolvedAnimation(.easeOut(duration: 0.24))) { selected = index }
        } label: {
            ZStack {
                cardBack
                    .opacity(chosen && flip ? 0 : 1)
                if chosen, let revealed {
                    GameTabletopPortraitCardView(face: .resource(revealed), size: cardSize)
                        .rotation3DEffect(.degrees(spatial ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                        .opacity(flip ? 1 : 0)
                }
            }
            .frame(width: cardSize.width, height: cardSize.height)
            .rotation3DEffect(.degrees(chosen && flip && spatial ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            .shadow(color: .black.opacity(0.22), radius: 3, y: 3)
        }
        .buttonStyle(StealPreviewCardButtonStyle())
        .disabled(selected != nil)
        .accessibilityLabel(chosen && flip ? "Stolen \(revealed?.rawValue ?? "resource")" : "Face-down card \(index + 1)")
        .accessibilityIdentifier("uls.preview.steal.card.\(index)")
        .rotationEffect(.degrees(chosen ? 0 : (spread && spatial ? Double(position) * 8 : 0)))
        .scaleEffect(delivered && chosen && spatial ? 0.58 : 1)
        .offset(x: chosen ? 0 : (spread || !spatial ? position * 53 : 0),
                y: delivered && chosen && spatial ? size.height / 2 - 110 : (chosen && spatial ? -20 : abs(position) * (spatial ? 8 : 0)))
        .opacity(delivered ? 0 : (selected != nil && !chosen ? 0 : 1))
        .zIndex(chosen ? 10 : Double(index))
    }

    private var cardBack: some View {
        RoundedRectangle(cornerRadius: 11)
            .fill(GamePhysicalTurnPalette.nameTileFill)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(GamePhysicalTurnPalette.nameTileInk.opacity(0.48), lineWidth: 1)
                    .padding(5)
            }
            .overlay {
                RobberIdentityMark().frame(width: 24, height: 38).opacity(0.85)
            }
    }
}

private struct StealPreviewCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

private struct GameStealPreviewSample {
    let state: CoreGameStateV1
    let intent: TurnIntentV1
    let victim: String
    var name: String { PlayerPseudonymResolver.displayName(for: victim, in: state) }
    var handCount: Int { state.visibleResourceHands(for: "host").first(where: { $0.player == victim })?.totalCount ?? 0 }

    func resource() throws -> ResourceV1? {
        let after = try apply(intent: intent, to: state, actor: "host")
        let beforeHand = state.resourcesByPlayer["host"] ?? .zero
        let afterHand = after.resourcesByPlayer["host"] ?? .zero
        return [ResourceV1.wood, .brick, .sheep, .wheat, .ore].first {
            afterHand.count(for: $0) == beforeHand.count(for: $0) + 1
        }
    }

    static func make(isKnight: Bool) -> Self {
        let id = isKnight ? "turn-after-roll" : "robber-victim-action"
        let state = UXTestFixtures.all.first(where: { $0.id == id })!.state
        if isKnight {
            for tile in state.legalKnightMoveTilesForDevCard(for: "host") {
                if let victim = state.legalKnightVictims(for: tile, actor: "host").first {
                    return Self(state: state, intent: .playKnight(tileID: tile, victimPlayer: victim), victim: victim)
                }
            }
        } else if let victim = state.turnState?.eligibleStealVictims.first {
            return Self(state: state, intent: .selectStealVictim(victimPlayer: victim), victim: victim)
        }
        preconditionFailure("Steal preview requires a legal victim with resource cards")
    }
}
#endif

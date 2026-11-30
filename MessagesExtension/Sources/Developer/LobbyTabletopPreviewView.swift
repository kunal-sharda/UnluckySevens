#if DEBUG
import SwiftUI
import ULS_CoreGame

/// Visual checkpoint only. Never publishes lobby changes or starts a match.
struct LobbyTabletopPreviewView: View {
    let model: LobbyScreenModel
    let boardStrategy: BoardGenStrategyV1
    let settings: () -> Void
    let tutorial: () -> Void
    let games: () -> Void
    @State private var showsRobber = false

    private var localName: String {
        model.participants.first(where: \.isLocalActor)?.displayName ?? "Kunal"
    }

    private var guests: [String] {
        model.participants.filter { !$0.isLocalActor }.map(\.displayName)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                ZStack {
                    Text("Unlucky\nSevens")
                        .font(.system(size: 30, weight: .bold, design: .serif))
                        .tracking(-0.6)
                        .lineSpacing(-5)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(GameTheme.surface)
                        .frame(width: 220, height: 100)
                        .background(GameTheme.felt.opacity(0.55), in: RoundedRectangle(cornerRadius: 14))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(GameTheme.surfaceRaised.opacity(0.62), lineWidth: 1)
                        }
                        .accessibilityLabel("Unlucky Sevens")
                        .onLongPressGesture { showsRobber.toggle() }
                        .accessibilityValue(showsRobber ? "With robber" : "Without robber")
                        .accessibilityIdentifier("uls.lobbyPreview.title")
                    HStack {
                        utility("Player Record", symbol: "chart.bar.xaxis", action: games)
                        Spacer()
                        utility("Settings", symbol: "gearshape.fill", action: settings)
                            .accessibilityIdentifier("uls.lobbyPreview.settings")
                    }
                }
                .frame(height: 100)

                Color.clear.frame(height: 32)

                table
                    .frame(height: min(geometry.size.width + 16, geometry.size.height - 308))

                Spacer(minLength: 16)

                VStack(spacing: 12) {
                    Button("Start Game") {}
                        .font(GameTheme.headingFont)
                        .frame(width: 252, height: 52)
                        .background(GamePhysicalTurnPalette.nameTileFill, in: RoundedRectangle(cornerRadius: 10))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(GameTheme.surface.opacity(0.25), lineWidth: 1)
                        }
                        .accessibilityHint("Visual preview only")
                        .accessibilityIdentifier("uls.lobbyPreview.start")

                    Button(action: tutorial) {
                        Text("Tutorial")
                            .font(GameTheme.metaFont.weight(.semibold))
                            .frame(width: 180, height: 44)
                            .background(GameTheme.feltRaised, in: RoundedRectangle(cornerRadius: 8))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(GameTheme.surface.opacity(0.25), lineWidth: 1)
                            }
                    }
                    .accessibilityIdentifier("uls.lobbyPreview.tutorial")
                }

                Color.clear.frame(height: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
        .background(GameTheme.appBackground.ignoresSafeArea())
        .dynamicTypeSize(.large)
    }

    private var table: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width - 48, geometry.size.height - 68)
            let tableHeight = side
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            ZStack {
                CocktailTableTop(renderModel: CocktailLobbyTableScene(model: model, boardStrategy: boardStrategy).boardModel)
                    .frame(width: side, height: tableHeight)
                    .position(center)

                if showsRobber {
                    LobbyPreviewHoppingRobber(travelDistance: side * 0.64)
                        .position(x: center.x - side * 0.32, y: center.y - tableHeight / 2 - 23)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                nameplate(guests.first ?? "Maya")
                    .position(x: center.x, y: center.y - tableHeight / 2 + 22)
                nameplate(guests.dropFirst().first ?? "Theo")
                    .position(x: center.x - side / 2 + 2, y: center.y)
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(GameTheme.ink)
                    .frame(width: 44, height: 44)
                    .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityLabel("Open fourth seat")
                    .position(x: center.x + side / 2 - 2, y: center.y)
                HStack(spacing: 8) {
                    Text(localName)
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .semibold))
                }
                .font(GameTheme.metaFont.weight(.semibold))
                .foregroundStyle(GameTheme.ink)
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(GameTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(GameTheme.surface, lineWidth: 1)
                }
                .accessibilityLabel("\(localName), your name, edit preview")
                .position(x: center.x, y: center.y + tableHeight / 2 + 8)
            }
        }
    }

    private func nameplate(_ name: String) -> some View {
        Text(name)
            .font(GameTheme.chipFont)
            .foregroundStyle(GameTheme.ink)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(GameTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 7))
            .overlay {
                RoundedRectangle(cornerRadius: 7)
                    .stroke(GameTheme.surface, lineWidth: 1)
            }
    }

    private func utility(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(GameTheme.surfaceRaised)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}

/// The timeline invalidates only the small ornament, never the SpriteKit board.
private struct LobbyPreviewHoppingRobber: View {
    let travelDistance: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var startedAt = Date()
    @State private var isVisible = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || !isVisible)) { timeline in
            let phase = reduceMotion || !isVisible
                ? 0 : timeline.date.timeIntervalSince(startedAt).truncatingRemainder(dividingBy: 12)
            let outward = hopSequence(elapsed: phase - 1)
            let homeward = hopSequence(elapsed: phase - 7)
            let travel = outward.travel - homeward.travel
            let lift = outward.lift + homeward.lift
            RobberIdentityMark()
                .frame(width: 36, height: 56)
                .shadow(color: GameTheme.trayShadow, radius: 3, y: 3)
                .rotationEffect(.degrees(3 * (outward.lift - homeward.lift)), anchor: .bottom)
                .offset(x: travelDistance * travel, y: -8 * lift)
        }
        .frame(width: 36, height: 56)
        .onAppear {
            startedAt = Date()
            isVisible = true
        }
        .onDisappear { isVisible = false }
        .onChange(of: scenePhase) { _, phase in
            isVisible = phase == .active
            if isVisible { startedAt = Date() }
        }
    }

    private func hopSequence(elapsed: Double) -> (travel: Double, lift: Double) {
        let step = min(max(elapsed / 0.6, 0), 6)
        let landedSteps = floor(step)
        let flight = min((step - landedSteps) / 0.7, 1)
        return ((landedSteps + flight) / 6, sin(flight * .pi))
    }
}
#endif

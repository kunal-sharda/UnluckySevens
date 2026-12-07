import SwiftUI
import ULS_CoreGame

/// A private presentation of an accepted steal, never a resource-selection interface.
struct GameStealCardView: View {
    let presentation: GameStealPresentation
    let motionPolicy: GameMotionPolicy
    let onChoose: () -> Void
    let onFinish: () -> Void
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var spread = false
    @State private var selected: Int?
    @State private var flip = false
    @State private var delivered = false

    private var resource: ResourceV1? {
        if case let .revealed(resource) = presentation.phase { return resource }
        return nil
    }
    private var canChoose: Bool {
        switch presentation.phase {
        case .choosing, .failed: true
        default: false
        }
    }
    private var heading: String {
        if flip, let resource { return "You took \(resource.rawValue)" }
        if case .sending = presentation.phase { return "Taking a card…" }
        return "Choose a card"
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.62).ignoresSafeArea().contentShape(Rectangle())
                VStack(spacing: 8) {
                    Text(heading).font(GameTheme.titleFont)
                    if resource == nil {
                        Text("From \(presentation.victimName)")
                            .font(.subheadline)
                            .foregroundStyle(GamePhysicalTurnPalette.secondaryText)
                    }
                }
                .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .offset(y: -150)
                .opacity(delivered ? 0 : 1)

                ForEach(0..<presentation.cardCount, id: \.self) { index in
                    card(index: index, size: geometry.size)
                }
                if case .failed = presentation.phase {
                    Text("Couldn’t send. Tap a card to try again.")
                        .font(.subheadline).foregroundStyle(.white)
                        .multilineTextAlignment(.center).padding(.horizontal, 24).offset(y: 125)
                }
                if flip && (voiceOver || motionPolicy.skipsAppAuthoredMotion) {
                    Button("Continue", action: onFinish)
                        .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                        .offset(y: 125)
                        .accessibilityIdentifier("uls.steal.continue")
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityIdentifier("uls.steal")
            .accessibilityValue(flip ? "revealed" : (canChoose ? "choosing" : "sending"))
            .task {
                withAnimation(motionPolicy.resolvedAnimation(.easeOut(duration: 0.48))) { spread = true }
            }
            .onChange(of: presentation.phase) { _, phase in
                if case .failed = phase { selected = nil }
            }
            .task(id: resource) {
                guard resource != nil else { return }
                do {
                    try await Task.sleep(for: .milliseconds(motionPolicy.animatesSpatialMotion ? 240 : 0))
                    withAnimation(motionPolicy.resolvedAnimation(.easeInOut(duration: 0.42))) { flip = true }
                    // Screen-reader users and Skip Animations can read the receipt at their own pace.
                    guard !voiceOver, !motionPolicy.skipsAppAuthoredMotion else { return }
                    try await Task.sleep(for: .milliseconds(2200))
                    withAnimation(motionPolicy.resolvedAnimation(.easeInOut(duration: 0.55))) { delivered = true }
                    try await Task.sleep(for: .milliseconds(motionPolicy.animatesSpatialMotion ? 600 : 100))
                    onFinish()
                } catch { /* Removing the presentation cancels its motion. */ }
            }
        }
    }

    private func card(index: Int, size: CGSize) -> some View {
        let position = CGFloat(index) - CGFloat(presentation.cardCount - 1) / 2
        let chosen = selected == index
        let spatial = motionPolicy.animatesSpatialMotion
        let cardSize = CGSize(width: 78, height: 104)
        return Button {
            guard canChoose, selected == nil else { return }
            withAnimation(motionPolicy.resolvedAnimation(.easeOut(duration: 0.24))) { selected = index }
            onChoose()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 11)
                    .fill(GamePhysicalTurnPalette.nameTileFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(GamePhysicalTurnPalette.nameTileInk.opacity(0.48), lineWidth: 1)
                            .padding(5)
                    }
                    .overlay { RobberIdentityMark().frame(width: 24, height: 38).opacity(0.85) }
                    .opacity(chosen && flip ? 0 : 1)
                if chosen, let resource {
                    GameTabletopPortraitCardView(face: .resource(resource), size: cardSize)
                        .rotation3DEffect(.degrees(spatial ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                        .opacity(flip ? 1 : 0)
                }
            }
            .frame(width: cardSize.width, height: cardSize.height)
            .rotation3DEffect(.degrees(chosen && flip && spatial ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            .shadow(color: .black.opacity(0.22), radius: 3, y: 3)
        }
        .buttonStyle(GameStealCardButtonStyle())
        .disabled(!canChoose || selected != nil)
        .accessibilityLabel(chosen && flip ? "Stolen \(resource?.rawValue ?? "resource")" : "Face-down card \(index + 1)")
        .accessibilityHint(canChoose ? "Take one random resource." : "")
        .accessibilityIdentifier("uls.steal.card.\(index)")
        .rotationEffect(.degrees(chosen ? 0 : (spread && spatial ? Double(position) * 8 : 0)))
        .scaleEffect(delivered && chosen && spatial ? 0.58 : 1)
        .offset(x: chosen ? 0 : (spread || !spatial ? position * min(53, (size.width - 100) / 4) : 0),
                y: delivered && chosen && spatial ? size.height / 2 - 110 : (chosen && spatial ? -20 : abs(position) * (spatial ? 8 : 0)))
        .opacity(delivered ? 0 : (selected != nil && !chosen ? 0 : 1))
        .accessibilityHidden(selected != nil && !chosen)
        .zIndex(chosen ? 10 : Double(index))
    }
}

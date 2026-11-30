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
    private let seatFace = Color(red: 0.95, green: 0.94, blue: 0.90)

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
                        .accessibilityLabel("Unlucky Sevens")
                        .onLongPressGesture { showsRobber.toggle() }
                        .accessibilityValue(showsRobber ? "With robber" : "Without robber")
                        .accessibilityIdentifier("uls.lobbyPreview.title")
                    HStack {
                        utility("Player Record", symbol: "chart.bar.xaxis", action: games)
                        Spacer()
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

                    HStack(spacing: 12) {
                        secondaryAction("Tutorial", symbol: "book.closed", action: tutorial)
                            .accessibilityIdentifier("uls.lobbyPreview.tutorial")
                        secondaryAction("Settings", symbol: "gearshape", action: settings)
                            .accessibilityIdentifier("uls.lobbyPreview.settings")
                    }
                    .frame(width: 252)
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
                LobbyPreviewOceanTable(renderModel: CocktailLobbyTableScene(model: model, boardStrategy: boardStrategy).boardModel)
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
                    .background(seatFace, in: RoundedRectangle(cornerRadius: 8))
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
                .background(seatFace, in: RoundedRectangle(cornerRadius: 8))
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
            .background(seatFace, in: RoundedRectangle(cornerRadius: 7))
    }

    private func secondaryAction(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: symbol)
                .font(GameTheme.metaFont.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(GameTheme.feltRaised, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(GameTheme.surface.opacity(0.25), lineWidth: 1)
                }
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

/// Deepen the native blue sea with a translucent tint; preserve tile art and table geometry.
private struct LobbyPreviewOceanTable: View {
    let renderModel: GameBoardRenderModel

    var body: some View {
        CocktailTableTop(renderModel: renderModel)
            .overlay {
                Color(red: 0.08, green: 0.18, blue: 0.29)
                    .opacity(0.28)
                    .mask {
                        Canvas { context, size in
                            let layout = GameBoardLayout(size: size, geometry: renderModel.geometry)
                            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white))
                            context.blendMode = .destinationOut
                            for tile in renderModel.topology.tiles {
                                let points = tile.nodes.map { layout.nodePoint(for: $0) }
                                let center = CGPoint(
                                    x: points.map(\.x).reduce(0, +) / CGFloat(points.count),
                                    y: points.map(\.y).reduce(0, +) / CGFloat(points.count)
                                )
                                let ordered = points.sorted {
                                    atan2($0.y - center.y, $0.x - center.x)
                                        < atan2($1.y - center.y, $1.x - center.x)
                                }
                                let hex = Path { path in
                                    path.addLines(ordered)
                                    path.closeSubpath()
                                }
                                context.fill(hex, with: .color(.white))
                                // Preserve the native edge ink, which straddles the topology boundary.
                                context.stroke(hex, with: .color(.white), lineWidth: max(layout.tileRadius * 0.12, 4.2))
                            }
                        }
                    }
                    .clipShape(CocktailTableShape(cornerCut: 0.08))
                    .padding(17)
                    .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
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
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: reduceMotion || !isVisible)) { timeline in
            let phase = reduceMotion || !isVisible
                ? 0 : timeline.date.timeIntervalSince(startedAt).truncatingRemainder(dividingBy: 16)
            let outward = hopSequence(elapsed: phase - 1)
            let homeward = hopSequence(elapsed: phase - 9)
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
        let step = min(max(elapsed / 0.9, 0), 6)
        let landedSteps = floor(step)
        let flight = min((step - landedSteps) / 0.88, 1)
        let easedTravel = flight * flight * (3 - 2 * flight)
        let lift = pow(sin(flight * .pi), 2)
        return ((landedSteps + easedTravel) / 6, lift)
    }
}
#endif

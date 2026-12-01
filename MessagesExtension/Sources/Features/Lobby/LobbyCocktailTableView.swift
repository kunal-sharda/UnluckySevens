import SwiftUI
import ULS_CoreGame

struct CocktailLobbyTableScene: View {
    let model: LobbyScreenModel
    let boardStrategy: BoardGenStrategyV1

    var boardModel: GameBoardRenderModel {
        let topology = StandardBoardTopologyV1.standard()
        let board = StandardBoardGeneratorV1.generate(
            boardSeed: 70_707,
            rules: BoardRulesV1(strategy: boardStrategy)
        )

        return GameBoardRenderModel(
            topology: topology,
            geometry: StandardBoardTopologyV1.renderGeometry(),
            playerOrder: [],
            tiles: topology.tiles.indices.map { tileID in
                GameBoardTileRenderModel(
                    tileID: tileID,
                    resource: board.resourcesByTile[tileID],
                    number: nil,
                    hasRobber: board.robberTile == tileID
                )
            },
            ports: [],
            structures: [],
            roads: []
        )
    }

    var body: some View {
        GeometryReader { proxy in
            let tableSide = min(proxy.size.width - 104, proxy.size.height - 92)
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)

            ZStack {
                    CocktailTableTop(renderModel: boardModel)
                    .frame(width: tableSide, height: tableSide)
                    .position(center)

                station(slot: slots[0], orientation: .top)
                    .position(x: center.x, y: center.y - tableSide / 2 - 10)

                station(slot: slots[1], orientation: .left)
                    .position(x: center.x - tableSide / 2 - 19, y: center.y)

                station(slot: slots[2], orientation: .right)
                    .position(x: center.x + tableSide / 2 + 19, y: center.y)

                station(slot: slots[3], orientation: .bottom)
                    .position(x: center.x, y: center.y + tableSide / 2 + 10)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.lobby.roster")
    }

    private func station(
        slot: CocktailLobbySlot,
        orientation: CocktailSeatOrientation
    ) -> some View {
        CocktailPlayerStation(
            title: slot.title,
            isHost: slot.isHost,
            isOptional: slot.isOptional,
            orientation: orientation
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(slot.accessibilityLabel)
    }

    private var slots: [CocktailLobbySlot] {
        if model.showsInviteEntryHero {
            return [
                CocktailLobbySlot(title: "You", isHost: true, isOptional: false, accessibilityLabel: "You, Host"),
                CocktailLobbySlot.open(title: "Open"),
                CocktailLobbySlot.open(title: "Open"),
                CocktailLobbySlot.open(title: "Optional", isOptional: true),
            ]
        }

        var result = model.participants.map { participant in
            CocktailLobbySlot(
                title: participant.isLocalActor ? "You" : participant.displayName,
                isHost: participant.isHost,
                isOptional: false,
                accessibilityLabel: [
                    participant.displayName,
                    participant.isLocalActor ? "You" : nil,
                    participant.detailText,
                ]
                .compactMap { $0 }
                .joined(separator: ", ")
            )
        }
        if model.joinButton != nil, result.count < 4 {
            result.append(
                CocktailLobbySlot(
                    title: "You",
                    isHost: false,
                    isOptional: false,
                    accessibilityLabel: "You, ready to join"
                )
            )
        }
        while result.count < 4 {
            let isOptional = result.count == 3
            result.append(
                CocktailLobbySlot.open(
                    title: isOptional ? "Optional" : "Open",
                    isOptional: isOptional
                )
            )
        }
        return Array(result.prefix(4))
    }
}

private struct CocktailLobbySlot {
    let title: String
    let isHost: Bool
    let isOptional: Bool
    let accessibilityLabel: String

    static func open(title: String, isOptional: Bool = false) -> Self {
        Self(
            title: title,
            isHost: false,
            isOptional: isOptional,
            accessibilityLabel: isOptional ? "Optional fourth seat" : "Open seat"
        )
    }
}

struct CocktailTableTop: View {
    let renderModel: GameBoardRenderModel
    var oceanTint: Color? = nil

    var body: some View {
        ZStack {
            CocktailTableShape(cornerCut: 0.13)
                .fill(GameTheme.outline)
                .offset(y: 6)

            CocktailTableShape(cornerCut: 0.13)
                .fill(GamePhysicalTurnPalette.nameTileFill)

            CocktailTableShape(cornerCut: 0.10)
                .fill(GameTheme.felt)
                .padding(10)

            BoardSceneView(
                renderModel: renderModel,
                overlayModel: .empty,
                interactionMode: .idle,
                bottomOcclusionHeight: 0,
                onInteractionChanged: nil,
                onTargetTap: nil,
                oceanTint: oceanTint
            )
            .allowsHitTesting(false)
            .clipShape(CocktailTableShape(cornerCut: 0.08))
            .padding(17)

            CocktailTableShape(cornerCut: 0.10)
                .stroke(GameTheme.accent.opacity(0.72), lineWidth: 1.5)
                .padding(10)
        }
        .accessibilityHidden(true)
    }
}

private enum CocktailSeatOrientation {
    case top
    case left
    case right
    case bottom
}

private struct CocktailPlayerStation: View {
    private let horizontalHeight: CGFloat = 28
    private let verticalWidth: CGFloat = 48
    let title: String
    let isHost: Bool
    let isOptional: Bool
    let orientation: CocktailSeatOrientation

    var body: some View {
        Group {
            switch orientation {
            case .top, .bottom:
                HStack(spacing: 5) {
                    indicator
                    Text(title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, isOptional ? 6 : 7)
                .frame(minHeight: max(26, horizontalHeight))
            case .left, .right:
                VStack(spacing: 2) {
                    indicator
                    Text(title)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 4)
                .frame(minWidth: max(48, verticalWidth))
            }
        }
        .font(isOptional ? .caption.bold() : GameTheme.chipFont)
        .foregroundStyle(
            isHost
                ? GameTheme.ink
                : LobbyInvitePalette.mutedPaper.opacity(isOptional ? 0.82 : 1)
        )
        .background {
            CocktailTableShape(cornerCut: 0.16)
                .fill(
                    isHost
                        ? GameTheme.accent
                        : GameTheme.feltRaised.opacity(isOptional ? 0.88 : 1)
                )
        }
        .overlay {
            CocktailTableShape(cornerCut: 0.16)
                .stroke(
                    isHost
                        ? GameTheme.outline
                        : GameTheme.accent.opacity(isOptional ? 0.28 : 0.46),
                    lineWidth: 1
                )
        }
    }

    private var indicator: some View {
        Circle()
            .fill(isHost ? GameTheme.ink : LobbyInvitePalette.controlSurface)
            .frame(width: isOptional ? 8 : 10, height: isOptional ? 8 : 10)
            .overlay {
                Circle()
                    .stroke(
                        isHost ? GameTheme.ink : GameTheme.accent.opacity(isOptional ? 0.36 : 0.56),
                        lineWidth: 1
                    )
            }
            .accessibilityHidden(true)
    }
}

struct CocktailTableShape: Shape {
    let cornerCut: CGFloat

    func path(in rect: CGRect) -> Path {
        let cut = min(rect.width, rect.height) * cornerCut
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cut))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cut))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + cut, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cut))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
        path.closeSubpath()
        return path
    }
}

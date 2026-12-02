#if DEBUG
import SwiftUI

/// The same native piece slots shown open in setup and opened from Build in a turn.
struct GamePieceChooserPreview: View {
    let setup: GameSetupPlacementModel?
    let buildItems: [GameBuildShelfItem]
    let playerColor: Color
    let onSelect: (GameBuildShelfItem.Kind) -> Void
    let onOpenBuildCosts: () -> Void

    private let kinds: [GameBuildShelfItem.Kind] = [.buildRoad, .buildSettlement, .buildCity]

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            ForEach(kinds) { kind in
                if setup != nil && kind == .buildCity {
                    Color.clear.frame(width: 76, height: 78).accessibilityHidden(true)
                } else {
                    Button { onSelect(kind) } label: {
                        VStack(spacing: 2) {
                            GameTabletopPiecePropView(
                                kind: pieceKind(kind), color: playerColor, isSelected: isCurrent(kind)
                            )
                            .frame(width: pieceWidth(kind), height: 38)
                            .offset(y: kind == .buildCity ? -3 : 0)
                            .frame(height: 40)
                            Text(title(kind))
                                .font(.caption.bold())
                                .lineLimit(1)
                                .frame(height: 16)
                            Text(status(kind))
                                .font(.caption2)
                                .multilineTextAlignment(.center)
                                .frame(minHeight: 14)
                        }
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                        .frame(width: 76, height: 78)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!isEnabled(kind))
                    .opacity(isEnabled(kind) ? 1 : 0.55)
                    .accessibilityLabel(title(kind))
                    .accessibilityValue(status(kind))
                    .accessibilityAddTraits(isCurrent(kind) ? .isSelected : [])
                    .accessibilityIdentifier("uls.preview.chooser.\(kind.rawValue)")
                }
            }
            if setup == nil {
                Button(action: onOpenBuildCosts) {
                    VStack(spacing: 5) {
                        Image(systemName: "list.bullet.rectangle").font(.title3)
                        Text("Build\nCosts").font(.caption2.bold()).multilineTextAlignment(.center)
                    }
                    .foregroundStyle(GameTheme.felt)
                    .frame(width: 54, height: 74)
                    .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 5))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Build Costs")
            } else {
                Color.clear.frame(width: 54, height: 74).accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.preview.pieceChooser")
        .accessibilityLabel("Choose a piece")
    }

    private func isCurrent(_ kind: GameBuildShelfItem.Kind) -> Bool {
        guard let setup, setup.isLocalPlayerActive else { return false }
        return (setup.piece == .settlement && kind == .buildSettlement)
            || (setup.piece == .road && kind == .buildRoad)
    }

    private func isEnabled(_ kind: GameBuildShelfItem.Kind) -> Bool {
        if setup != nil { return isCurrent(kind) }
        return buildItems.first { $0.kind == kind }?.isEnabled ?? false
    }

    private func status(_ kind: GameBuildShelfItem.Kind) -> String {
        if let setup {
            if isCurrent(kind) { return "Place now" }
            if kind == .buildSettlement && setup.piece != .settlement { return "Placed" }
            return setup.isLocalPlayerActive ? "Next" : "Waiting"
        }
        if let item = buildItems.first(where: { $0.kind == kind }), !item.isEnabled {
            return item.unavailableReason ?? "Unavailable"
        }
        return kind == .buildRoad ? "0 VP" : kind == .buildSettlement ? "1 VP" : "2 VP"
    }

    private func title(_ kind: GameBuildShelfItem.Kind) -> String {
        switch kind {
        case .buildRoad: "Road"
        case .buildSettlement: "Settlement"
        case .buildCity: "City"
        }
    }

    private func pieceKind(_ kind: GameBuildShelfItem.Kind) -> GameTabletopPiecePropView.Kind {
        switch kind {
        case .buildRoad: .road
        case .buildSettlement: .settlement
        case .buildCity: .city
        }
    }

    private func pieceWidth(_ kind: GameBuildShelfItem.Kind) -> CGFloat {
        switch kind {
        case .buildRoad: 50
        case .buildSettlement: 46
        case .buildCity: 54
        }
    }
}
#endif

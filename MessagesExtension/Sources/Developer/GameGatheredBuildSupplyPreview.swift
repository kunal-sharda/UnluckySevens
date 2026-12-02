#if DEBUG
import SwiftUI

/// One set of full-size pieces changes position within the reserved action well.
struct GameGatheredBuildSupplyPreview: View {
    let items: [GameBuildShelfItem]
    let playerColor: Color
    let isOpen: Bool
    let motionPolicy: GameMotionPolicy
    let onToggle: () -> Void
    let onSelect: (GameBuildShelfItem.Kind) -> Void
    let onOpenCosts: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                Button { onSelect(item.kind) } label: {
                    ZStack(alignment: .bottom) {
                        Color.clear
                        GameTabletopPiecePropView(
                            kind: pieceKind(item.kind), color: playerColor, isSelected: false
                        )
                        .frame(width: pieceWidth(item.kind), height: item.kind == .buildRoad ? 8 : 38)
                        .rotationEffect(.degrees(isOpen ? 0 : gatheredAngle(item.kind)))
                        .position(x: 34, y: 27)
                        .allowsHitTesting(false)
                        Text(item.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                            .lineLimit(1)
                            .opacity(isOpen ? 1 : 0)
                    }
                    .frame(width: 68, height: 70)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(
                    x: isOpen ? openPosition(item.kind).x : gatheredPosition(item.kind).x,
                    y: isOpen ? 35 : gatheredPosition(item.kind).y + 8
                )
                .opacity(isOpen && !item.isEnabled ? 0.55 : 1)
                .disabled(!item.isEnabled)
                .allowsHitTesting(isOpen)
                .accessibilityHidden(!isOpen)
                .accessibilityLabel(item.title)
                .accessibilityHint(item.unavailableReason ?? "Shows placement targets")
                .accessibilityIdentifier("uls.gatheredSupply.\(item.kind.rawValue)")
            }

            Button(action: onToggle) {
                VStack {
                    Spacer(minLength: 0)
                    Text("Build")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                }
                .frame(width: 136, height: 74)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: 158, y: 37)
            .opacity(isOpen ? 0 : 1)
            .allowsHitTesting(!isOpen)
            .accessibilityHidden(isOpen)
            .accessibilityLabel("Open building pieces")
            .accessibilityIdentifier("uls.gatheredSupply.open")

            Button(action: onOpenCosts) {
                VStack(spacing: 4) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.body)
                    Text("Costs").font(.caption2.weight(.semibold))
                }
                .foregroundStyle(GameTheme.felt)
                .frame(width: 44, height: 52)
                .background(GameTheme.surface, in: RoundedRectangle(cornerRadius: 4))
            }
            .buttonStyle(.plain)
            .position(x: 240, y: 37)
            .opacity(isOpen ? 1 : 0)
            .allowsHitTesting(isOpen)
            .accessibilityHidden(!isOpen)
            .accessibilityLabel("Build Costs")
            .accessibilityIdentifier("uls.gatheredSupply.costs")

            Button(action: onToggle) {
                Image(systemName: "chevron.down")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(GamePhysicalTurnPalette.primaryText)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: 292, y: 37)
            .opacity(isOpen ? 1 : 0)
            .allowsHitTesting(isOpen)
            .accessibilityHidden(!isOpen)
            .accessibilityLabel("Put away building pieces")
            .accessibilityIdentifier("uls.gatheredSupply.close")
        }
        .frame(width: 316, height: 74)
        .animation(
            motionPolicy.animatesSpatialMotion
                ? .timingCurve(0.16, 1, 0.3, 1, duration: 0.42) : nil,
            value: isOpen
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.gatheredSupply")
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

    private func gatheredPosition(_ kind: GameBuildShelfItem.Kind) -> CGPoint {
        switch kind {
        case .buildRoad: CGPoint(x: 178, y: 47)
        case .buildSettlement: CGPoint(x: 128, y: 37)
        case .buildCity: CGPoint(x: 168, y: 22)
        }
    }

    private func gatheredAngle(_ kind: GameBuildShelfItem.Kind) -> Double {
        switch kind {
        case .buildRoad: -22
        case .buildSettlement: -8
        case .buildCity: 5
        }
    }

    private func openPosition(_ kind: GameBuildShelfItem.Kind) -> CGPoint {
        switch kind {
        case .buildRoad: CGPoint(x: 34, y: 27)
        case .buildSettlement: CGPoint(x: 104, y: 27)
        case .buildCity: CGPoint(x: 174, y: 24)
        }
    }
}
#endif

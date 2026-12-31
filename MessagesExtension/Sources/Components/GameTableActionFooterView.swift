import SwiftUI

struct GameTableActionFooterView: View {
    let isBuilding: Bool
    let playerColor: Color
    let canBuild: Bool
    let onBuild: () -> Void
    let onCosts: () -> Void
    let onTrade: () -> Void
    let onCancel: () -> Void

    var canTrade = true

    private var actionWidth: CGFloat { 316 / 3 }

    #if DEBUG
    @Environment(\.previewsHexTray) private var previewsHexTray
    #endif

    var body: some View {
        Group {
            if isBuilding {
                Button("Cancel Build", systemImage: "xmark", action: onCancel)
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 180, height: 44)
                    .background(GamePhysicalTurnPalette.primaryText.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                    .accessibilityIdentifier("uls.preview.build.cancel")
            } else {
                HStack(alignment: .bottom, spacing: 0) {
                    Button(action: onBuild) {
                        VStack(spacing: 0) {
                            #if DEBUG
                            if previewsHexTray { HexTrayPreview(color: playerColor) }
                            else { standardIcon }
                            #else
                            standardIcon
                            #endif
                            Text("Build").font(.caption.weight(.semibold)).frame(height: 18)
                        }.frame(width: actionWidth, height: 58).contentShape(Rectangle())
                    }
                    .disabled(!canBuild)
                    .opacity(canBuild ? 1 : 0.45)
                    .accessibilityIdentifier("uls.turnObject.build")
                    .accessibilityHint("Shows pieces you can build now")
                    Button(action: onTrade) {
                        VStack(spacing: 3) {
                            GameMerchantShipPropView(isSelected: false).frame(width: 44, height: 36)
                            Text("Trade").font(.caption.weight(.semibold))
                        }.frame(width: actionWidth, height: 58).contentShape(Rectangle())
                    }
                    .disabled(!canTrade)
                    .opacity(canTrade ? 1 : 0.45)
                    .accessibilityIdentifier("uls.turnObject.trade")
                    costsButton
                }
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(width: 316, height: 58)
    }
    private var standardIcon: some View {
        GameBuildPiecesView(playerColor: playerColor)
            .scaleEffect(0.62)
            .frame(width: 50, height: 40)
    }

    @ViewBuilder private var costsIcon: some View {
        #if DEBUG
        if previewsHexTray { BuildCostScrollPreview() }
        else { standardCostsIcon }
        #else
        standardCostsIcon
        #endif
    }

    private var standardCostsIcon: some View {
        Image(systemName: "list.bullet.rectangle.portrait")
            .font(.system(size: 25, weight: .regular))
    }

    private var costsButton: some View {
        Button(action: onCosts) {
            VStack(spacing: 3) {
                costsIcon
                    .frame(height: 36)
                    .background {
                        GeometryReader { icon in
                            Color.clear.preference(key: BuildCostsIconFrame.self,
                                value: icon.frame(in: .named(BuildCostsIconFrame.space)))
                        }
                    }
                Text("Build Costs").font(.caption.weight(.semibold))
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
            .frame(width: actionWidth, height: 58)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("uls.buildCosts.open")
    }
}

struct BuildCostsIconFrame: PreferenceKey {
    static let space = "uls.gameShell.display"
    static var defaultValue: CGRect? { nil }

    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = nextValue() ?? value
    }

    // Apply to the shell-sized layer so the anchor stays fixed as the paper resizes.
    static func transition(from icon: CGRect?, in size: CGSize, policy: GameMotionPolicy) -> AnyTransition {
        guard policy.animatesSpatialMotion else { return .opacity }
        guard let icon, !icon.isEmpty, CGRect(origin: .zero, size: size).contains(icon) else {
            return .move(edge: .bottom).combined(with: .opacity)
        }
        let anchor = UnitPoint(x: icon.midX / size.width, y: icon.midY / size.height)
        return .scale(scale: 0.01, anchor: anchor).animation(.easeInOut(duration: 0.38))
    }
}

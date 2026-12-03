#if DEBUG
import SwiftUI

struct GameBuildBowlFooterPreview: View {
    let isBuilding: Bool
    let playerColor: Color
    let canBuild: Bool
    let onBuild: () -> Void
    let onCosts: () -> Void
    let onTrade: () -> Void
    let onEnd: () -> Void
    let onCancel: () -> Void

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
                    Button(action: onCosts) {
                        VStack(spacing: 3) {
                            Image(systemName: "list.bullet.rectangle.portrait")
                                .font(.system(size: 25, weight: .regular))
                                .frame(height: 36)
                            Text("Build Costs").font(.caption.weight(.semibold))
                        }.frame(width: 79, height: 58).contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("uls.buildCosts.open")
                    Button(action: onBuild) {
                        VStack(spacing: 0) {
                            ZStack {
                                Circle().fill(Color(red: 0.38, green: 0.28, blue: 0.18))
                                    .overlay(Circle().strokeBorder(.black.opacity(0.35), lineWidth: 1))
                                    .frame(width: 46, height: 46)
                                GameSharedTrayBuildPiecesPreview(playerColor: playerColor)
                                    .scaleEffect(0.58)
                                    .offset(y: -4)
                            }.frame(height: 40)
                            Text("Build").font(.caption.weight(.semibold)).frame(height: 18)
                        }.frame(width: 79, height: 58).contentShape(Rectangle())
                    }
                    .disabled(!canBuild)
                    .opacity(canBuild ? 1 : 0.45)
                    .accessibilityIdentifier("uls.turnObject.build")
                    .accessibilityHint("Shows pieces you can build now")
                    Button(action: onTrade) {
                        VStack(spacing: 3) {
                            GameMerchantShipPropView(isSelected: false).frame(width: 44, height: 36)
                            Text("Trade").font(.caption.weight(.semibold))
                        }.frame(width: 79, height: 58).contentShape(Rectangle())
                    }.accessibilityIdentifier("uls.turnObject.trade")
                    Button(action: onEnd) {
                        VStack(spacing: 3) {
                            GameTurnFlagPropView(color: playerColor, isSelected: false).frame(width: 32, height: 36)
                            Text("End").font(.caption.weight(.semibold))
                        }.frame(width: 79, height: 58).contentShape(Rectangle())
                    }.accessibilityIdentifier("uls.turnObject.endTurn")
                }
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(width: 316, height: 58)
    }
}
#endif

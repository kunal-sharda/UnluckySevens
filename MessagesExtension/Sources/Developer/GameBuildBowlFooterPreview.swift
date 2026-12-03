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

    var localPlayer: GameInfoPlayerSummary? = nil
    var onPlayers: () -> Void = {}
    var hasFloatingRoster = false

    private var actionWidth: CGFloat { hasFloatingRoster ? 316 / 3 : 79 }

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
                    if !hasFloatingRoster, let localPlayer {
                        Button(action: onPlayers) {
                            VStack(spacing: 3) {
                                ZStack {
                                    Circle().fill(GameTheme.surface)
                                    Circle().strokeBorder(playerColor, lineWidth: 3)
                                    Text(String(localPlayer.displayName.prefix(1)).uppercased())
                                        .font(.headline).foregroundStyle(GameTheme.felt)
                                }.frame(width: 34, height: 36)
                                HStack(spacing: 3) {
                                    Text(localPlayer.displayName).lineLimit(1)
                                    Image(systemName: "chevron.up").font(.system(size: 8, weight: .bold))
                                }.font(.caption.weight(.semibold))
                            }.frame(width: actionWidth, height: 58).contentShape(Rectangle())
                        }
                        .accessibilityLabel("Players, " + localPlayer.displayName)
                        .accessibilityHint("Opens the full roster")
                        .accessibilityIdentifier("uls.preview.players")
                    } else if !hasFloatingRoster {
                        costsButton
                    }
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
                    }.accessibilityIdentifier("uls.turnObject.trade")
                    if hasFloatingRoster || localPlayer != nil {
                        costsButton
                    } else {
                    Button(action: onEnd) {
                        VStack(spacing: 3) {
                            GameTurnFlagPropView(color: playerColor, isSelected: false).frame(width: 32, height: 36)
                            Text("End").font(.caption.weight(.semibold))
                        }.frame(width: actionWidth, height: 58).contentShape(Rectangle())
                    }.accessibilityIdentifier("uls.turnObject.endTurn")
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .frame(width: 316, height: 58)
    }
    private var costsButton: some View {
        Button(action: onCosts) {
                        VStack(spacing: 3) {
                            Image(systemName: "list.bullet.rectangle.portrait")
                                .font(.system(size: 25, weight: .regular))
                                .frame(height: 36)
                            Text("Build Costs").font(.caption.weight(.semibold))
                        }.frame(width: actionWidth, height: 58).contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("uls.buildCosts.open")
    }
}
#endif

import SwiftUI
import ULS_CoreGame

struct GameCompactPublicRackView: View {
    let bank: GameBankTrayModel
    let revealsBankCounts: Bool
    let developmentDeckCount: Int
    var resourceChoiceFocus = false
    let onBank: () -> Void
    let onDevelopment: () -> Void
    var purchaseBlocker: String? = nil
    var accessibleBuy: (() -> Void)? = nil

    var body: some View {
        HStack {
            Button(action: onBank) {
                HStack(spacing: 8) {
                    HStack(spacing: -7) {
                        ForEach(bank.chips) { chip in
                            GameTabletopPortraitCardView(face: .resource(chip.resource), size: CGSize(width: 30, height: 40), stackDepth: 1)
                                .overlay(alignment: .bottom) {
                                    if revealsBankCounts {
                                        levels(GamePublicPileLevel.resourceFilledSegments(remaining: chip.count))
                                            .padding(.bottom, 3)
                                            .offset(x: -3)
                                    }
                                }
                        }
                    }
                    GameTabletopNameTileView(title: "Bank", width: 42, isSelected: revealsBankCounts)
                }.frame(minWidth: 172, minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("Bank")
            .accessibilityValue(bankAccessibilityValue)
            .accessibilityIdentifier("uls.tabletop.bankRack")
            Spacer(minLength: 12)
            Button(action: onDevelopment) {
                HStack(spacing: 8) {
                    GameTabletopPortraitCardView(face: .developmentBack, size: CGSize(width: 30, height: 40), stackDepth: 2)
                        .anchorPreference(key: DrawLocations.self, value: .bounds) { [.deck: $0] }
                        .overlay(alignment: .bottom) {
                            if revealsBankCounts {
                                levels(GamePublicPileLevel.devCardFilledSegments(remaining: developmentDeckCount))
                                    .padding(.bottom, 3)
                            }
                        }
                    GameTabletopNameTileView(title: "Dev Cards", width: 74, isSelected: false)
                }.frame(minHeight: 44).contentShape(Rectangle())
            }
            .opacity(resourceChoiceFocus ? 0.25 : 1)
            .disabled(resourceChoiceFocus)
            .accessibilityHidden(resourceChoiceFocus)
            .accessibilityLabel("Dev Cards")
            .accessibilityValue(revealsBankCounts ? GamePublicPileLevel.devCardSupplyDescription(remaining: developmentDeckCount) : (developmentDeckCount > 0 ? "Cards available" : "Deck empty"))
            .accessibilityHint("One sheep, one wheat and one ore for a random hidden card. " + (purchaseBlocker ?? "Activate to inspect. Use the Buy Dev Card action to purchase."))
            .accessibilityActions {
                if purchaseBlocker == nil, let accessibleBuy {
                    Button("Buy Dev Card", action: accessibleBuy)
                }
            }
            .accessibilityIdentifier("uls.tabletop.devDeck")
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    private var bankAccessibilityValue: String {
        guard revealsBankCounts else { return "Supply levels hidden" }
        return bank.chips.map {
            "\($0.resource.shortLabel): \(GamePublicPileLevel.resourceSupplyDescription(remaining: $0.count))"
        }.joined(separator: ", ")
    }

    private func levels(_ filled: Int) -> some View {
        HStack(spacing: 1) {
            ForEach(0..<3) { index in
                Rectangle().fill(index < filled ? GameTheme.surface : .clear)
                    .frame(width: 4, height: 3)
                    .overlay(Rectangle().strokeBorder(GameTheme.surface, lineWidth: 0.5))
            }
        }
    }
}

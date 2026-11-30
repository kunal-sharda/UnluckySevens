import SwiftUI

/// Reachable only from the opt-in paper Settings preview.
struct UtilityHelpPreviewView: View {
    enum Page {
        case help
        case gameUpdate
    }

    let page: Page
    let canResendUpdate: Bool
    let onResendUpdate: () -> Void
    let onGameUpdate: () -> Void
    let onReliability: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var title: String { page == .help ? "Help" : "Game not updating?" }
    private var identifier: String { page == .help ? "uls.settings.help" : "uls.settings.gameUpdateHelp" }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(title).font(GameTheme.titleFont)
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(page == .help ? "Back to Settings" : "Back to Help")
                    .accessibilityIdentifier("\(identifier).back")
                    Spacer()
                }
            }
            .foregroundStyle(UtilityReferencePreviewStyle.ink)
            .padding(.horizontal, 12)
            .frame(height: 56)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if page == .help {
                        helpContents
                    } else {
                        recoveryContents
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .background(UtilityReferencePreviewStyle.paper)
        .navigationTitle(title)
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityIdentifier("\(identifier).surface")
    }

    private var helpContents: some View {
        VStack(spacing: 0) {
            Button(action: onGameUpdate) {
                helpRow("Game not updating?", symbol: "arrow.clockwise", subtitle: nil)
            }
            .accessibilityIdentifier("uls.settings.help.gameUpdate")
            Rectangle()
                .fill(UtilityReferencePreviewStyle.divider)
                .frame(height: 1)
                .padding(.vertical, 8)
            Button(action: onReliability) {
                helpRow("Reliability Report", symbol: "doc.text.magnifyingglass", subtitle: "View details for troubleshooting.")
            }
            .accessibilityIdentifier("uls.settings.reliability")
        }
        .buttonStyle(.plain)
    }

    private var recoveryContents: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("If someone can’t see the latest turn, send your game update to the chat again.")
                .font(GameTheme.bodyFont)
                .foregroundStyle(UtilityReferencePreviewStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("uls.settings.gameUpdateHelp.explanation")
            Text("This won’t repeat a move.")
                .font(GameTheme.metaFont)
                .foregroundStyle(UtilityReferencePreviewStyle.secondaryInk)
            Button(action: onResendUpdate) {
                Text("Send update again")
                    .font(GameTheme.bodyFont.weight(.semibold))
                    .foregroundStyle(UtilityReferencePreviewStyle.paper)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(UtilityReferencePreviewStyle.accent, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(!canResendUpdate)
            .opacity(canResendUpdate ? 1 : 0.5)
            .accessibilityIdentifier("uls.settings.resendUpdate")
            if !canResendUpdate {
                Text("An update isn’t available for this game right now.")
                    .font(GameTheme.metaFont)
                    .foregroundStyle(UtilityReferencePreviewStyle.secondaryInk)
            }
        }
    }

    private func helpRow(_ title: String, symbol: String, subtitle: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(GameTheme.bodyFont)
                if let subtitle {
                    Text(subtitle)
                        .font(GameTheme.metaFont)
                        .foregroundStyle(UtilityReferencePreviewStyle.secondaryInk)
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(UtilityReferencePreviewStyle.secondaryInk)
        }
        .foregroundStyle(UtilityReferencePreviewStyle.ink)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

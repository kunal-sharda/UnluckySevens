import SwiftUI

/// Support navigation and explicit recovery for the current game.
struct UtilityHelpView: View {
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
                    .padding(.horizontal, 44)
                    .fixedSize(horizontal: false, vertical: true)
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
            .foregroundStyle(UtilityStyle.ink)
            .padding(.horizontal, 12)
            .frame(minHeight: 56)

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
        .background(UtilityStyle.paper)
        .navigationTitle(title)
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityIdentifier("\(identifier).surface")
    }

    @ViewBuilder
    private var helpContents: some View {
        VStack(spacing: 0) {
            Button(action: onGameUpdate) {
                helpRow("Game not updating?", symbol: "arrow.clockwise", subtitle: nil)
            }
            .accessibilityIdentifier("uls.settings.help.gameUpdate")
            Rectangle()
                .fill(UtilityStyle.divider)
                .frame(height: 1)
                .padding(.vertical, 8)
            Button(action: onReliability) {
                helpRow("Reliability Report", symbol: "doc.text.magnifyingglass", subtitle: "View details for troubleshooting.")
            }
            .accessibilityIdentifier("uls.settings.reliability")
        }
        .buttonStyle(.plain)

        VStack(alignment: .leading, spacing: 8) {
            Rectangle().fill(UtilityStyle.divider).frame(height: 1)
            Text("Artwork credits")
                .font(GameTheme.bodyFont.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            artworkCredit("Factory by Ardhian Rama", source: AppWebLinks.factoryCredit)
            artworkCredit("Ship by Rémy Médard", source: AppWebLinks.shipCredit)
            Text("Both icons were cropped and recolored.")
                .foregroundStyle(UtilityStyle.secondaryInk)
                .fixedSize(horizontal: false, vertical: true)
            Link(destination: AppWebLinks.attributionLicense) {
                Label("CC BY 3.0 license", systemImage: "arrow.up.right")
                    .frame(minHeight: 44)
            }
            .accessibilityHint("Opens in your browser")
        }
        .font(GameTheme.metaFont)
        .foregroundStyle(UtilityStyle.ink)
    }

    private func artworkCredit(_ credit: String, source: URL) -> some View {
        Link(destination: source) {
            VStack(alignment: .leading, spacing: 2) {
                Text(credit).foregroundStyle(UtilityStyle.ink)
                Label("Noun Project", systemImage: "arrow.up.right")
                    .foregroundStyle(UtilityStyle.accent)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("\(credit), Noun Project"))
        .accessibilityHint("Opens in your browser")
    }

    private var recoveryContents: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Resend the previous game update to continue.")
                .font(GameTheme.bodyFont)
                .foregroundStyle(UtilityStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("uls.settings.gameUpdateHelp.explanation")
            Button(action: onResendUpdate) {
                Text("Send update again")
                    .font(GameTheme.bodyFont.weight(.semibold))
                    .foregroundStyle(UtilityStyle.paper)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(UtilityStyle.accent, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(!canResendUpdate)
            .opacity(canResendUpdate ? 1 : 0.5)
            .accessibilityIdentifier("uls.settings.resendUpdate")
            if !canResendUpdate {
                Text("An update isn’t available for this game right now.")
                    .font(GameTheme.metaFont)
                    .foregroundStyle(UtilityStyle.secondaryInk)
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
                        .foregroundStyle(UtilityStyle.secondaryInk)
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(UtilityStyle.secondaryInk)
        }
        .foregroundStyle(UtilityStyle.ink)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

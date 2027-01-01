import SwiftUI

struct GameRulesReferenceView: View {
    var is5896 = false
    var backToLobby: (() -> Void)? = nil
    @State private var expandedTopics: Set<String> = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 0) {
                if is5896, backToLobby != nil {
                    Text("5896 Edition")
                        .font(GameTheme.headingFont)
                        .foregroundStyle(UtilityStyle.ink)
                    Text(GameSettingsSummary.houseRule)
                        .font(GameTheme.bodyFont)
                        .foregroundStyle(UtilityStyle.secondaryInk)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                        .padding(.bottom, 16)
                        .accessibilityIdentifier("uls.rules.desertBonus")
                }
                rule("Objective", text: "Be the first player to reach 10 victory points on your turn.")
                if is5896 {
                    let details = "Sevens and Knights both count. The bank pays before the steal. If there aren’t enough cards for everyone, nobody gets a bonus. Landing on the desert pays nothing."
                    if backToLobby != nil {
                        rule("Desert bonus details", text: details)
                    } else {
                        rule("5896 Edition", text: GameSettingsSummary.houseRule + " " + details)
                    }
                }
                rule("Setup", text: "We shuffle the order for round 1, then reverse it for round 2. Each round, place a settlement and a connected road. The tiles next to your second settlement give you your starting resources.")
                rule("Turn sequence", text: "Play an eligible development card, roll, trade and build in any order, then end your turn.")
                rule("Production", text: "Settlements gain one resource and cities gain two when an adjacent number rolls. The robber blocks its tile.")
                topic("Build costs") { buildCosts }
                rule("Trading", text: "Trade with players or the bank. Ports improve 4:1 trades to 3:1 or a matching 2:1.")
                rule("Seven and the robber", text: "Hands above seven discard half, rounded down. Move the robber, then steal from an eligible opponent.")
                rule("Development cards", text: "You can play one action card per turn, before or after you roll. If you just bought it, wait until your next turn. VP cards count right away and stay hidden until you win.")
                rule("Awards and winning", text: "Settlements score 1 VP and cities score 2. Longest Road and Largest Army add 2 VP each. First to 10 wins.")
            }
            .padding(20)
            .contentShape(Rectangle())
            .background { MessagesScrollBoundary() }
        }
        .scrollIndicators(.visible)
        .safeAreaInset(edge: .top, spacing: 0) { titleBar }
        .background(UtilityStyle.paper.ignoresSafeArea())
        .navigationTitle("Rules")
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityIdentifier("uls.rules.surface")
    }

    private var buildCosts: some View {
        VStack(alignment: .leading, spacing: 10) {
            cost("Road", "1 wood · 1 brick")
            cost("Settlement", "wood · brick · sheep · wheat")
            cost("City", "3 ore · 2 wheat")
            cost("Development card", "sheep · wheat · ore")
        }
    }

    @ViewBuilder
    private func rule(_ title: String, text: String) -> some View {
        if title == "Objective" {
            Text(text)
                .font(GameTheme.titleFont)
                .foregroundStyle(UtilityStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 20)
        } else {
            topic(title) {
                Text(text)
                    .font(GameTheme.bodyFont)
                    .foregroundStyle(UtilityStyle.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var titleBar: some View {
        ZStack {
            Text("Rules").font(GameTheme.titleFont)
                .padding(.horizontal, 44)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button {
                    if let backToLobby { backToLobby() } else { dismiss() }
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(backToLobby == nil ? "Back to Settings" : "Back to Lobby")
                Spacer()
            }
        }
        .foregroundStyle(UtilityStyle.ink)
        .padding(.horizontal, 12)
        .frame(minHeight: 56)
        .background(UtilityStyle.paper)
    }

    private func topic<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(UtilityStyle.divider).frame(height: 1)
            Button {
                if expandedTopics.contains(title) { expandedTopics.remove(title) }
                else { expandedTopics.insert(title) }
            } label: {
                HStack {
                    Text(title).font(GameTheme.bodyFont.weight(.semibold))
                    Spacer()
                    Image(systemName: expandedTopics.contains(title) ? "minus" : "plus")
                        .font(.subheadline)
                }
                .foregroundStyle(UtilityStyle.ink)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("uls.rules.topic.\(title)")
            .accessibilityValue(expandedTopics.contains(title) ? "Expanded" : "Collapsed")
            if expandedTopics.contains(title) {
                content().padding(.bottom, 16)
            }
        }
    }

    private func cost(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .fontWeight(.semibold)
            Spacer(minLength: 12)
            Text(value)
                .foregroundStyle(UtilityStyle.secondaryInk)
                .multilineTextAlignment(.trailing)
        }
        .font(GameTheme.metaFont)
        .foregroundStyle(UtilityStyle.ink)
    }
}

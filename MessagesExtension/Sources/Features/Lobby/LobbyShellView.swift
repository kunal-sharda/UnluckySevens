import SwiftUI

struct LobbyShellView: View {
    @ObservedObject var viewModel: LobbyDriverViewModel
    let onSettingsTap: () -> Void
    let onGamesTap: () -> Void
    let preferences: AppPreferences
    let canOfferTutorialOptIn: Bool
    let pausesMotion: Bool
    #if DEBUG
    private let isTipsOptInPreview = UserDefaults.standard.bool(forKey: "uls.debug.tipsOptInPreview")
    @State private var showsTipsOptInPreview = UserDefaults.standard.bool(forKey: "uls.debug.tipsOptInPreview")
    #endif

    init(
        viewModel: LobbyDriverViewModel,
        preferences: AppPreferences,
        canOfferTutorialOptIn: Bool,
        onSettingsTap: @escaping () -> Void = {},
        onGamesTap: @escaping () -> Void = {},
        pausesMotion: Bool = false
    ) {
        self.viewModel = viewModel
        self.preferences = preferences
        self.canOfferTutorialOptIn = canOfferTutorialOptIn
        self.onSettingsTap = onSettingsTap
        self.onGamesTap = onGamesTap
        self.pausesMotion = pausesMotion
    }

    var body: some View {
        let model = viewModel.lobbyScreenModel

        ZStack {
            cocktailTable(model: model)
                .allowsHitTesting(!showsTipsOptIn)
                .disabled(showsTipsOptIn)
                .accessibilityHidden(showsTipsOptIn)
            if showsTipsOptIn {
                Color.black.opacity(0.48).ignoresSafeArea()
                GeometryReader { geometry in
                    GameTutorialOptInView(
                        onShowTips: { chooseTips(enabled: true) },
                        onDecline: { chooseTips(enabled: false) }
                    )
                    .frame(maxHeight: max(100, geometry.size.height - 32))
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }

    private func cocktailTable(model: LobbyScreenModel) -> some View {
        LobbyTabletopView(
            model: model,
            settingsSummary: viewModel.gameSettings,
            boardStrategy: viewModel.boardStrategy,
            isSendingInvite: viewModel.isSendingInvite,
            displayNameDraft: $viewModel.lobbyDisplayNameDraft,
            canSaveDisplayName: viewModel.canPublishLobbyDisplayName,
            pausesMotion: pausesMotion,
            hidesRobber: showsTipsOptIn,
            editionChoice: model.showsInviteEntryHero ? $viewModel.draft5896 : nil,
            settings: onSettingsTap,
            games: onGamesTap,
            invite: viewModel.inviteNewGame,
            join: viewModel.publishLobbyJoinState,
            saveDisplayName: viewModel.publishLobbyDisplayName,
            start: viewModel.startGame
        )
        .id(lobbyCardIdentity(model))
        // Keep the tabletop props fixed. Settings and Rules inherit the system text size.
        .dynamicTypeSize(.large)
    }

    private var showsTipsOptIn: Bool {
        #if DEBUG
        if isTipsOptInPreview { return showsTipsOptInPreview }
        #endif
        return canOfferTutorialOptIn && preferences.needsTutorialOptIn
    }

    private func chooseTips(enabled: Bool) {
        #if DEBUG
        if isTipsOptInPreview {
            showsTipsOptInPreview = false
            return
        }
        #endif
        preferences.chooseTutorialTips(enabled: enabled)
    }

    private func lobbyCardIdentity(_ model: LobbyScreenModel) -> String {
        let participants = model.participants.map(\.id).joined(separator: ",")
        return "\(model.title)|\(participants)"
    }

}

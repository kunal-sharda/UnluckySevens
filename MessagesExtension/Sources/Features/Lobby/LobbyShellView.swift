import SwiftUI

struct LobbyShellView: View {
    @ObservedObject var viewModel: LobbyDriverViewModel
    let onSettingsTap: () -> Void
    let onTutorialTap: () -> Void
    let onGamesTap: () -> Void
    let pausesMotion: Bool
    #if DEBUG
    @State private var showsTipsOptInPreview = UserDefaults.standard.bool(forKey: "uls.debug.tipsOptInPreview")
    #endif

    init(
        viewModel: LobbyDriverViewModel,
        onSettingsTap: @escaping () -> Void = {},
        onTutorialTap: @escaping () -> Void = {},
        onGamesTap: @escaping () -> Void = {},
        pausesMotion: Bool = false
    ) {
        self.viewModel = viewModel
        self.onSettingsTap = onSettingsTap
        self.onTutorialTap = onTutorialTap
        self.onGamesTap = onGamesTap
        self.pausesMotion = pausesMotion
    }

    var body: some View {
        let model = viewModel.lobbyScreenModel

        #if DEBUG
        ZStack {
            cocktailTable(model: model)
                .allowsHitTesting(!showsTipsOptInPreview)
                .disabled(showsTipsOptInPreview)
                .accessibilityHidden(showsTipsOptInPreview)
            if showsTipsOptInPreview {
                Color.black.opacity(0.48).ignoresSafeArea()
                GeometryReader { geometry in
                    GameTutorialOptInView(
                        onShowTips: { showsTipsOptInPreview = false },
                        onDecline: { showsTipsOptInPreview = false }
                    )
                    .frame(maxHeight: max(100, geometry.size.height - 32))
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        #else
        cocktailTable(model: model)
        #endif
    }

    private func cocktailTable(model: LobbyScreenModel) -> some View {
        LobbyTabletopView(
            model: model,
            settingsSummary: GameSettingsSummary(boardStrategy: viewModel.boardStrategy),
            boardStrategy: viewModel.boardStrategy,
            isSendingInvite: viewModel.isSendingInvite,
            displayNameDraft: $viewModel.lobbyDisplayNameDraft,
            canSaveDisplayName: viewModel.canPublishLobbyDisplayName,
            pausesMotion: pausesMotion,
            hidesRobber: hidesLobbyRobberForPreview,
            settings: onSettingsTap,
            tutorial: onTutorialTap,
            games: onGamesTap,
            invite: viewModel.inviteNewGame,
            join: viewModel.publishLobbyJoinState,
            saveDisplayName: viewModel.publishLobbyDisplayName,
            start: viewModel.startGame
        )
        .id(lobbyCardIdentity(model))
        // The cocktail-table scene is a fixed visual composition rather than a
        // document. Cap its typography before accessibility sizes distort the
        // props and controls; Tutorial provides its separate ordered large-text
        // guide and remains outside this subtree.
        .dynamicTypeSize(.large)
    }

    private var hidesLobbyRobberForPreview: Bool {
        #if DEBUG
        showsTipsOptInPreview
        #else
        false
        #endif
    }

    private func lobbyCardIdentity(_ model: LobbyScreenModel) -> String {
        let participants = model.participants.map(\.id).joined(separator: ",")
        return "\(model.title)|\(participants)"
    }

}

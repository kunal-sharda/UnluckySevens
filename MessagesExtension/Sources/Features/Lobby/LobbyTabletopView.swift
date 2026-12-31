import SwiftUI
import ULS_CoreGame

/// The approved lobby composition, driven by the canonical lobby model and actions.
struct LobbyTabletopView: View {
    let model: LobbyScreenModel
    let settingsSummary: GameSettingsSummary
    let boardStrategy: BoardGenStrategyV1
    let isSendingInvite: Bool
    @Binding var displayNameDraft: String
    let canSaveDisplayName: Bool
    let pausesMotion: Bool
    var hidesRobber = false
    var editionChoice: Binding<Bool>? = nil
    let settings: () -> Void
    let games: () -> Void
    let invite: () -> Void
    let join: () -> Void
    let saveDisplayName: () -> Void
    let start: () -> Void
    @State private var showsNameEditor = false
    @State private var originalNameDraft = ""
    private let seatFace = Color(red: 0.95, green: 0.94, blue: 0.90)

    private var localParticipant: LobbyParticipantSummary? {
        model.participants.first(where: \.isLocalActor)
    }

    private var guests: [LobbyParticipantSummary] {
        model.participants.filter { !$0.isLocalActor }
    }

    private var localName: String {
        let draft = displayNameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        return draft.isEmpty ? (localParticipant?.displayName ?? "Your name") : draft
    }

    private var primaryAction: (model: LobbyActionButtonModel, perform: () -> Void)? {
        if let button = model.joinButton { return (button, join) }
        if let button = model.startButton { return (button, start) }
        if let button = model.inviteButton { return (button, invite) }
        return nil
    }

    #if DEBUG
    private let sparklePreview = UserDefaults.standard.string(forKey: UXTestFixtures.launchFixtureIDDefaultsKey) == "lobby-sparkle"
    @State private var centeredSubtitle = false
    @State private var showsEditionRule = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    #else
    private let sparklePreview = false
    #endif

    private var editionHeight: CGFloat {
        if sparklePreview { return 0 }
        return (editionChoice == nil ? 0 : 56) + (settingsSummary.is5896 ? 108 : 0)
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 0) {
                    ZStack {
                        #if DEBUG
                        if sparklePreview {
                            if centeredSubtitle {
                                LobbyBrandTitle()
                                    .accessibilityValue(model.title)
                                    .offset(y: -18)
                            } else {
                                Text("Unlucky Sevens")
                                    .font(.system(size: 32, weight: .bold, design: .serif))
                                    .tracking(-0.7)
                                    .foregroundStyle(GameTheme.surface)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                    .padding(.horizontal, 48)
                                    .offset(y: -14)
                                    .accessibilityValue(model.title)
                                    .accessibilityIdentifier("uls.lobby.inviteTitle")
                            }
                            editionRow
                                .offset(x: centeredSubtitle ? 0 : min(54, max(0, geometry.size.width / 2 - 102)),
                                        y: centeredSubtitle ? 32 : 23)
                        } else {
                            LobbyBrandTitle().accessibilityValue(model.title)
                        }
                        #else
                        LobbyBrandTitle().accessibilityValue(model.title)
                        #endif
                        HStack {
                            utility("Player Record", symbol: "chart.bar.xaxis", action: games)
                                .accessibilityIdentifier("uls.lobby.games")
                            Spacer()
                        }
                    }
                    .frame(height: sparklePreview ? 112 : 100)

                    Color.clear.frame(height: sparklePreview ? 44 : 32)
                    table
                        .frame(height: min(420, max(260, geometry.size.height - 308 - editionHeight)))
                    Spacer(minLength: 16)

                    VStack(spacing: 12) {
                        if !sparklePreview, let editionChoice {
                            Toggle("5896 Edition", isOn: editionChoice)
                                .font(GameTheme.bodyFont)
                                .frame(minHeight: 44)
                                .disabled(isSendingInvite)
                                .accessibilityIdentifier("uls.lobby.edition5896")
                        } else if !sparklePreview && settingsSummary.is5896 {
                            Text(settingsSummary.rules).font(GameTheme.headingFont)
                        }
                        if !sparklePreview && settingsSummary.is5896 {
                            Text(GameSettingsSummary.houseRule)
                                .font(GameTheme.metaFont)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityIdentifier("uls.lobby.desertRule")
                        }
                        if let action = primaryAction {
                            Button(action: action.perform) {
                                HStack(spacing: 8) {
                                    if isSendingInvite { ProgressView() }
                                    Text(isSendingInvite ? "Sending…" : action.model.title)
                                }
                                .font(GameTheme.headingFont)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .contentShape(Rectangle())
                                .background(GamePhysicalTurnPalette.nameTileFill, in: RoundedRectangle(cornerRadius: 10))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(GameTheme.surface.opacity(0.25), lineWidth: 1)
                                }
                            }
                            .disabled(!action.model.isEnabled || isSendingInvite)
                            .opacity(action.model.isEnabled ? 1 : 0.5)
                            .accessibilityIdentifier("uls.lobby.action.\(action.model.title)")
                        } else {
                            Text(model.title)
                                .font(GameTheme.headingFont)
                                .multilineTextAlignment(.center)
                                .accessibilityIdentifier("uls.lobby.waitingStatus")
                            if !model.subtitle.isEmpty {
                                Text(model.subtitle)
                                    .font(GameTheme.metaFont)
                                    .multilineTextAlignment(.center)
                            }
                        }

                        settingsButton
                            .frame(width: 120)
                            .accessibilityLabel("Game Settings, \(settingsSummary.rules) rules, \(settingsSummary.board) board, \(settingsSummary.victory)")
                            .accessibilityIdentifier("uls.lobby.gameSettings")
                        if let warning = model.warningText {
                            Text(warning).font(GameTheme.metaFont).fixedSize(horizontal: false, vertical: true)
                        }
                        if !model.helperText.isEmpty {
                            Text(model.helperText).font(GameTheme.metaFont).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: 252)
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .frame(maxWidth: 520)
                .frame(minHeight: geometry.size.height, alignment: .top)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.lobby.tableSurface")
        .foregroundStyle(GamePhysicalTurnPalette.primaryText)
        .buttonStyle(.plain)
        .background(GameTheme.appBackground.ignoresSafeArea())
        .alert("Your name", isPresented: $showsNameEditor) {
            TextField("Display Name", text: $displayNameDraft)
                .textInputAutocapitalization(.words)
                .accessibilityIdentifier("uls.lobby.nameField")
            Button(model.nameEditor?.saveButton == nil ? "Done" : "Save Name") {
                if model.nameEditor?.saveButton != nil { saveDisplayName() }
            }
            .disabled(model.nameEditor?.saveButton != nil && !canSaveDisplayName)
            Button("Cancel", role: .cancel) { displayNameDraft = originalNameDraft }
        }
    }

    private var table: some View {
        GeometryReader { geometry in
            let side = max(120, min(geometry.size.width - 48, geometry.size.height - 68))
            let tableHeight = side
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            ZStack {
                LobbyOceanTable(renderModel: CocktailLobbyTableScene(model: model, boardStrategy: boardStrategy).boardModel)
                    .frame(width: side, height: tableHeight)
                    .position(center)

                LobbyHoppingRobber(travelDistance: side * 0.64, pausesMotion: pausesMotion)
                    .opacity(hidesRobber ? 0 : 1)
                    .position(x: center.x - side * 0.32, y: center.y - tableHeight / 2 - (sparklePreview ? 48 : 23))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                if sparklePreview {
                    #if DEBUG
                    let bottom = center.y + side / 2
                    let seatWidth = min(100, side * 0.30)
                    ForEach(0...2, id: \.self) { index in
                        let sideX = index == 1 ? seatWidth / 2 : geometry.size.width - seatWidth / 2
                        guestSeat(at: index)
                            .frame(width: index == 0 ? min(side * 0.52, 156) : seatWidth)
                            .position(x: index == 0 ? center.x : sideX,
                                      y: center.y - side * (index == 0 ? 0.5 : 0.29))
                    }
                    bottomSeat
                        .frame(maxWidth: max(76, side - 56))
                        .position(x: center.x, y: bottom + 6)
                    #endif
                } else {
                    guestSeat(at: 0)
                        .position(x: center.x, y: center.y - tableHeight / 2 + 22)
                    guestSeat(at: 1)
                        .position(x: max(58, center.x - side / 2 + 2), y: center.y)
                    guestSeat(at: 2)
                        .position(x: min(geometry.size.width - 58, center.x + side / 2 - 2), y: center.y)
                    bottomSeat
                        .position(x: center.x, y: center.y + tableHeight / 2 + 8)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("uls.lobby.roster")
    }

    #if DEBUG
    private var editionRow: some View {
        let selected = settingsSummary.is5896
        let still = reduceMotion || pausesMotion || showsEditionRule
        let title = selected ? "5896 Edition" : "Base Edition"
        return Button {
            if let editionChoice {
                editionChoice.wrappedValue.toggle()
            } else {
                showsEditionRule = true
            }
        } label: {
            LobbyEditionLetteringPreview(selected: selected, still: still, centered: centeredSubtitle)
                .frame(width: 164, height: 44)
                .contentShape(Rectangle())
        }
        .disabled(isSendingInvite)
        .accessibilityLabel(Text(title))
        .accessibilityHint(editionChoice == nil ? "Show rules" : "Switch editions")
        .accessibilityIdentifier("uls.lobby.sparkle")
        .alert(title, isPresented: $showsEditionRule) {
            Button("Compare header") { centeredSubtitle.toggle() }
            Button("OK", role: .cancel) {}
        } message: {
            Text(selected ? GameSettingsSummary.houseRule : "Standard rules apply.")
        }
    }
    #endif

    @ViewBuilder
    private func guestSeat(at index: Int) -> some View {
        if guests.indices.contains(index) {
            let guest = guests[index]
            nameplate(guest.displayName)
                .accessibilityIdentifier("uls.lobby.seat.\(index)")
                .accessibilityLabel("\(guest.displayName), \(guest.detailText)")
        } else {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(GameTheme.ink)
                .frame(width: 44, height: 44)
                .background(seatFace, in: RoundedRectangle(cornerRadius: 8))
                .accessibilityLabel("Open seat")
                .accessibilityIdentifier("uls.lobby.open.\(index)")
        }
    }

    @ViewBuilder
    private var bottomSeat: some View {
        if model.nameEditor != nil {
            Button {
                originalNameDraft = displayNameDraft
                showsNameEditor = true
            } label: {
                HStack(spacing: 8) {
                    Text(localName).lineLimit(1)
                    Image(systemName: "pencil").font(.caption.weight(.semibold))
                }
                .font(GameTheme.metaFont.weight(.semibold))
                .foregroundStyle(GameTheme.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(seatFace, in: RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
            }
            .accessibilityLabel("\(localName), your name")
            .accessibilityHint("Edit your display name")
            .accessibilityIdentifier("uls.lobby.editName")
        } else if let localParticipant {
            nameplate(localParticipant.displayName)
        } else {
            guestSeat(at: 3)
        }
    }

    private func nameplate(_ name: String) -> some View {
        Text(name)
            .font(GameTheme.chipFont)
            .foregroundStyle(GameTheme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 10)
            .frame(maxWidth: 112, minHeight: 34)
            .background(seatFace, in: RoundedRectangle(cornerRadius: 7))
    }

    private var settingsButton: some View {
        Button(action: settings) {
            Label("Settings", systemImage: "gearshape")
                .font(GameTheme.metaFont.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(GameTheme.feltRaised, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(GameTheme.surface.opacity(0.25), lineWidth: 1)
                }
        }
    }

    private func utility(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(GameTheme.surfaceRaised)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}

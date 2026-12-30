#if DEBUG
import SwiftUI
import ULS_CoreGame

struct CatchUpRound {
    struct Turn {
        let name: String
        let tint: GamePlayerTint
        let color: Color
        let dice: DiceRollV1
        let gains: [ResourceV1]
        let piece: GameTabletopPiecePropView.Kind
        let action: String
        let rolledBoard: GameBoardRenderModel?
        let builtBoard: GameBoardRenderModel?

        init(_ before: CoreGameStateV1, _ rolled: CoreGameStateV1, _ built: CoreGameStateV1,
             _ piece: GameTabletopPiecePropView.Kind, _ action: String) {
            let actor = before.currentPlayer
            name = PlayerPseudonymResolver.tableName(for: actor, in: before)
            tint = GameScreenModelBuilder.playerTint(for: actor, roster: before.roster)
            color = Color(uiColor: GameBoardPalette.playerColor(owner: actor, playerOrder: before.roster))
            self.piece = piece
            self.action = action
            dice = rolled.turnState!.lastRoll!
            rolledBoard = GameBoardRenderModelBuilder.build(state: rolled)
            builtBoard = GameBoardRenderModelBuilder.build(state: built)
            let viewer = UXTestFixtures.host
            func local(_ state: CoreGameStateV1) -> ResourceHandV1 {
                state.visibleResourceHands(for: viewer).first { $0.player == viewer }!.revealedHand!
            }
            let old = local(before), new = local(rolled)
            gains = ResourceV1.allCases.filter { $0 != .desert }.flatMap { resource in
                Array(repeating: resource, count: new.count(for: resource) - old.count(for: resource))
            }
        }
    }

    let turns: [Turn]
    let final: CoreGameStateV1
    var gains: [ResourceV1] { turns.flatMap(\.gains) }

    init(first: CoreGameStateV1, maya: CoreGameStateV1, road: CoreGameStateV1,
         second: CoreGameStateV1, theo: CoreGameStateV1, city: CoreGameStateV1, final: CoreGameStateV1) {
        turns = [Turn(first, maya, road, .road, "built a road"),
                 Turn(second, theo, city, .city, "built a city")]
        self.final = final
    }

    func overlay(at step: Int) -> GameBoardOverlayModel {
        let turn = turns[step / 2]
        guard let rolled = turn.rolledBoard, let built = turn.builtBoard else { return .empty }
        var overlay = GameBoardOverlayModel.empty
        if step.isMultiple(of: 2) {
            overlay.replayHighlights = rolled.tiles
                .filter { !$0.hasRobber && $0.number == turn.dice.d1 + turn.dice.d2 }
                .map { .tile($0.tileID) }
        } else {
            let roads = built.roads.filter { !rolled.roads.contains($0) }
            let buildings = built.structures.filter { !rolled.structures.contains($0) }
            overlay.replayHighlights = roads.map { .edge($0.edgeID) } + buildings.map { .node($0.nodeID) }
        }
        return overlay
    }

    func board(at step: Int) -> GameBoardRenderModel? {
        let turn = turns[step / 2]
        return step.isMultiple(of: 2) ? turn.rolledBoard : turn.builtBoard
    }
}

struct GameCatchUpPreview: View {
    let mode: String
    let motion: GameMotionPolicy
    let hasReplaySpace: Bool
    @Binding var step: Int
    @Binding var dismissed: Bool
    private let round = UXTestFixtures.catchUp
    private let gold = GamePhysicalTurnPalette.selectedKeyline
    private let paper = GamePhysicalTurnPalette.primaryText
    private var full: Bool { mode == "catch-up-summary" }
    private var missing: Bool { mode == "catch-up-missing" }
    private var plays: Bool {
        !full && !missing && motion.animatesSpatialMotion && step < round.turns.count * 2
    }

    var body: some View {
        Group {
            if dismissed {
                Button { dismissed = false } label: {
                    Label(full ? "Last turn" : "Your gains", systemImage: "rectangle.stack.fill")
                        .font(.subheadline.bold()).padding(.horizontal, 18).frame(height: 44)

                }
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .secondary, solidBackground: true))
                .frame(width: 164)
                .accessibilityIdentifier("catch.lookup")
                .padding(.top, 16)
                .frame(maxHeight: .infinity, alignment: .top)
            } else if plays {
                replay.dynamicTypeSize(...(.large))
            } else {
                summary
            }
        }
        .foregroundStyle(paper)
        .buttonStyle(.plain)
    }

    private func finish() {
        step = round.turns.count * 2
        dismissed = true
    }

    private func dice(_ turn: CatchUpRound.Turn) -> some View {
        HStack(spacing: 4) {
            GamePhysicalDieView(value: turn.dice.d1, size: 35).rotationEffect(.degrees(-9))
            GamePhysicalDieView(value: turn.dice.d2, size: 35).rotationEffect(.degrees(7))
        }
    }

    private func piece(_ turn: CatchUpRound.Turn) -> some View {
        GameTabletopPiecePropView(kind: turn.piece, color: turn.color, isSelected: false)
            .frame(width: 76, height: 52)
    }

    private var replay: some View {
        let turn = round.turns[step / 2]
        let roll = step.isMultiple(of: 2)
        return VStack(spacing: 4) {
            HStack(spacing: 10) {
                GamePlayerAvatarView(turn.name, tint: turn.tint, size: 34)
                Text(turn.name).font(.title3.bold())
                Text(roll ? "rolled \(turn.dice.d1 + turn.dice.d2)" : turn.action)
                    .font(.body)
                Spacer(minLength: 0)
                Button(action: finish) {
                    Label("Skip", systemImage: "forward.end.fill")
                        .font(.subheadline.bold()).frame(minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityIdentifier("catch.skip")
            }
            HStack(spacing: 14) {
                if roll {
                    dice(turn)
                    Image(systemName: "arrow.right").foregroundStyle(gold)
                    fan(turn.gains, width: 36)
                    Text("for you").font(.subheadline.weight(.medium))
                } else {
                    piece(turn)
                }
            }
            .frame(height: 62)
            .id(step)
            .transition(.asymmetric(insertion: .scale(scale: 0.75).combined(with: .opacity), removal: .opacity))
            HStack(spacing: 6) {
                ForEach(0..<(round.turns.count * 2), id: \.self) { index in
                    Capsule().fill(index <= step ? gold : paper.opacity(0.25)).frame(height: 3)
                }
            }
        }
        .foregroundStyle(paper)
        .padding(.horizontal, 24).padding(.bottom, 14)
        .background(GameTheme.felt)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .task(id: hasReplaySpace) {
            // The first event must remain readable after the host finishes expanding.
            guard hasReplaySpace else { return }
            do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
            while !dismissed && step < round.turns.count * 2 {
                if mode == "catch-up-skip" && step == 1 { return }
                do { try await Task.sleep(for: .milliseconds(step == 0 ? 2200 : 1550)) }
                catch { return }
                guard !dismissed else { return }
                if step + 1 == round.turns.count * 2 { finish() }
                else { withAnimation(.easeOut(duration: 0.22)) { step += 1 } }
            }
        }
    }

    private func fan(_ cards: [ResourceV1], width: CGFloat) -> some View {
        HStack(spacing: -width * 0.56) {
            ForEach(cards.indices, id: \.self) { index in
                let offset = Double(index) - Double(cards.count - 1) / 2
                GameTabletopPortraitCardView(face: .resource(cards[index]),
                    size: CGSize(width: width, height: width * 1.34))
                    .rotationEffect(.degrees(offset * 13), anchor: .bottom)
            }
        }
        .padding(.horizontal, width * 0.18)
        .accessibilityHidden(true)
    }

    private var summary: some View {
        let turn = round.turns.last!
        return ZStack {
            GamePhysicalTurnPalette.focusVeil.ignoresSafeArea()
            VStack(spacing: 24) {
                if full {
                    HStack(spacing: 10) {
                        GamePlayerAvatarView(turn.name, tint: turn.tint, size: 38)
                        Text("\(turn.name)’s turn").font(.title.bold())
                    }
                    HStack(spacing: 20) {
                        VStack(spacing: 8) {
                            dice(turn).frame(height: 54)
                            Text("Rolled \(turn.dice.d1 + turn.dice.d2)")
                        }
                        VStack(spacing: 8) {
                            piece(turn).frame(height: 54)
                            Text("Built a city")
                        }
                    }
                    .font(.headline)
                    .accessibilityIdentifier("catch.history")
                    Capsule().fill(gold).frame(width: 52, height: 3)
                }
                VStack(spacing: 5) {
                    Text(missing ? "History unavailable" : "You collected")
                        .font(full ? .title2.bold() : .largeTitle.bold())
                    if !missing {
                        Text("Since your last turn").font(.subheadline).foregroundStyle(paper.opacity(0.8))
                    }
                }
                if missing {
                    Text("Part of this round is missing. We can’t confirm what you collected.")
                        .multilineTextAlignment(.center).font(.body)
                        .accessibilityIdentifier("catch.missing")
                } else {
                    HStack(spacing: 26) {
                        ForEach(ResourceV1.allCases.filter { round.gains.contains($0) }, id: \.self) { resource in
                            let cards = round.gains.filter { $0 == resource }
                            VStack(spacing: 14) {
                                fan(cards, width: full ? 65 : 78)
                                Text("\(cards.count) \(resource.rawValue.capitalized)").font(.headline)
                            }
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("catch.gains")
                }
                Button(action: finish) {
                    Label("Back to the table", systemImage: "chevron.down").font(.headline)
                }
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                .frame(width: 216)
                .accessibilityIdentifier("catch.close")
            }
            .frame(maxWidth: 332)
            .padding(.horizontal, 16)
        }
    }
}
#endif

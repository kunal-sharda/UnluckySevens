#if DEBUG
import SwiftUI
import ULS_CoreGame

struct CatchUpRound {
    struct Turn {
        let name: String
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

    func board(at step: Int) -> GameBoardRenderModel? {
        let turn = turns[step / 2]
        return step.isMultiple(of: 2) ? turn.rolledBoard : turn.builtBoard
    }
}

struct GameCatchUpPreview: View {
    let mode: String
    let motion: GameMotionPolicy
    let expandedLayoutRevision: Int?
    @Binding var step: Int
    @Binding var dismissed: Bool
    private let round = UXTestFixtures.catchUp
    private let ink = GamePhysicalTurnPalette.cardCountInk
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
                        .background(paper, in: Capsule())
                }
                .accessibilityIdentifier("catch.lookup")
                .padding(.top, 16)
                .frame(maxHeight: .infinity, alignment: .top)
            } else if plays {
                replay.dynamicTypeSize(...(.large))
            } else {
                summary
            }
        }
        .foregroundStyle(ink)
        .buttonStyle(.plain)
    }

    private func finish() {
        step = round.turns.count * 2
        dismissed = true
    }

    private func dice(_ turn: CatchUpRound.Turn) -> some View {
        HStack(spacing: 4) {
            GamePhysicalDieView(value: turn.dice.d1, size: 29).rotationEffect(.degrees(-9))
            GamePhysicalDieView(value: turn.dice.d2, size: 29).rotationEffect(.degrees(7))
        }
    }

    private func piece(_ turn: CatchUpRound.Turn) -> some View {
        GameTabletopPiecePropView(kind: turn.piece, color: turn.color, isSelected: false)
            .frame(width: 62, height: 42)
    }

    private var replay: some View {
        let turn = round.turns[step / 2]
        let roll = step.isMultiple(of: 2)
        return VStack(spacing: 8) {
            HStack {
                Text("Since your last turn").font(.headline)
                Spacer()
                Button(action: finish) {
                    Label("Skip", systemImage: "forward.end.fill")
                        .font(.subheadline.bold()).frame(minHeight: 44).contentShape(Rectangle())
                }
                    .accessibilityIdentifier("catch.skip")
            }
            HStack(spacing: 5) {
                ForEach(0..<(round.turns.count * 2), id: \.self) { index in
                    Capsule().fill(index <= step ? GamePhysicalTurnPalette.selectedKeyline : paper.opacity(0.3))
                        .frame(height: 4)
                }
            }
            HStack(spacing: 16) {
                if roll { dice(turn) } else { piece(turn) }
                VStack(alignment: .leading, spacing: 3) {
                    Text(turn.name).font(.headline)
                    Text(roll ? "Rolled \(turn.dice.d1 + turn.dice.d2)" : turn.action)
                        .font(.subheadline)
                }
                Spacer()
                if roll {
                    Text("You").font(.caption.bold())
                    HStack(spacing: -6) {
                        ForEach(turn.gains.indices, id: \.self) { i in
                            GameTabletopPortraitCardView(face: .resource(turn.gains[i]), size: CGSize(width: 30, height: 41))
                        }
                    }
                }
            }
            .id(step)
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            .frame(height: 60)
        }
        .foregroundStyle(paper)
        .padding(.horizontal, 18).padding(.bottom, 12)
        .background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(paper.opacity(0.35)))
        .shadow(radius: 8, y: 5)
        .padding(14)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .task(id: expandedLayoutRevision) {
            // The first event must remain readable after the host finishes expanding.
            guard expandedLayoutRevision != nil else { return }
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

    private var summary: some View {
        let turn = round.turns.last!
        return ZStack {
            Color.black.opacity(0.32).ignoresSafeArea()
            VStack(spacing: 16) {
                if full {
                    Text("\(turn.name)’s turn").font(.title2.bold())
                    HStack(spacing: 20) {
                        VStack { dice(turn).frame(height: 44); Text("Rolled \(turn.dice.d1 + turn.dice.d2)") }
                        VStack { piece(turn).frame(height: 44); Text("Built a city") }
                    }
                    .font(.subheadline.weight(.medium))
                    .accessibilityIdentifier("catch.history")
                    Divider()
                }
                VStack(spacing: 3) {
                    Text(missing ? "History unavailable" : "You collected").font(full ? .headline : .title2.bold())
                    Text("Since your last turn").font(.subheadline).foregroundStyle(ink.opacity(0.7))
                }
                if missing {
                    Text("Part of this round is missing. We can’t confirm what you collected.")
                        .multilineTextAlignment(.center).font(.body)
                        .accessibilityIdentifier("catch.missing")
                } else {
                    HStack(spacing: 22) {
                        ForEach(ResourceV1.allCases.filter { round.gains.contains($0) }, id: \.self) { resource in
                            let count = round.gains.filter { $0 == resource }.count
                            VStack(spacing: 8) {
                                GameTabletopPortraitCardView(face: .resource(resource),
                                    size: CGSize(width: 51, height: 68), stackDepth: count)
                                Text("\(count) \(resource.rawValue.capitalized)").font(.subheadline.bold())
                            }
                        }
                    }.accessibilityElement(children: .combine).accessibilityIdentifier("catch.gains")
                }
                Button(action: finish) {
                    Text("Back to the table").font(.headline).frame(maxWidth: .infinity, minHeight: 46)
                        .foregroundStyle(paper).background(GameTheme.felt, in: RoundedRectangle(cornerRadius: 10))
                }.accessibilityIdentifier("catch.close")
            }
            .padding(22).frame(maxWidth: 328)
            .background(paper, in: RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.3), radius: 14, y: 7)
        }
    }
}
#endif

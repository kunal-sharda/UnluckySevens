import SwiftUI
import SceneKit
import ULS_CoreGame

extension GameCatchUpHistory {
    func overlay(at step: Int, board: GameBoardRenderModel) -> GameBoardOverlayModel {
        var overlay = GameBoardOverlayModel.empty
        overlay.replayActive = true
        guard frames.indices.contains(step) else { return overlay }
        let frame = frames[step]
        if let dice = frame.dice {
            overlay.replayHighlights = board.tiles
                .filter { !$0.hasRobber && $0.number == dice.d1 + dice.d2 }.map { .tile($0.tileID) }
            let localNodes = board.structures.filter { $0.owner == viewer }.map(\.nodeID)
            let sources = board.tiles.filter { tile in
                overlay.replayHighlights.contains(.tile(tile.tileID)) && frame.gains.contains(tile.resource)
                    && board.topology.tiles[tile.tileID].nodes.contains { localNodes.contains($0) }
            }
            overlay.replayRoll = CatchUpRoll(revision: frame.action.rev, dice: dice, cards: frame.gains,
                                            source: sources.count == 1 ? sources[0].tileID : nil)
        } else {
            overlay.replayHighlights = frame.addedEdges.map { .edge($0) } + frame.addedNodes.map { .node($0) }
        }
        return overlay
    }
}

struct GameCatchUpView: View {
    let round: GameCatchUpHistory
    let board: GameBoardRenderModel
    let preferences: AppPreferences
    let playerColor: Color
    let holdForSkip: Bool
    let motion: GameMotionPolicy
    let expanded: Bool
    let requestExpansion: () -> Void
    @Binding var step: Int
    @Binding var dismissed: Bool
    @State private var rolling = false
    @State private var manual = false
    @State private var teaching = false
    private var offersLesson: Bool {
        !manual && round.hasOtherPlayerProduction && preferences.hasUnreadLesson(.production)
    }

    private let gold = GamePhysicalTurnPalette.selectedKeyline
    private let paper = GamePhysicalTurnPalette.primaryText
    private var canPlay: Bool { !round.missing && !round.frames.isEmpty && motion.animatesSpatialMotion }

    var body: some View {
        Group {
            if dismissed {
                HStack(spacing: 10) {
                    if canPlay {
                        Button {
                            if !expanded { requestExpansion() }
                            manual = true
                            teaching = false
                            step = -1
                            dismissed = false
                        } label: {
                            Label("Replay", systemImage: "arrow.counterclockwise").frame(height: 44)
                        }
                        .accessibilityIdentifier("catch.replay")
                    }
                    Button {
                        manual = true
                        teaching = false
                        step = round.frames.count
                        dismissed = false
                    } label: {
                        Label("Your gains", systemImage: "rectangle.stack.fill").frame(height: 44)
                    }
                    .accessibilityIdentifier("catch.lookup")
                }
                .font(.subheadline.bold())
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .secondary, solidBackground: true))
                .frame(maxWidth: 320).padding(.horizontal, 12).padding(.top, 16)
                .frame(maxHeight: .infinity, alignment: .top)
            } else if canPlay && step < round.frames.count {
                replay.dynamicTypeSize(...(.large))
            } else {
                summary
            }
        }
        .foregroundStyle(paper)
        .buttonStyle(.plain)
    }

    private func finish() {
        step = round.frames.count
        teaching = false
        dismissed = true
    }

    private var replay: some View {
        let frame = round.frames[max(0, step)]
        let actor = frame.action.actor
        let name = board.publicNames[actor] ?? "Player"
        let tint = GameScreenModelBuilder.playerTint(for: actor, roster: board.playerOrder)
        let caption = rolling ? "rolling…" : (frame.dice.map { "rolled \($0.d1 + $0.d2)" }
            ?? GameScreenModelBuilder.actionLabel(frame.action.action))
        return VStack(spacing: 4) {
            HStack(spacing: 10) {
                GamePlayerAvatarView(name, tint: tint, size: 34)
                Text(name).font(.title3.bold()).lineLimit(1)
                Text(caption)
                    .font(.subheadline).lineLimit(1).minimumScaleFactor(0.85)
                    .opacity(step < 0 ? 0 : 1)
                Spacer(minLength: 0)
                Button(action: finish) {
                    Label("Skip", systemImage: "forward.end.fill")
                        .font(.subheadline.bold()).frame(minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityIdentifier("catch.skip")
            }
            HStack(spacing: 6) {
                ForEach(round.frames.indices, id: \.self) { index in
                    Capsule().fill(index <= step ? gold : paper.opacity(0.25)).frame(height: 3)
                }
            }
        }
        .foregroundStyle(paper)
        .padding(.horizontal, 24).padding(.bottom, 14)
        .background(GameTheme.felt)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .task(id: expanded) {
            // The first event must remain readable after the host finishes expanding.
            guard !dismissed else { return }
            guard step == -1 else { finish(); return }
            do {
                // Messages can stay compact indefinitely. Skip remains live while waiting.
                guard expanded else { return }
                try await Task.sleep(for: .milliseconds(500))
                let clock = ContinuousClock()
                var deadline = clock.now
                for index in round.frames.indices {
                    guard !dismissed, !Task.isCancelled else { return }
                    rolling = round.frames[index].dice != nil
                    step = index
                    if holdForSkip && step == 1 { return }
                    if rolling {
                        deadline += .seconds(CatchUpTiming.throwTime)
                        try await clock.sleep(until: deadline)
                        rolling = false
                        deadline += .seconds(round.frames[index].gains.isEmpty ? 0.48 : CatchUpTiming.pickup)
                    } else {
                        deadline += .seconds(1.05)
                    }
                    try await clock.sleep(until: deadline)
                }
                guard !Task.isCancelled, !dismissed else { return }
                if offersLesson {
                    step = round.frames.count
                } else {
                    finish()
                }
            } catch { return }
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
        let types = ResourceV1.allCases.filter { round.gains.contains($0) }
        return ZStack {
            GamePhysicalTurnPalette.focusVeil.ignoresSafeArea()
            VStack(spacing: 16) {
                ScrollView {
                    VStack(spacing: 20) {
                        Text(round.missing ? "History unavailable" : "Your gains")
                            .font(.title.bold())
                        if round.missing {
                            Text("Part of this round is missing. We can’t confirm what you collected.")
                                .accessibilityIdentifier("catch.missing")
                        } else {
                            VStack(spacing: 14) {
                                Text("Since your last turn").font(.subheadline)
                                if types.isEmpty { Text("No resources").font(.title2.bold()) }
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: min(3, max(1, types.count))), spacing: 18) {
                                    ForEach(types, id: \.self) { resource in
                                        let cards = round.gains.filter { $0 == resource }
                                        VStack(spacing: 12) {
                                            fan(Array(cards.prefix(3)), width: types.count > 2 ? 44 : 68)
                                            Text("\(cards.count) \(resource.rawValue.capitalized)").font(.headline)
                                        }
                                    }
                                }
                                if !round.notes.isEmpty { Text(round.notes) }
                            }
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(round.summary)
                            .accessibilityIdentifier("catch.gains")
                            if teaching {
                                Divider().overlay(paper.opacity(0.4))
                                Text(GameHelpTopic.production.title).font(.title2.bold())
                                    .accessibilityAddTraits(.isHeader)
                                    .accessibilityIdentifier("catch.lesson")
                                ProductionExample(playerColor: playerColor)
                                Text(GameHelpTopic.production.text)
                                Text(ProductionExample.robberNote).font(.subheadline)
                            }
                        }
                    }.frame(maxWidth: .infinity).padding(.vertical, 10)
                }.scrollBounceBehavior(.basedOnSize).frame(maxHeight: teaching ? 620 : (types.count > 3 ? 400 : 284))
                .onAppear {
                    if offersLesson { teaching = preferences.claimLesson(.production) }
                }
                Button(action: finish) {
                    Label("Back to the table", systemImage: "chevron.down").font(.headline)
                }
                .buttonStyle(GameTabletopActionButtonStyle(emphasis: .primary, solidBackground: true))
                .frame(maxWidth: teaching ? 332 : 216)
                .accessibilityIdentifier("catch.close")
            }
            .frame(maxWidth: 332).multilineTextAlignment(.center)
            .padding(.horizontal, 16)
        }
    }
}

struct CatchUpRoll: Equatable {
    let revision: Int
    let dice: DiceRollV1
    let cards: [ResourceV1]
    let source: TileID?
}

enum CatchUpTiming {
    static let throwTime = 0.84
    static let pickup = 1.02
}

struct CatchUpRollView: View {
    let roll: CatchUpRoll?
    let board: GameBoardRenderModel
    let camera: GameBoardCameraState
    let viewport: CGSize
    let reference: CGSize

    var body: some View {
        ZStack {
            // Keep one renderer mounted between turns, including the initial host expansion.
            CatchUpDice(roll: roll?.dice, revision: roll?.revision)
                .frame(width: 196, height: 196)
                .shadow(color: .black.opacity(0.4), radius: 4, y: 5)
                .position(x: viewport.width * 0.5, y: viewport.height - 63)
            if let roll, let source = roll.source,
               let origin = GameBoardCameraController.projectedLocation(for: .tile(source), state: camera,
                    renderModel: board, viewportSize: viewport, boardReferenceSize: reference) {
                CatchUpCards(cards: roll.cards, origin: origin, viewport: viewport).id(roll.revision)
            }
        }
        .frame(width: viewport.width, height: viewport.height)
    }
}

private struct CatchUpDice: UIViewRepresentable {
    let roll: DiceRollV1?
    let revision: Int?

    final class Coordinator {
        let dice = GameDiceBowlSceneController()
        var lastRoll: Int?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SCNView {
        let view = context.coordinator.dice.makeReplayView()
        view.alpha = 0
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        guard revision != context.coordinator.lastRoll else { return }
        context.coordinator.lastRoll = revision
        view.layer.removeAllAnimations()
        context.coordinator.dice.replay(roll.map { GameDiceRollResult(first: $0.d1, second: $0.d2) },
                                        duration: CatchUpTiming.throwTime)
        view.alpha = 0
        guard roll != nil else { return }
        view.alpha = 1
        let visibility = CAKeyframeAnimation(keyPath: "opacity")
        visibility.values = [0, 1, 1, 0]
        visibility.keyTimes = [0, 0.08, 0.85, 1]
        visibility.duration = CatchUpTiming.throwTime + 0.36
        visibility.fillMode = .forwards
        visibility.isRemovedOnCompletion = false
        view.layer.add(visibility, forKey: "throw")
    }

    static func dismantleUIView(_ view: SCNView, coordinator: Coordinator) {
        coordinator.dice.replay(nil, duration: CatchUpTiming.throwTime)
    }
}

// Rasterize each real card once. Core Animation interpolates the flight without
// rebuilding SwiftUI stamps or recalculating board geometry on every frame.
private struct CatchUpCards: UIViewRepresentable {
    let cards: [ResourceV1]
    let origin: CGPoint
    let viewport: CGSize

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: CGRect(origin: .zero, size: viewport))
        let start = CACurrentMediaTime() + CatchUpTiming.throwTime + 0.045
        for (index, resource) in cards.enumerated() {
            let size = CGSize(width: 44, height: 59)
            let renderer = ImageRenderer(content: GameTabletopPortraitCardView(
                face: .resource(resource), size: size).padding(6))
            renderer.scale = 3
            let card = CALayer()
            card.contents = renderer.cgImage
            card.bounds = CGRect(x: 0, y: 0, width: size.width + 12, height: size.height + 12)
            card.opacity = 0
            view.layer.addSublayer(card)

            let side = CGFloat(index) - CGFloat(cards.count - 1) * 0.5
            let end = CGPoint(x: viewport.width / 2 + side * 12, y: viewport.height - 24)
            let lift = CGPoint(x: origin.x + side * 45, y: max(38, origin.y - 26))
            let travel = CAKeyframeAnimation(keyPath: "position")
            let path = CGMutablePath()
            path.move(to: origin)
            path.addQuadCurve(to: lift, control: CGPoint(x: origin.x, y: lift.y))
            path.addCurve(to: end,
                          control1: CGPoint(x: lift.x - 32, y: lift.y + 72),
                          control2: CGPoint(x: end.x - 55, y: end.y - 70))
            path.addLine(to: CGPoint(x: end.x, y: end.y + 13))
            travel.path = path
            travel.keyTimes = [0, 0.25, 0.89, 1]
            travel.timingFunctions = [.init(name: .easeOut), .init(name: .easeInEaseOut), .init(name: .easeIn)]

            let scale = CAKeyframeAnimation(keyPath: "transform.scale")
            scale.values = [0.35, 1.08, 1, 0.76, 0.3]
            scale.keyTimes = [0, 0.24, 0.52, 0.88, 1]
            let tilt = CAKeyframeAnimation(keyPath: "transform.rotation.z")
            tilt.values = [0, side * 0.42, side * 0.2, 0]
            let opacity = CAKeyframeAnimation(keyPath: "opacity")
            opacity.values = [0, 1, 1, 0]
            opacity.keyTimes = [0, 0.09, 0.9, 1]
            let flight = CAAnimationGroup()
            flight.duration = 0.82
            let animations = [travel, scale, tilt, opacity]
            for animation in animations { animation.duration = flight.duration }
            flight.animations = animations
            flight.beginTime = start + 0.105 * Double(index) / Double(max(1, cards.count - 1))
            card.add(flight, forKey: "collect")
        }
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}

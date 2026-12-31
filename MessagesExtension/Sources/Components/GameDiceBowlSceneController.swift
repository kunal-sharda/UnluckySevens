import SceneKit
import UIKit

final class GameDiceBowlSceneController: NSObject {
    static let dieSide: CGFloat = 1.18

    static let rollDuration: TimeInterval = 2.12

    private struct RollPath {
        let start, bounce, rest: SCNVector3

        static let left = RollPath(
            start: SCNVector3(-2.08, 3.55, 0.82),
            bounce: SCNVector3(-1.98, 1.08, 0.63),
            rest: SCNVector3(-1.22, 0.88, 0.15)
        )
        static let right = RollPath(
            start: SCNVector3(2.05, 3.78, -0.72),
            bounce: SCNVector3(1.84, 1.08, -0.58),
            rest: SCNVector3(1.24, 0.88, -0.12)
        )
    }

    private let scene = SCNScene()
    private let firstDie = SCNNode()
    private let secondDie = SCNNode()
    private weak var renderView: SCNView?
    private var result = GameDiceRollResult(first: 1, second: 1)
    private var onAnimationFinished: (() -> Void)?
    private var isActive = false
    private var hasSettled = false

    func makeView(
        result: GameDiceRollResult,
        onAnimationFinished: @escaping () -> Void
    ) -> SCNView {
        self.result = result
        self.onAnimationFinished = onAnimationFinished

        let view = SCNView()
        view.scene = scene
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling2X
        view.preferredFramesPerSecond = 60
        view.rendersContinuously = false
        view.isPlaying = false
        view.autoenablesDefaultLighting = false
        renderView = view

        configureScene()
        prepareDice()
        return view
    }

    func setActive(
        _ active: Bool,
        result: GameDiceRollResult,
        onAnimationFinished: @escaping () -> Void
    ) {
        guard active != isActive else { return }
        isActive = active

        if active {
            self.result = result
            self.onAnimationFinished = onAnimationFinished
            hasSettled = false
            resetDiceForRoll()
            renderView?.rendersContinuously = true
            renderView?.isPlaying = true
            startAuthoredRoll()
        } else {
            stopActions()
            hasSettled = false
            resetDiceForRoll()
            renderView?.rendersContinuously = false
            renderView?.isPlaying = false
        }
    }

    func settle(result: GameDiceRollResult) {
        guard !hasSettled else { return }
        hasSettled = true
        stopActions()
        placeSettledDice(result: result)
        renderView?.rendersContinuously = false
        renderView?.isPlaying = false
    }

    #if DEBUG
    // The replay uses the same rounded dice and contact poses on the board itself.
    private var isBoardReplay = false

    func makeReplayView() -> SCNView {
        isBoardReplay = true
        let view = makeView(result: result, onAnimationFinished: {})
        view.isOpaque = false
        _ = view.prepare(scene, shouldAbortBlock: nil)
        return view
    }

    func replay(_ roll: GameDiceRollResult?, duration: TimeInterval) {
        stopActions()
        guard let roll else {
            renderView?.isPlaying = false
            renderView?.rendersContinuously = false
            return
        }
        setTopFace(roll.first, on: firstDie)
        setTopFace(roll.second, on: secondDie)
        Self.contactPose(firstDie, left: true, time: 0)
        Self.contactPose(secondDie, left: false, time: 0)
        renderView?.isPlaying = true
        renderView?.rendersContinuously = true
        firstDie.runAction(.customAction(duration: duration) { [weak self] _, elapsed in
            guard let self else { return }
            let time = Float(Double(elapsed) * Self.rollDuration / duration)
            Self.contactPose(firstDie, left: true, time: time)
            Self.contactPose(secondDie, left: false, time: time)
        }) { [weak self] in
            self?.setRestPose()
            self?.renderView?.rendersContinuously = false
        }
    }
    #endif

    private func configureScene() {
        scene.background.contents = UIColor.clear

        let camera = SCNCamera()
        camera.usesOrthographicProjection = true
        camera.orthographicScale = 5.7
        camera.zNear = 0.1
        camera.zFar = 100
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 9.6, 7.8)
        cameraNode.look(at: SCNVector3(0, 0.18, 0))
        scene.rootNode.addChildNode(cameraNode)

        let key = SCNLight()
        key.type = .directional
        key.intensity = 860
        key.color = UIColor(red: 1.0, green: 0.94, blue: 0.82, alpha: 1)
        key.castsShadow = true
        key.shadowRadius = 5
        key.shadowColor = UIColor.black.withAlphaComponent(0.30)
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-0.78, -0.48, 0)
        scene.rootNode.addChildNode(keyNode)

        let fill = SCNLight()
        fill.type = .omni
        fill.intensity = 260
        fill.color = UIColor(red: 1.0, green: 0.88, blue: 0.68, alpha: 1)
        let fillNode = SCNNode()
        fillNode.light = fill
        fillNode.position = SCNVector3(4.5, 5.5, 3)
        scene.rootNode.addChildNode(fillNode)

        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 520
        ambient.color = UIColor(red: 0.82, green: 0.77, blue: 0.66, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        #if DEBUG
        if isBoardReplay {
            camera.orthographicScale = 3.65
            cameraNode.position = SCNVector3(0, 11, 4.2)
            cameraNode.look(at: SCNVector3(0, 0.65, 0))
            key.castsShadow = false
            return
        }
        #endif
        scene.rootNode.addChildNode(makeBowl())
    }

    private func makeBowl() -> SCNNode {
        let bowl = SCNNode()

        let outlineBase = SCNCylinder(radius: 4.02, height: 0.34)
        outlineBase.radialSegmentCount = 40
        outlineBase.firstMaterial = material(red: 0.12, green: 0.085, blue: 0.055, roughness: 0.86)
        let outlineBaseNode = SCNNode(geometry: outlineBase)
        outlineBaseNode.position.y = 0.01
        bowl.addChildNode(outlineBaseNode)

        let base = SCNCylinder(radius: 3.92, height: 0.30)
        base.radialSegmentCount = 40
        base.firstMaterial = material(red: 0.44, green: 0.26, blue: 0.12, roughness: 0.82)
        let baseNode = SCNNode(geometry: base)
        baseNode.position.y = 0.05
        bowl.addChildNode(baseNode)

        let well = SCNCylinder(radius: 3.42, height: 0.32)
        well.radialSegmentCount = 40
        well.firstMaterial = material(red: 0.13, green: 0.20, blue: 0.16, roughness: 1.0)
        let wellNode = SCNNode(geometry: well)
        wellNode.position.y = 0.11
        bowl.addChildNode(wellNode)

        let rimOutline = SCNTorus(ringRadius: 3.62, pipeRadius: 0.34)
        rimOutline.ringSegmentCount = 40
        rimOutline.pipeSegmentCount = 10
        rimOutline.firstMaterial = material(red: 0.12, green: 0.085, blue: 0.055, roughness: 0.86)
        let rimOutlineNode = SCNNode(geometry: rimOutline)
        rimOutlineNode.position.y = 0.33
        bowl.addChildNode(rimOutlineNode)

        let rim = SCNTorus(ringRadius: 3.62, pipeRadius: 0.255)
        rim.ringSegmentCount = 40
        rim.pipeSegmentCount = 10
        rim.firstMaterial = material(red: 0.49, green: 0.29, blue: 0.13, roughness: 0.78)
        let rimNode = SCNNode(geometry: rim)
        rimNode.position.y = 0.35
        bowl.addChildNode(rimNode)

        return bowl
    }

    private func prepareDice() {
        configureDie(firstDie)
        configureDie(secondDie)
        scene.rootNode.addChildNode(firstDie)
        scene.rootNode.addChildNode(secondDie)
        resetDiceForRoll()
    }

    private func configureDie(_ node: SCNNode) {
        let box = SCNBox(width: Self.dieSide, height: Self.dieSide, length: Self.dieSide, chamferRadius: 0.15)
        box.chamferSegmentCount = 4
        box.materials = Self.faceValues(top: 1).map(faceMaterial)
        node.geometry = box
        node.castsShadow = true
    }

    private func resetDiceForRoll() {
        firstDie.position = RollPath.left.start
        firstDie.eulerAngles = SCNVector3(0.74, -0.52, 1.08)
        secondDie.position = RollPath.right.start
        secondDie.eulerAngles = SCNVector3(-0.62, 0.91, -0.84)
        applyStandardFaces(to: firstDie)
        applyStandardFaces(to: secondDie)
    }

    private func startAuthoredRoll() {
        setTopFace(result.first, on: firstDie)
        setTopFace(result.second, on: secondDie)

        firstDie.runAction(.customAction(duration: Self.rollDuration) { [weak self] _, elapsed in
            guard let self else { return }
            Self.contactPose(firstDie, left: true, time: Float(elapsed))
            Self.contactPose(secondDie, left: false, time: Float(elapsed))
        }) { [weak self] in
            guard let self else { return }
            self.setRestPose()
            self.hasSettled = true
            self.renderView?.rendersContinuously = false
            self.renderView?.isPlaying = false
            self.onAnimationFinished?()
        }
    }

    // Both dice share a clock. Close to impact, tumble around the contact
    // normal only. Resume multi-axis spin once the full diagonal clears.
    static func contactPose(_ die: SCNNode, left: Bool, time: Float) {
        let path: RollPath = left ? .left : .right
        let side: Float = left ? -1 : 1
        let half = Float(dieSide) / 2
        let impact: Float = 0.48
        let rebound: Float = left ? 0.65 : 0.71
        let turn = Float.pi * 2
        let hitSpin: Float = left ? 7.15 : -6.75
        let hit = SCNVector3(side * half, 1.15, 0)
        let endSpin: Float = left ? 2 * turn + 0.03 : -2 * turn - 0.04
        let pitch: Float = left ? -0.20 : 0.24
        let tilt: Float = left ? -0.05 : 0.07
        if time <= impact {
            let t = time / impact
            let align = max(0, 1 - t / 0.68)
            let start: Float = left ? 0.74 : -0.62
            die.position = SCNVector3(
                path.start.x + (hit.x - path.start.x) * t,
                path.start.y + (hit.y - path.start.y) * t * t,
                path.start.z * (1 - t)
            )
            die.eulerAngles = SCNVector3(
                start + (hitSpin - start) * t,
                ((left ? -0.52 : 0.91) + side * turn) * align * align,
                (left ? 1.08 : -0.84) * align
            )
        } else {
            let t = min(1, (time - impact) / rebound)
            let u = min(1, max(0, (time - impact - rebound) / (left ? 0.54 : 0.61)))
            let v = min(1, max(0, (time - impact - rebound) / (left ? 0.84 : 0.93)))
            let spin = max(0, (t - 0.36) / 0.64)
            let ease = 1 - (1 - v) * (1 - v)
            let bounce = path.bounce
            die.position = SCNVector3(
                hit.x + (bounce.x - hit.x) * t + (path.rest.x - bounce.x) * u,
                hit.y + (bounce.y - hit.y) * t + (path.rest.y - bounce.y) * u
                    + (left ? 4.45 : 5.1) * t * (1 - t) + 1.7 * u * (1 - u),
                bounce.z * t + (path.rest.z - bounce.z) * u
            )
            die.eulerAngles = SCNVector3(
                hitSpin + (endSpin - hitSpin) * (0.72 * t + 0.28 * ease),
                -side * turn * (0.72 * spin + 0.28 * ease) + pitch * ease,
                side * 1.8 * spin * (1 - ease) + tilt * ease
            )
        }
    }

    private func stopActions() {
        firstDie.removeAllActions()
        secondDie.removeAllActions()
    }

    private func placeSettledDice(result: GameDiceRollResult) {
        setTopFace(result.first, on: firstDie)
        setTopFace(result.second, on: secondDie)
        setRestPose()
    }

    private func setRestPose() {
        firstDie.position = RollPath.left.rest
        secondDie.position = RollPath.right.rest
        firstDie.eulerAngles = SCNVector3(0.03, -0.20, -0.05)
        secondDie.eulerAngles = SCNVector3(-0.04, 0.24, 0.07)
    }

    private func applyStandardFaces(to node: SCNNode) {
        node.geometry?.materials = Self.faceValues(top: 1).map(faceMaterial)
    }

    private func setTopFace(_ value: Int, on node: SCNNode) {
        node.geometry?.materials = Self.faceValues(top: value).map(faceMaterial)
    }

    // SCNBox order is front, right, back, left, top, bottom. Rotate one fixed die.
    static func faceValues(top: Int) -> [Int] {
        let sides: (front: Int, right: Int)
        switch top {
        case 1: sides = (2, 4)
        case 2: sides = (6, 4)
        case 3: sides = (2, 1)
        case 4: sides = (2, 6)
        case 5: sides = (1, 4)
        case 6: sides = (5, 4)
        default: preconditionFailure("Invalid die value")
        }
        return [sides.front, sides.right, 7 - sides.front, 7 - sides.right, top, 7 - top]
    }

    private func faceMaterial(_ value: Int) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = Self.faceTexture(value: value)
        material.roughness.contents = 0.78
        material.metalness.contents = 0
        material.lightingModel = .physicallyBased
        material.isDoubleSided = false
        return material
    }

    private func material(red: CGFloat, green: CGFloat, blue: CGFloat, roughness: CGFloat) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = UIColor(red: red, green: green, blue: blue, alpha: 1)
        material.roughness.contents = roughness
        material.metalness.contents = 0
        material.lightingModel = .physicallyBased
        return material
    }

    private static let textureCache = NSCache<NSNumber, UIImage>()

    private static func faceTexture(value: Int) -> UIImage {
        let key = NSNumber(value: value)
        if let cached = textureCache.object(forKey: key) { return cached }

        let size = CGSize(width: 192, height: 192)
        let image = UIGraphicsImageRenderer(size: size).image { context in
            let rect = CGRect(origin: .zero, size: size)
            UIColor(red: 0.96, green: 0.91, blue: 0.80, alpha: 1).setFill()
            context.fill(rect)

            UIColor(red: 0.12, green: 0.085, blue: 0.055, alpha: 1).setFill()
            let radius: CGFloat = 13
            for point in pipPositions(for: value) {
                let center = CGPoint(x: point.x * size.width, y: point.y * size.height)
                context.cgContext.fillEllipse(in: CGRect(
                    x: center.x - radius, y: center.y - radius,
                    width: radius * 2, height: radius * 2
                ))
            }
        }
        textureCache.setObject(image, forKey: key)
        return image
    }

    private static func pipPositions(for value: Int) -> [CGPoint] {
        let low: CGFloat = 0.27
        let mid: CGFloat = 0.50
        let high: CGFloat = 0.73
        switch min(max(value, 1), 6) {
        case 1: return [CGPoint(x: mid, y: mid)]
        case 2: return [CGPoint(x: low, y: low), CGPoint(x: high, y: high)]
        case 3: return [CGPoint(x: low, y: low), CGPoint(x: mid, y: mid), CGPoint(x: high, y: high)]
        case 4: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low), CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        case 5: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low), CGPoint(x: mid, y: mid), CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        default: return [CGPoint(x: low, y: low), CGPoint(x: high, y: low), CGPoint(x: low, y: mid), CGPoint(x: high, y: mid), CGPoint(x: low, y: high), CGPoint(x: high, y: high)]
        }
    }
}

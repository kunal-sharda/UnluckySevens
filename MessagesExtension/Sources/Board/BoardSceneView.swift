import SpriteKit
import SwiftUI
import UIKit

struct BoardSceneView: View, Equatable {
    let renderModel: GameBoardRenderModel
    let overlayModel: GameBoardOverlayModel
    let interactionMode: GameMode
    let bottomOcclusionHeight: CGFloat
    let onInteractionChanged: ((Bool) -> Void)?
    let onTargetTap: ((GameBoardTarget, Int) -> Void)?
    var oceanTint: Color? = nil

    @State private var scene = GameBoardScene(size: CGSize(width: 320, height: 240))
    @State private var interactionController = BoardSceneInteractionController()
    @State private var stableBoardReferenceSize: CGSize?
    @State private var largestSettledViewportSize: CGSize?
    @State private var lastViewportUpdateSize: CGSize?
    @State private var pendingViewportSize: CGSize?
    @State private var pendingRenderModel: GameBoardRenderModel?
    @State private var pendingOverlayModel: GameBoardOverlayModel?
    @State private var resizeSettleTask: Task<Void, Never>?
    @AppStorage(GameBoardOceanStyle.defaultsKey)
    private var oceanStyleRawValue = GameBoardOceanStyle.flat.rawValue

    private static let referencePromotionThreshold: CGFloat = 24
    private static let resizeSettleDelayNanoseconds: UInt64 = 180_000_000

    static func == (lhs: BoardSceneView, rhs: BoardSceneView) -> Bool {
        lhs.renderModel == rhs.renderModel
            && lhs.overlayModel == rhs.overlayModel
            && lhs.interactionMode == rhs.interactionMode
            && lhs.bottomOcclusionHeight == rhs.bottomOcclusionHeight
            && lhs.oceanTint == rhs.oceanTint
    }

    var body: some View {
        GeometryReader { geometry in
            let referenceSize = resolvedReferenceSize(for: geometry.size)
            let layout = GameBoardLayout(size: referenceSize, geometry: renderModel.geometry)

            ZStack {
                BoardSceneHostView(
                    scene: scene,
                    renderModel: renderModel,
                    overlayModel: overlayModel,
                    interactionMode: interactionMode,
                    viewportSize: geometry.size,
                    contentFrame: layout.contentFrame,
                    boardReferenceSize: referenceSize,
                    interactionController: interactionController,
                    isInteractionEnabled: true,
                    bottomOcclusionHeight: bottomOcclusionHeight,
                    onInteractionChanged: { active in
                        onInteractionChanged?(active)
                    },
                    onTargetTap: onTargetTap
                )
                #if DEBUG
                if overlayModel.replayActive {
                    let roll = overlayModel.replayRoll
                    CatchUpRollView(roll: roll, board: renderModel, camera: interactionController.cameraState,
                                    viewport: geometry.size, reference: referenceSize)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
                #endif
            }
            .clipped()
            .onAppear {
                if stableBoardReferenceSize == nil {
                    stableBoardReferenceSize = geometry.size
                }
                if largestSettledViewportSize == nil {
                    largestSettledViewportSize = geometry.size
                }
                let referenceSize = resolvedReferenceSize(for: geometry.size)
                applySceneUpdate(
                    renderModel: renderModel,
                    overlayModel: overlayModel,
                    referenceSize: referenceSize,
                    viewportSize: geometry.size
                )
                lastViewportUpdateSize = geometry.size
            }
            .onChange(of: renderModel) { _, newValue in
                pendingRenderModel = newValue
                commitViewportState(
                    viewportSize: geometry.size,
                    renderModel: newValue,
                    overlayModel: overlayModel
                )
            }
            .onChange(of: overlayModel) { _, newValue in
                pendingOverlayModel = newValue
                let referenceSize = resolvedReferenceSize(for: geometry.size)
                scene.updateOverlay(
                    renderModel: renderModel,
                    referenceSize: referenceSize,
                    viewportSize: geometry.size,
                    overlayModel: newValue
                )
            }
            .onChange(of: geometry.size) { _, newValue in
                handleLiveViewportResize(
                    viewportSize: newValue,
                    renderModel: renderModel,
                    overlayModel: overlayModel
                )
            }
            .onChange(of: oceanTint) { _, _ in
                applySceneUpdate(
                    renderModel: renderModel,
                    overlayModel: overlayModel,
                    referenceSize: resolvedReferenceSize(for: geometry.size),
                    viewportSize: geometry.size
                )
            }
            .onChange(of: oceanStyleRawValue) { _, newValue in
                let oceanStyle = GameBoardOceanStyle(rawValue: newValue) ?? .flat
                scene.updateOceanStyle(oceanStyle, referenceSize: resolvedReferenceSize(for: geometry.size))
            }
            .onDisappear {
                cancelResizeSettle()
                interactionController.resetInteraction()
            }
        }
    }

    private func handleLiveViewportResize(
        viewportSize: CGSize,
        renderModel: GameBoardRenderModel,
        overlayModel: GameBoardOverlayModel
    ) {
        pendingViewportSize = viewportSize
        pendingRenderModel = renderModel
        pendingOverlayModel = overlayModel

        let referenceSize = resolvedReferenceSize(for: viewportSize)
        let referenceLayout = GameBoardLayout(size: referenceSize, geometry: renderModel.geometry)
        scene.updateViewport(viewportSize: viewportSize)
        interactionController.clampCameraState(
            viewportSize: viewportSize,
            contentFrame: referenceLayout.contentFrame,
            scene: scene
        )
        scheduleResizeSettle()
    }

    private func scheduleResizeSettle() {
        resizeSettleTask?.cancel()
        resizeSettleTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: Self.resizeSettleDelayNanoseconds)
            guard !Task.isCancelled else { return }
            settleViewportResize()
        }
    }

    private func settleViewportResize() {
        let viewportSize = pendingViewportSize ?? lastViewportUpdateSize ?? stableBoardReferenceSize ?? CGSize(width: 320, height: 240)
        let renderModel = pendingRenderModel ?? self.renderModel
        let overlayModel = pendingOverlayModel ?? self.overlayModel
        pendingViewportSize = nil
        pendingRenderModel = nil
        pendingOverlayModel = nil
        resizeSettleTask?.cancel()
        resizeSettleTask = nil
        commitViewportState(
            viewportSize: viewportSize,
            renderModel: renderModel,
            overlayModel: overlayModel
        )
    }

    private func cancelResizeSettle() {
        resizeSettleTask?.cancel()
        resizeSettleTask = nil
        pendingViewportSize = nil
        pendingRenderModel = nil
        pendingOverlayModel = nil
    }

    private func commitViewportState(
        viewportSize: CGSize,
        renderModel: GameBoardRenderModel,
        overlayModel: GameBoardOverlayModel
    ) {
        let referenceSize = shouldPromoteReferenceSize(to: viewportSize)
            ? promotedReferenceSize(for: viewportSize)
            : resolvedReferenceSize(for: viewportSize)
        stableBoardReferenceSize = referenceSize
        applySceneUpdate(
            renderModel: renderModel,
            overlayModel: overlayModel,
            referenceSize: referenceSize,
            viewportSize: viewportSize
        )
        let referenceLayout = GameBoardLayout(
            size: referenceSize,
            geometry: renderModel.geometry
        )
        interactionController.clampCameraState(
            viewportSize: viewportSize,
            contentFrame: referenceLayout.contentFrame,
            scene: scene
        )
        lastViewportUpdateSize = viewportSize
        largestSettledViewportSize = promotedLargestSettledViewportSize(with: viewportSize)
    }

    private func applySceneUpdate(
        renderModel: GameBoardRenderModel,
        overlayModel: GameBoardOverlayModel,
        referenceSize: CGSize,
        viewportSize: CGSize
    ) {
        scene.oceanTint = oceanTint.map { UIColor($0) }
        scene.updateBase(
            renderModel: renderModel,
            referenceSize: referenceSize,
            viewportSize: viewportSize
        )
        scene.updateOceanStyle(
            GameBoardOceanStyle(rawValue: oceanStyleRawValue) ?? .flat,
            referenceSize: referenceSize
        )
        scene.updateOverlay(
            renderModel: renderModel,
            referenceSize: referenceSize,
            viewportSize: viewportSize,
            overlayModel: overlayModel
        )
        scene.updateCamera(state: interactionController.cameraState, viewportSize: viewportSize)
    }

    private func resolvedReferenceSize(for viewportSize: CGSize) -> CGSize {
        stableBoardReferenceSize ?? viewportSize
    }

    private func shouldPromoteReferenceSize(to viewportSize: CGSize) -> Bool {
        guard let stableBoardReferenceSize else {
            return true
        }

        return viewportSize.width > (stableBoardReferenceSize.width + Self.referencePromotionThreshold)
            || viewportSize.height > (stableBoardReferenceSize.height + Self.referencePromotionThreshold)
    }

    private func promotedReferenceSize(for viewportSize: CGSize) -> CGSize {
        guard let stableBoardReferenceSize else {
            return viewportSize
        }

        return CGSize(
            width: max(stableBoardReferenceSize.width, viewportSize.width),
            height: max(stableBoardReferenceSize.height, viewportSize.height)
        )
    }

    private func promotedLargestSettledViewportSize(with viewportSize: CGSize) -> CGSize {
        guard let largestSettledViewportSize else {
            return viewportSize
        }

        return CGSize(
            width: max(largestSettledViewportSize.width, viewportSize.width),
            height: max(largestSettledViewportSize.height, viewportSize.height)
        )
    }
}

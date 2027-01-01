import SwiftUI
import UIKit

/// Install inside scroll content. Messages can take over a native scroll pan
/// at its upper limit, even when the extension's root recognizer has begun.
struct MessagesScrollBoundary: UIViewRepresentable {
    var handlesOverflow = false

    func makeUIView(context: Context) -> Anchor {
        Anchor()
    }

    func updateUIView(_ view: Anchor, context: Context) {
        view.handlesOverflow = handlesOverflow
    }

    final class Anchor: UIView, UIGestureRecognizerDelegate {
        var handlesOverflow = false
        private lazy var boundary = UIPanGestureRecognizer(target: self, action: #selector(moveOverflow))
        private var startY: CGFloat = 0

        override func didMoveToWindow() {
            super.didMoveToWindow()
            boundary.view?.removeGestureRecognizer(boundary)
            guard window != nil else { return }

            var ancestor = superview
            while let view = ancestor {
                if let scroll = view as? UIScrollView {
                    boundary.delegate = self
                    scroll.addGestureRecognizer(boundary)
                    return
                }
                ancestor = view.superview
            }
        }

        override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let scroll = boundary.view as? UIScrollView else { return false }
            let velocity = boundary.velocity(in: scroll)
            if handlesOverflow { return abs(velocity.y) > abs(velocity.x) }
            return scroll.contentOffset.y <= -scroll.adjustedContentInset.top + 0.5
                && velocity.y > abs(velocity.x)
        }

        // In compact Messages even an upward native pan expands the host.
        // Keep the native scroll view for accessibility and scroll indicators.
        @objc private func moveOverflow(_ pan: UIPanGestureRecognizer) {
            guard handlesOverflow, let scroll = pan.view as? UIScrollView else { return }
            if pan.state == .began { startY = scroll.contentOffset.y }
            guard pan.state == .began || pan.state == .changed || pan.state == .ended else { return }
            let top = -scroll.adjustedContentInset.top
            let bottom = max(top, scroll.contentSize.height + scroll.adjustedContentInset.bottom - scroll.bounds.height)
            let projected = pan.state == .ended ? pan.velocity(in: scroll).y * 0.15 : 0
            let y = startY - pan.translation(in: scroll).y - projected
            scroll.setContentOffset(CGPoint(x: scroll.contentOffset.x, y: min(bottom, max(top, y))),
                                    animated: pan.state == .ended)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            otherGestureRecognizer === (boundary.view as? UIScrollView)?.panGestureRecognizer
        }
    }
}

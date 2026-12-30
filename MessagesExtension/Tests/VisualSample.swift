import UIKit
import XCTest

/// Compare visible output at a common scale. Ignore encoding metadata and tiny
/// channel changes from antialiasing on different simulator GPUs.
struct VisualSample {
    private static let side = 160
    private let pixels: [UInt8]

    init(_ image: UIImage) throws {
        let source = try XCTUnwrap(image.cgImage)
        let side = Self.side
        let context = try XCTUnwrap(CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.interpolationQuality = .high
        context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
        let bytes = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
        pixels = Array(UnsafeBufferPointer(start: bytes, count: side * side * 4))
    }

    func changedPixels(from other: VisualSample) -> Int {
        var count = 0
        for base in stride(from: 0, to: pixels.count, by: 4) {
            for index in base..<(base + 4) where abs(Int(pixels[index]) - Int(other.pixels[index])) > 24 {
                count += 1
                break
            }
        }
        return count
    }
}

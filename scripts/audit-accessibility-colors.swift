// Local QA only. Usage: swift scripts/audit-accessibility-colors.swift outputDirectory input.png ...
// Columns: original, luminance, protan, deutan, tritan. Full severity in linear sRGB.
// Machado et al. (2009), https://www.inf.ufrgs.br/~oliveira/pubs_files/CVD_Simulation/CVD_Simulation.html
import AppKit

let matrices: [[Double]] = [
    [1,0,0, 0,1,0, 0,0,1],
    Array(repeating: [0.2126,0.7152,0.0722], count: 3).flatMap { $0 },
    [0.152286,1.052583,-0.204868, 0.114503,0.786281,0.099216, -0.003882,-0.048116,1.051998],
    [0.367322,0.860646,-0.227968, 0.280085,0.672501,0.047413, -0.011820,0.042940,0.968881],
    [1.255528,-0.076749,-0.178779, -0.078411,0.930809,0.147602, 0.004733,0.691367,0.303900]
]
let linear = (0...255).map { n -> Double in
    let x = Double(n) / 255
    return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
}
func encode(_ x: Double) -> UInt8 {
    let c = x <= 0.0031308 ? 12.92*x : 1.055*pow(x, 1/2.4) - 0.055
    return UInt8(clamping: Int((255*c).rounded()))
}
guard CommandLine.arguments.count > 2 else { fatalError("Supply output directory and PNG inputs") }
let directory = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
for path in CommandLine.arguments.dropFirst(2) {
    try autoreleasepool {
        let url = URL(fileURLWithPath: path)
        guard let image = NSBitmapImageRep(data: try Data(contentsOf: url))?.cgImage else { fatalError(path) }
        let w = image.width, h = image.height, width = w * matrices.count
        let ctx = CGContext(data: nil, width: width, height: h, bitsPerComponent: 8,
                            bytesPerRow: width*4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(gray: 1, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: h))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
        for y in 0..<h {
            for x in 0..<w {
                let i = (y*width+x)*4
                let r = linear[Int(bytes[i])], g = linear[Int(bytes[i+1])], b = linear[Int(bytes[i+2])]
                for index in 1..<matrices.count {
                    let m = matrices[index]
                    for c in 0..<3 {
                        let j = c*3
                        bytes[i+4*w*index+c] = encode(m[j]*r + m[j+1]*g + m[j+2]*b)
                    }
                }
            }
        }
        let png = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
        try png.write(to: directory.appendingPathComponent(url.lastPathComponent))
    }
}

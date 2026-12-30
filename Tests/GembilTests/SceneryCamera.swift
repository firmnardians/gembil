import AppKit
import Metal
import QuartzCore
import Testing
@testable import Gembil
@testable import GembilCore

/// Takes pictures of a moving theme at any second, without a screen.
@MainActor final class SceneryCamera {
    let width, height: Int
    let seconds: Double
    private let stage: Stage, renderer: CARenderer, host = CALayer(), texture: any MTLTexture, queue: any MTLCommandQueue

    init(_ theme: Scenery.Theme, isDark: Bool = true, size: CGSize = CGSize(width: 1470, height: 33), scale: Int = 2, notch: ClosedRange<Double>? = nil) throws {
        stage = Stage(size: size, isDark: isDark, isMoving: true, backingScale: Double(scale), notch: notch)
        seconds = theme.build(on: stage)
        // The renderer counts in pixels.
        stage.root.transform = CATransform3DScale(stage.root.transform, Double(scale), Double(scale), 1)
        (width, height) = (Int(size.width) * scale, Int(size.height) * scale)
        let device = try #require(MTLCreateSystemDefaultDevice())
        queue = try #require(device.makeCommandQueue())
        let description = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        description.usage = [.renderTarget, .shaderRead]
        description.storageMode = .shared
        texture = try #require(device.makeTexture(descriptor: description))
        renderer = CARenderer(mtlTexture: texture, options: [kCARendererColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, kCARendererMetalCommandQueue: queue])
        host.frame = CGRect(x: 0, y: 0, width: width, height: height)
        host.addSublayer(stage.root)
        renderer.layer = host
        renderer.bounds = host.frame
        CATransaction.flush()
    }

    /// Blue, green, red and alpha of every pixel, from the bottom row up.
    func pixels(at time: Double) throws -> [UInt8] {
        renderer.beginFrame(atTime: stage.start + time, timeStamp: nil)
        renderer.addUpdate(host.frame)
        renderer.render()
        renderer.endFrame()
        let buffer = try #require(queue.makeCommandBuffer())
        buffer.commit()
        buffer.waitUntilCompleted()
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        texture.getBytes(&bytes, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        return bytes
    }

    func picture(at time: Double) throws -> CGImage {
        let bytes = try pixels(at: time), row = width * 4
        let upright = (0..<height).reversed().flatMap { bytes[$0 * row..<($0 + 1) * row] }
        let provider = try #require(CGDataProvider(data: Data(upright) as CFData))
        return try #require(CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: row, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
                                    provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent))
    }
}

import AppKit
import GembilCore
import SwiftUI

/// Shows one theme and builds it again when its size or its sharpness changes. A movie goes on with the next theme.
final class SceneryView: NSView {
    private(set) var theme: Scenery.Theme
    private let isDark, isMoving: Bool
    /// A small view shows only a part, around the best place of the theme.
    private let isExcerpt: Bool
    private var builtFor: (CGSize, CGFloat)?
    private let isMovie: Bool
    /// Tells which chapter a movie has reached.
    private let onChapter: (Scenery.Theme) -> Void
    private var nextChapter: Timer?
    private static let fade = 1.2

    init(_ theme: Scenery.Theme, isDark: Bool, isMoving: Bool, isExcerpt: Bool = false, isMovie: Bool = false, onChapter: @escaping (Scenery.Theme) -> Void = { _ in }) {
        self.isMovie = isMovie && isMoving
        self.onChapter = onChapter
        self.theme = theme
        self.isDark = isDark
        self.isMoving = isMoving
        self.isExcerpt = isExcerpt
        super.init(frame: .zero)
        layer = CALayer()
        layer?.masksToBounds = true
        wantsLayer = true
    }
    required init?(coder: NSCoder) { nil }

    override func layout() {
        super.layout()
        build()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        build()
    }

    /// Where the camera is, for a view as wide as the display.
    private var notch: ClosedRange<Double>? {
        guard let screen = window?.screen, let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea, left.maxX < right.minX else { return nil }
        return left.maxX - screen.frame.minX...right.minX - screen.frame.minX
    }

    private func build(isTurning: Bool = false) {
        let scale = window?.backingScaleFactor ?? 2
        guard bounds.height > 0, builtFor?.0 != bounds.size || builtFor?.1 != scale else { return }
        builtFor = (bounds.size, scale)
        let width = isExcerpt ? bounds.height * 40 : bounds.width
        let stage = Stage(size: CGSize(width: width, height: bounds.height), isDark: isDark, isMoving: isMoving, backingScale: scale, notch: isExcerpt ? nil : notch)
        let seconds = theme.build(on: stage)
        if isExcerpt { stage.root.position.x = bounds.width / 2 - width * theme.bestPlace }
        let before = isTurning ? layer?.sublayers?.last : nil
        layer?.sublayers = [before, stage.root].compactMap(\.self)
        nextChapter?.invalidate()
        if isTurning {
            let animation = CABasicAnimation(keyPath: "opacity")
            animation.fromValue = 0
            animation.duration = Self.fade
            stage.root.add(animation, forKey: "fade")
        }
        // The last chapter tells its story again until there is a new one.
        let next = isMovie ? theme.next : nil
        guard next != nil || before != nil else { return }
        if before != nil {
            after(Self.fade + 0.1) { view in
                before?.removeFromSuperlayer()
                if next != nil { view.after(seconds - 2 * Self.fade - 0.1) { $0.turn(to: next) } }
            }
        } else {
            after(seconds - Self.fade) { $0.turn(to: next) }
        }
    }

    private func after(_ seconds: Double, _ work: @escaping @MainActor (SceneryView) -> Void) {
        let timer = Timer(timeInterval: seconds, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { if let self { work(self) } }
        }
        // It must also fire while a menu is open.
        RunLoop.main.add(timer, forMode: .common)
        nextChapter = timer
    }

    private func turn(to next: Scenery.Theme?) {
        guard let next else { return }
        theme = next
        onChapter(next)
        builtFor = nil
        build(isTurning: true)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { nextChapter?.invalidate() }
    }
}

/// A still part of a theme for the settings.
struct SceneryPicture: NSViewRepresentable {
    let theme: Scenery.Theme
    let isDark: Bool
    func makeNSView(context: Context) -> SceneryView { SceneryView(theme, isDark: isDark, isMoving: false, isExcerpt: true) }
    func updateNSView(_ view: SceneryView, context: Context) {}
}

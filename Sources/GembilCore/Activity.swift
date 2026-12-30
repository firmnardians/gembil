import Foundation

/// Decides when a recording or sound should bring all icons back, because macOS hides its own controls for them as well.
public struct Activity: Equatable {
    /// What macOS tells about the screen.
    public struct Screen: Equatable {
        /// Something captures the screen. Stays true for about ten seconds after every screenshot.
        public var isWatched: Bool
        /// The Screenshot app (⇧⌘5) is choosing, taking a screenshot or recording.
        public var isScreenshotAppBusy: Bool
        public init(isWatched: Bool = false, isScreenshotAppBusy: Bool = false) {
            self.isWatched = isWatched
            self.isScreenshotAppBusy = isScreenshotAppBusy
        }
    }

    /// Longer than the trace of one screenshot.
    static let longestScreenshotTrace = 12.0
    /// Longer than choosing what to capture usually takes.
    static let longestChoice = 20.0
    /// Shorter sounds are alerts.
    static let shortestSound = 3.0
    /// Long enough for a break between two songs.
    static let longestSilence = 30.0

    private var watchStart: Date?
    private var screenshotAppStart: Date?
    private var hasRecording = false
    private var soundStart: Date?
    private var lastSound: Date?
    private var hasSound = false
    private var isDismissed = false
    /// True while all icons should show.
    public private(set) var isGoingOn = false

    public init() {}

    public mutating func update(_ screen: Screen, isPlaying: Bool, at now: Date) {
        watchStart = screen.isWatched ? watchStart ?? now : nil
        screenshotAppStart = screen.isScreenshotAppBusy ? screenshotAppStart ?? now : nil
        let watched = watchStart.map { now.timeIntervalSince($0) }
        // The app quits right after a screenshot, but stays while it records.
        let isAppRecording = watched ?? 0 > 0 && screenshotAppStart.map { $0 < watchStart! } ?? false
        let isLongChoice = screenshotAppStart.map { now.timeIntervalSince($0) >= Self.longestChoice } ?? false
        if isAppRecording || isLongChoice || watched ?? 0 >= Self.longestScreenshotTrace {
            hasRecording = true
        } else if !screen.isWatched {
            hasRecording = false
        }
        if isPlaying {
            soundStart = soundStart ?? now
            lastSound = now
            if now.timeIntervalSince(soundStart!) >= Self.shortestSound { hasSound = true }
        } else {
            soundStart = nil
            if now.timeIntervalSince(lastSound ?? .distantPast) >= Self.longestSilence { hasSound = false }
        }
        let isBusy = hasRecording || hasSound
        if !isBusy { isDismissed = false }
        isGoingOn = isBusy && !isDismissed
    }

    /// Hides the icons anyway, until this recording or sound is over.
    public mutating func dismiss() {
        isDismissed = true
        isGoingOn = false
    }
}

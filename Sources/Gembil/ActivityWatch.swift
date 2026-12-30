import CoreAudio
import Foundation
import GembilCore
import MenuBarPrivate

/// Looks once a second for a screen recording or sound. Neither needs a permission: Gembil only learns that there is one.
@MainActor
final class ActivityWatch: ObservableObject {
    @Published private(set) var isGoingOn = false

    var screen: () -> Activity.Screen = { Activity.Screen(isWatched: MBPIsScreenWatched(), isScreenshotAppBusy: MBPIsScreenshotAppBusy()) }
    var isSoundPlaying: () -> Bool = ActivityWatch.isSoundPlaying
    private var activity = Activity()
    private var watchesRecording = false
    private var watchesSound = false
    private var timer: Timer?

    func update(_ configuration: Configuration) {
        let recording = configuration.isCompact && configuration.showsAllWhileRecording
        let sound = configuration.isCompact && configuration.showsAllWhilePlaying
        guard recording != watchesRecording || sound != watchesSound else { return }
        (watchesRecording, watchesSound) = (recording, sound)
        timer?.invalidate()
        timer = nil
        activity = Activity()
        look()
        guard recording || sound else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.look() }
        }
        timer?.tolerance = 0.3
    }

    func look(at now: Date = Date()) {
        activity.update(watchesRecording ? screen() : Activity.Screen(), isPlaying: watchesSound && isSoundPlaying(), at: now)
        publish()
    }

    func dismiss() {
        activity.dismiss()
        publish()
    }

    private func publish() {
        if isGoingOn != activity.isGoingOn { isGoingOn = activity.isGoingOn }
    }

    // MARK: Sound

    private static func isSoundPlaying() -> Bool {
        var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyProcessObjectList, mScope: kAudioObjectPropertyScopeGlobal,
                                                 mElement: kAudioObjectPropertyElementMain)
        let system = AudioObjectID(kAudioObjectSystemObject)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return false }
        var processes = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &processes) == noErr else { return false }
        return processes.prefix(Int(size) / MemoryLayout<AudioObjectID>.size).contains { process in
            // systemsoundserverd plays the alerts of every app.
            read(process, kAudioProcessPropertyIsRunningOutput, UInt32(0)) != 0
                && read(process, kAudioProcessPropertyBundleID, "" as CFString) as String != "systemsoundserverd"
        }
    }

    private static func read<Value>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector, _ fallback: Value) -> Value {
        var address = AudioObjectPropertyAddress(mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        var value = fallback
        var size = UInt32(MemoryLayout<Value>.size)
        let status = withUnsafeMutablePointer(to: &value) { AudioObjectGetPropertyData(object, &address, 0, nil, &size, $0) }
        return status == noErr ? value : fallback
    }
}

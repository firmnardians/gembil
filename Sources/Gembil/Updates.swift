import AppKit
import Sparkle

/// Finds, downloads and installs new versions with Sparkle, shown in Gembil's own settings.
/// A new version is downloaded by itself, but installed only after the user clicks Install.
@MainActor
final class Updates: NSObject, ObservableObject {
    enum Phase: Equatable {
        case idle, checking, upToDate, installing
        case downloading(Double)
        case ready(version: String)
        case failed(whileInstalling: Bool)
    }

    @Published private(set) var phase: Phase
    /// False in builds without an update feed or public key, such as local builds and tests.
    @Published private(set) var isAvailable: Bool
    /// Sparkle keeps this setting. It is on until the user turns it off (SUEnableAutomaticChecks in Info.plist).
    @Published private(set) var isAutomatic = true

    private var updater: SPUUpdater?
    /// Answers Sparkle once the new version is ready.
    private var answer: ((SPUUserUpdateChoice) -> Void)?
    private var version = ""
    private var expected: UInt64 = 0, received: UInt64 = 0
    /// Problems in a check that the user did not ask for stay silent, such as having no internet.
    private var userAsked = false

    init(phase: Phase = .idle, isAvailable: Bool = false) {
        self.phase = phase
        self.isAvailable = isAvailable
    }

    func start() {
        let info = Bundle.main.infoDictionary ?? [:]
        guard Bundle.main.bundleURL.pathExtension == "app",
              info["SUFeedURL"] is String, let key = info["SUPublicEDKey"] as? String, !key.isEmpty else { return }
        let updater = SPUUpdater(hostBundle: .main, applicationBundle: .main, userDriver: self, delegate: nil)
        // "Automatic" in Sparkle also installs without asking, so Gembil starts the download itself instead.
        updater.automaticallyDownloadsUpdates = false
        do { try updater.start() } catch {
            log("updates are off: \(error.localizedDescription)")
            return
        }
        self.updater = updater
        isAvailable = true
        isAutomatic = updater.automaticallyChecksForUpdates
        // Once when Gembil opens. After that Sparkle checks once a day.
        if isAutomatic { updater.checkForUpdatesInBackground() }
    }

    func setAutomatic(_ on: Bool) {
        updater?.automaticallyChecksForUpdates = on
        isAutomatic = on
    }

    func check() {
        guard let updater, updater.canCheckForUpdates, answer == nil else { return }
        userAsked = true
        updater.checkForUpdates()
    }

    func install() {
        guard let answer else { return }
        self.answer = nil
        userAsked = true
        phase = .installing
        answer(.install)
    }

    /// Sparkle would install a version that is ready when the app quits. Without the user's click, cancel it instead.
    /// Returns true when the app should wait a moment for the cancellation to reach the installer.
    func cancelBeforeQuitting() -> Bool {
        guard let answer else { return false }
        self.answer = nil
        answer(.skip)
        return true
    }

    private func waitForUser(_ reply: @escaping (SPUUserUpdateChoice) -> Void) {
        answer = reply
        phase = .ready(version: version)
    }
}

extension Updates: SPUUserDriver {
    func show(_ request: SPUUpdatePermissionRequest, reply: @escaping (SUUpdatePermissionResponse) -> Void) {
        reply(SUUpdatePermissionResponse(automaticUpdateChecks: isAutomatic, sendSystemProfile: false))
    }

    func showUserInitiatedUpdateCheck(cancellation: @escaping () -> Void) { phase = .checking }

    func showUpdateFound(with item: SUAppcastItem, state: SPUUserUpdateState, reply: @escaping (SPUUserUpdateChoice) -> Void) {
        version = item.displayVersionString
        if item.isInformationOnlyUpdate {
            reply(.dismiss)
        } else if state.stage == .installing {
            // Prepared earlier and still waiting. Answering now would install it right away.
            waitForUser(reply)
        } else {
            phase = .downloading(0)
            reply(.install)
        }
    }

    func showDownloadInitiated(cancellation: @escaping () -> Void) { (expected, received) = (0, 0) }
    func showDownloadDidReceiveExpectedContentLength(_ length: UInt64) { expected = length }
    func showDownloadDidReceiveData(ofLength length: UInt64) {
        received += length
        // Whole percents only, so the view is not redrawn for every small piece.
        let percent = expected > 0 ? min(100, received * 100 / expected) : 0
        if phase != .downloading(Double(percent) / 100) { phase = .downloading(Double(percent) / 100) }
    }
    func showDownloadDidStartExtractingUpdate() { phase = .downloading(1) }
    func showExtractionReceivedProgress(_ progress: Double) {}

    func showReady(toInstallAndRelaunch reply: @escaping (SPUUserUpdateChoice) -> Void) { waitForUser(reply) }

    func showInstallingUpdate(withApplicationTerminated applicationTerminated: Bool, retryTerminatingApplication: @escaping () -> Void) {
        phase = .installing
    }

    func showUpdateNotFoundWithError(_ error: Error, acknowledgement: @escaping () -> Void) {
        phase = .upToDate
        userAsked = false
        acknowledgement()
    }

    func showUpdaterError(_ error: Error, acknowledgement: @escaping () -> Void) {
        log("update failed: \(error)")
        phase = userAsked ? .failed(whileInstalling: phase == .installing) : .idle
        userAsked = false
        acknowledgement()
    }

    func showUpdateInstalledAndRelaunched(_ relaunched: Bool, acknowledgement: @escaping () -> Void) { acknowledgement() }

    func dismissUpdateInstallation() {
        answer = nil
        switch phase {
        case .upToDate, .failed: break
        default: phase = .idle
        }
    }

    func showUpdateReleaseNotes(with downloadData: SPUDownloadData) {}
    func showUpdateReleaseNotesFailedToDownloadWithError(_ error: Error) {}
}

import AppKit
import ServiceManagement

/// Opens Gembil when the user logs in. macOS keeps this setting, and the user can also change it in System Settings.
@MainActor
final class LoginItem: ObservableObject {
    @Published private(set) var isOn = false
    /// macOS waits for the user to allow it in System Settings.
    @Published private(set) var needsApproval = false
    @Published private(set) var hasFailed = false

    init() {
        refresh()
        NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    func set(_ value: Bool) {
        do {
            try value ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
            hasFailed = false
        } catch {
            log("open at login: \(error.localizedDescription)")
            hasFailed = SMAppService.mainApp.status != .requiresApproval
        }
        refresh()
    }

    func openSystemSettings() { SMAppService.openSystemSettingsLoginItems() }

    private func refresh() {
        let status = SMAppService.mainApp.status
        isOn = status == .enabled || status == .requiresApproval
        needsApproval = status == .requiresApproval
    }
}

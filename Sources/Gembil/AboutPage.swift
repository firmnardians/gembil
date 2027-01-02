import SwiftUI

/// The version, a way to support Gembil, and the updates.
struct AboutPage: View {
    @ObservedObject var updates: Updates
    var showWelcome: () -> Void = {}
    private static let coffee = URL(string: "https://ko-fi.com/molabilab")!

    var body: some View {
        Form {
            Section {
                LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Development")
                LabeledContent("How Gembil works") { Button("Show Welcome", action: showWelcome) }
                LabeledContent("Gembil is free. Do you like it?") {
                    Button("Buy Us a Coffee", systemImage: "cup.and.saucer.fill") { NSWorkspace.shared.open(Self.coffee) }
                }
            } header: {
                VStack(spacing: 4) {
                    Image(nsImage: Mascot.full.image).accessibilityHidden(true)
                    Text("Gembil").font(.title2.bold())
                }
                .frame(maxWidth: .infinity)
            }
            Section {
                if updates.isAvailable {
                    Toggle("Look for updates automatically", isOn: Binding(get: { updates.isAutomatic }, set: { updates.setAutomatic($0) }))
                    LabeledContent {
                        switch updates.phase {
                        case .ready: Button("Install and Relaunch", action: updates.install).buttonStyle(.borderedProminent)
                        case .idle, .upToDate, .failed: Button("Check Now", action: updates.check)
                        case .checking, .downloading, .installing: ProgressView().controlSize(.small)
                        }
                    } label: {
                        Text(updates.phase.label)
                    }
                } else {
                    Text("This build does not look for updates.").foregroundStyle(.secondary)
                }
            } header: {
                Text("Updates")
            } footer: {
                if updates.isAvailable {
                    Text("Gembil only connects to GitHub, to find and download new versions. It installs them only when you click.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .formStyle(.grouped)
    }
}

extension Updates.Phase {
    var isReady: Bool { if case .ready = self { true } else { false } }

    var label: String {
        switch self {
        case .idle: "Look for a new version"
        case .checking: "Looking for a new version…"
        case .upToDate: "Gembil is up to date."
        case .downloading(let part): "Downloading, \(Int(part * 100))%"
        case .ready(let version): "Gembil \(version) is ready to install."
        case .installing: "Installing…"
        case .failed(whileInstalling: true): "The update could not be installed. Try again, or download it from GitHub."
        case .failed: "Could not check for updates. Check your internet connection and try again."
        }
    }
}

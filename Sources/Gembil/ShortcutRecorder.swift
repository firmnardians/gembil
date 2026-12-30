import GembilCore
import SwiftUI

/// Click, then press the keys. Escape cancels.
struct ShortcutRecorder: View {
    @ObservedObject var model: AppModel
    let target: ShortcutTarget
    @ViewState private var monitor: Any?
    @ViewState private var problem: String?

    var body: some View {
        LabeledContent {
            HStack(spacing: 6) {
                Button(monitor != nil ? "Press the keys…" : model.shortcut(for: target)?.label ?? "Record shortcut") {
                    monitor == nil ? start() : stop()
                }
                if monitor == nil, model.shortcut(for: target) != nil {
                    Button("Remove shortcut", systemImage: "xmark.circle.fill") {
                        problem = nil
                        model.setShortcut(nil, for: target)
                    }
                    .labelStyle(.iconOnly).buttonStyle(.plain).foregroundStyle(.secondary)
                }
            }
        } label: {
            Text("Keyboard shortcut")
            if let problem {
                Text(problem).foregroundStyle(.red)
            } else if model.refusedShortcuts.contains(target) {
                Text("macOS refused this shortcut. Try other keys.").foregroundStyle(.red)
            }
        }
        .onDisappear(perform: stop)
    }

    private func start() {
        problem = nil
        model.isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode != 53 { record(event) }
            stop()
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        guard let shortcut = Shortcut(event) else {
            problem = "Include ⌘, ⌃ or ⌥."
            return
        }
        if let owner = model.configuration.owner(of: shortcut, except: target) {
            problem = "\(shortcut.label) is already used for “\(owner)”."
            return
        }
        model.setShortcut(shortcut, for: target)
    }

    private func stop() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
        model.isRecording = false
    }
}

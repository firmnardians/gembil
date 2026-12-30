import AppKit
import GembilCore
import SwiftUI

/// The window that greets a new user. Without it, Gembil would only be one more icon in a full menu bar.
@MainActor
final class WelcomeWindow: NSObject, NSWindowDelegate {
    static let size = NSSize(width: 500, height: 600)
    private let model: AppModel
    private(set) var window: NSWindow?

    init(model: AppModel) { self.model = model }

    func show() {
        if window == nil {
            let page = WelcomePage(model: model, hider: model.hider, loginItem: model.loginItem) { [weak self] in self?.window?.close() }
            let new = NSWindow(contentViewController: NSHostingController(rootView: page))
            new.title = "Welcome to Gembil"
            new.styleMask = [.titled, .closable]
            new.isReleasedWhenClosed = false
            new.delegate = self
            new.setContentSize(Self.size)
            new.center()
            window = new
        }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    /// Closing it early also counts as seen. Quitting does not, so it comes back from the Applications folder.
    func windowWillClose(_ notification: Notification) {
        window = nil
        model.needsWelcome = false
    }
}

struct WelcomePage: View {
    enum Step: Int { case hello, icons, extras }

    @ObservedObject var model: AppModel
    @ObservedObject var hider: IconHider
    @ObservedObject var loginItem: LoginItem
    /// macOS hides Gembil's own icon when it runs from another folder.
    var isInApplications = Bundle.main.bundlePath.hasPrefix("/Applications/")
    @ViewState var step = Step.hello
    let close: () -> Void

    private var isCompact: Bool { model.configuration.isCompact }

    var body: some View {
        VStack(spacing: 0) {
            SampleScreen(configuration: model.configuration, isDemo: step == .hello)
                .frame(height: step == .hello ? 290 : 84)
                .padding([.horizontal, .top], 20)
            VStack(spacing: 8) {
                Text(title).font(.title.bold()).accessibilityAddTraits(.isHeader)
                Text(text).foregroundStyle(.secondary).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 44).padding(.top, 20)
            content.frame(maxHeight: .infinity)
            Divider()
            buttons.padding(.horizontal, 20).padding(.vertical, 14)
        }
        .frame(width: WelcomeWindow.size.width, height: WelcomeWindow.size.height)
    }

    private var title: String {
        switch step {
        case .hello: "Meet Gembil"
        case .icons: "Which icons should stay?"
        case .extras: "Make it yours"
        }
    }

    private var text: String {
        switch step {
        case .hello: "This hamster lives in your menu bar and keeps the icons you rarely need in its cheeks. Click it to see them again."
        case .icons: "Turn on the apps that you always want to see.\nThe others stay one click away."
        case .extras: "Click the hamster to see hidden icons.\nRight-click it for modes and settings."
        }
    }

    @ViewBuilder private var content: some View {
        switch step {
        case .hello:
            if isInApplications {
                Label("Gembil needs no permissions and no account.", systemImage: "checkmark.shield").foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) {
                    Label("Gembil is not in the Applications folder yet", systemImage: "exclamationmark.triangle.fill").fontWeight(.semibold)
                    Text("macOS hides the hamster when Gembil runs from anywhere else. Quit, drag Gembil to Applications, and open it from there.")
                        .foregroundStyle(.secondary).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    Button("Quit Gembil") { NSApp.terminate(nil) }
                }
                .padding(.horizontal, 44)
            }
        case .icons:
            Form {
                Section {
                    AppToggles(model: model, mode: model.configuration.currentMode)
                } footer: {
                    Text("Every running app is listed, because Gembil cannot tell which ones have a menu bar icon.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .formStyle(.grouped)
        case .extras:
            Form {
                if hider.isRefused {
                    Label("This version of macOS refuses to hide icons, so all of them stay visible.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
                Section {
                    Toggle("Decorate the menu bar", isOn: Binding(get: { model.configuration.color.isOn }, set: decorate))
                    LazyVGrid(columns: [GridItem(spacing: 12), GridItem()], spacing: 12) {
                        ForEach(Scenery.Theme.allCases, id: \.self) { theme in
                            ThemeCard(theme: theme, isDark: model.hasDarkBar,
                                      isChosen: model.configuration.color.isOn && model.configuration.scenery.theme == theme) { decorate(theme) }
                        }
                    }
                    .padding(.vertical, 4)
                }
                LoginToggle(loginItem: loginItem)
            }
            .formStyle(.grouped)
        }
    }

    private var buttons: some View {
        HStack {
            if step != .hello { Button("Back") { go(-1) } }
            Spacer()
            if step == .icons, !isCompact { Button("Not Now") { go(1) } }
            Button(step == .extras ? "Done" : step == .icons && !isCompact ? "Hide the Others" : "Continue") {
                if step == .icons { model.configuration.isCompact = true }
                if step == .extras { close() } else { go(1) }
            }
            .keyboardShortcut(.defaultAction)
        }
        .controlSize(.large)
    }

    private func go(_ by: Int) { step = Step(rawValue: step.rawValue + by) ?? step }

    private func decorate(_ isOn: Bool) {
        // Somebody who never chose a color sees a theme first.
        if isOn, model.configuration.scenery.theme == nil, model.configuration.color == BarColor() { return decorate(.winter) }
        model.configuration.color.isOn = isOn
    }

    private func decorate(_ theme: Scenery.Theme) {
        var configuration = model.configuration
        configuration.color.isOn = true
        configuration.scenery.theme = theme
        model.configuration = configuration
    }
}

/// A small drawn screen, whose menu bar shows what the choices do.
private struct SampleScreen: View {
    let configuration: Configuration
    /// Takes the icons in and out again, to show the idea.
    let isDemo: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let hidden = ["envelope.fill", "bell.fill", "paperplane.fill", "cloud.sun.fill", "externaldrive.fill", "bolt.fill", "camera.fill"]
    private static let visible = ["music.note", "bubble.left.fill"]

    var body: some View {
        TimelineView(.periodic(from: .now, by: 2.4)) { context in
            let isOdd = Int(context.date.timeIntervalSinceReferenceDate / 2.4) % 2 == 1
            let mascot: Mascot = isDemo ? (isOdd && !reduceMotion ? .open : .full) : configuration.isCompact ? .full : .asleep
            VStack(spacing: 0) {
                bar(mascot)
                if isDemo {
                    Image(nsImage: mascot.image).resizable().scaledToFit().padding(.vertical, 18).frame(maxHeight: .infinity)
                } else {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .background(LinearGradient(colors: [Color(red: 0.56, green: 0.55, blue: 1), Color(red: 0.36, green: 0.79, blue: 0.86)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .animation(reduceMotion ? nil : .spring(duration: 0.5), value: mascot)
        }
        .clipShape(.rect(cornerRadius: 14))
        .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(.primary.opacity(0.12)) }
        .accessibilityHidden(true)
    }

    private func bar(_ mascot: Mascot) -> some View {
        HStack(spacing: 11) {
            Spacer()
            if mascot != .full { symbols(Self.hidden).transition(.scale(scale: 0.2, anchor: .trailing).combined(with: .opacity)) }
            if mascot != .open { symbols(Self.visible).transition(.opacity) }
            Image(nsImage: mascot.menuBarImage)
            symbols(["wifi", "battery.75percent"])
            Text("09:41").monospacedDigit()
        }
        .font(.system(size: 13, weight: .medium))
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .frame(height: 33)
        .background { background }
    }

    private func symbols(_ names: [String]) -> some View {
        HStack(spacing: 11) { ForEach(names, id: \.self) { Image(systemName: $0) } }
    }

    @ViewBuilder private var background: some View {
        let color = configuration.color
        Color(red: 0.17, green: 0.13, blue: 0.5)
        if color.isOn, let theme = configuration.scenery.theme {
            SceneryPicture(theme: theme, isDark: true).id(theme)
        } else if color.isOn {
            LinearGradient(colors: [color.start, color.isGradient ? color.end : color.start].map { Color(nsColor: $0.nsColor) }, startPoint: .leading, endPoint: .trailing)
                .opacity(color.opacity)
        }
    }
}

import GembilCore
import SwiftUI

struct CompactPage: View {
    @ObservedObject var model: AppModel
    @ObservedObject var hider: IconHider
    @ObservedObject var loginItem: LoginItem

    private var mascot: Mascot { Mascot(isCompact: model.configuration.isCompact && !hider.isRefused && !hider.isPaused, isRevealed: hider.isRevealed) }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $model.configuration.isCompact) {
                    Text("Compact menu bar")
                    Text("Only the icons you choose stay visible. Click Gembil to see the rest.")
                }
                if hider.isRefused {
                    Label("This version of macOS refuses to hide icons, so all of them stay visible.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
                Picker("Mode", selection: $model.configuration.currentModeID) {
                    ForEach(model.configuration.modes) { Text($0.name).tag($0.id) }
                }
            } header: {
                MascotView(mascot: mascot).frame(maxWidth: .infinity)
            } footer: {
                Text("While the menu bar is compact, macOS also hides some of its own icons, such as Focus, and the clock may not respond to clicks.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Section("Showing hidden icons") {
                Picker("Hide them again", selection: $model.configuration.revealSeconds) {
                    ForEach([5.0, 8, 15, 30], id: \.self) { Text("After \(Int($0)) seconds").tag($0) }
                    Text("When I click Gembil again").tag(0.0)
                }
                ShortcutRecorder(model: model, target: .toggle)
            }
            Section {
                Toggle("While the screen is recorded", isOn: $model.configuration.showsAllWhileRecording)
                Toggle("While music or other sound plays", isOn: $model.configuration.showsAllWhilePlaying)
            } header: {
                Text("Showing all icons")
            } footer: {
                Text("macOS hides its recording and music controls while any icon is hidden. Click Gembil to hide the icons anyway.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Section {
                LoginToggle(loginItem: loginItem)
            }
        }
        .formStyle(.grouped)
    }
}

struct LoginToggle: View {
    @ObservedObject var loginItem: LoginItem

    var body: some View {
        Toggle(isOn: Binding(get: { loginItem.isOn }, set: { loginItem.set($0) })) {
            Text("Open at login")
            if loginItem.hasFailed { Text("macOS refused. Make sure Gembil is in the Applications folder.").foregroundStyle(.red) }
        }
        if loginItem.needsApproval {
            LabeledContent("Allow Gembil in System Settings first.") {
                Button("Open System Settings") { loginItem.openSystemSettings() }
            }
        }
    }
}

struct ModesPage: View {
    @ObservedObject var model: AppModel
    @ViewState private var selection: UUID?

    private var mode: Mode {
        model.configuration.modes.first { $0.id == selection } ?? model.configuration.currentMode
    }

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                List(selection: Binding(get: { mode.id }, set: { selection = $0 })) {
                    ForEach(model.configuration.modes) { item in
                        HStack {
                            Text(item.name.isEmpty ? "Untitled" : item.name)
                            Spacer()
                            if model.configuration.isCompact, item.id == model.configuration.currentModeID {
                                Image(systemName: "checkmark").foregroundStyle(.secondary).accessibilityLabel("In use")
                            }
                        }
                        .tag(item.id)
                    }
                }
                .scrollContentBackground(.hidden)
                Divider()
                HStack {
                    Button("Add mode", systemImage: "plus") { selection = model.configuration.addMode() }
                    Button("Remove mode", systemImage: "minus") {
                        model.configuration.removeMode(mode.id)
                        selection = nil
                    }
                    .disabled(model.configuration.modes.count == 1)
                    Spacer()
                }
                .labelStyle(.iconOnly).buttonStyle(.borderless).padding(8)
            }
            .frame(width: 160)
            Divider()
            Form {
                Section {
                    TextField("Name", text: Binding(get: { mode.name }, set: { name in model.configuration.update(mode.id) { $0.name = name } }))
                    ShortcutRecorder(model: model, target: .mode(mode.id))
                    if mode.id != model.configuration.currentModeID || !model.configuration.isCompact {
                        Button("Use This Mode") { model.choose(mode.id) }
                    }
                }
                Section {
                    AppToggles(model: model, mode: mode)
                } header: {
                    Text("Always visible")
                } footer: {
                    Text("Gembil cannot tell which apps have a menu bar icon, so every running app is listed here.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .formStyle(.grouped)
            .id(mode.id)
        }
    }
}

/// One switch per running app, for the icons that stay visible in a mode.
struct AppToggles: View {
    @ObservedObject var model: AppModel
    @ObservedObject private var newApps: NewApps
    let mode: Mode

    init(model: AppModel, mode: Mode) {
        self.model = model
        self.mode = mode
        newApps = model.newApps
    }

    var body: some View {
        ForEach(model.appChoices(for: mode)) { app in
            Toggle(isOn: Binding(
                get: { mode.visibleApps.contains(app.id) },
                set: { isOn in
                    model.configuration.update(mode.id) {
                        if isOn { $0.visibleApps.insert(app.id) } else { $0.visibleApps.remove(app.id) }
                    }
                })) {
                HStack {
                    Image(nsImage: app.icon).resizable().frame(width: 20, height: 20)
                    VStack(alignment: .leading) {
                        Text(app.name)
                        if newApps.waiting.contains(where: { $0.id == app.id }) { Text("New").font(.caption).foregroundStyle(.blue) }
                        if app.isOutsideApplications {
                            Text("Outside the Applications folder, so it is always hidden").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .disabled(app.isOutsideApplications)
        }
    }
}

struct SeparatorsPage: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            Section {
                ForEach($model.configuration.separators) { $separator in
                    HStack {
                        Picker("Kind", selection: $separator.kind) {
                            ForEach(Separator.Kind.allCases, id: \.self) { Text($0.title).tag($0) }
                        }
                        .labelsHidden().fixedSize()
                        switch separator.kind {
                        case .label: TextField("Text", text: $separator.text, prompt: Text("Type a group name, such as Work")).labelsHidden()
                        case .space: Slider(value: $separator.width, in: 6...60) { Text("Width") }.labelsHidden()
                        case .line, .dot: Spacer()
                        }
                        Button("Remove separator", systemImage: "trash") {
                            model.configuration.separators.removeAll { $0.id == separator.id }
                        }
                        .labelStyle(.iconOnly).buttonStyle(.borderless)
                    }
                }
                Menu("Add Separator") {
                    ForEach(Separator.Kind.allCases, id: \.self) { kind in
                        Button(kind.title) { model.configuration.separators.append(Separator(kind: kind)) }
                    }
                }
                .fixedSize()
            } footer: {
                Text("New separators appear in the menu bar. Hold ⌘ and drag a separator, or any icon, to change the order.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
    }
}

extension Separator.Kind {
    var title: String {
        switch self {
        case .line: "Line"
        case .dot: "Dot"
        case .space: "Space"
        case .label: "Label"
        }
    }
}

struct BackgroundPage: View {
    @ObservedObject var model: AppModel
    private var color: BarColor { model.configuration.color }
    private var scenery: Scenery { model.configuration.scenery }
    /// With one display there is nothing to choose, unless it was turned off while there were more.
    private var hasDisplayChoice: Bool { model.displays.count > 1 || model.displays.contains { model.configuration.plainDisplays.contains($0.id) } }

    private enum Style { case color, gradient, theme }
    private var style: Binding<Style> {
        Binding(get: { scenery.theme != nil ? .theme : color.isGradient ? .gradient : .color },
                set: { new in
                    var configuration = model.configuration
                    configuration.scenery.theme = new == .theme ? configuration.scenery.theme ?? .winter : nil
                    if new != .theme { configuration.color.isGradient = new == .gradient }
                    model.configuration = configuration
                })
    }

    var body: some View {
        Form {
            Section {
                Toggle("Decorate the menu bar", isOn: $model.configuration.color.isOn)
                Picker("Style", selection: style) {
                    Text("One color").tag(Style.color)
                    Text("Gradient").tag(Style.gradient)
                    Text("Theme").tag(Style.theme)
                }
                .pickerStyle(.segmented)
                .disabled(!color.isOn)
            }
            if hasDisplayChoice {
                Section("Show on") {
                    ForEach(model.displays) { display in
                        Toggle(display.name, isOn: Binding(
                            get: { !model.configuration.plainDisplays.contains(display.id) },
                            set: { isOn in
                                if isOn { model.configuration.plainDisplays.remove(display.id) } else { model.configuration.plainDisplays.insert(display.id) }
                            }))
                    }
                }
                .disabled(!color.isOn)
            }
            Group {
                if let theme = scenery.theme { themes(theme) } else { colors }
            }
            .disabled(!color.isOn)
        }
        .formStyle(.grouped)
    }

    private func themes(_ chosen: Scenery.Theme) -> some View {
        Section {
            LazyVGrid(columns: [GridItem(spacing: 12), GridItem()], spacing: 12) {
                ForEach(Scenery.Theme.allCases, id: \.self) { theme in
                    ThemeCard(theme: theme, isDark: model.hasDarkBar, isChosen: theme == chosen) { model.configuration.scenery.theme = theme }
                }
            }
            .padding(.vertical, 4)
            Toggle("Move", isOn: $model.configuration.scenery.isMoving)
            Toggle(isOn: $model.configuration.scenery.isMovie) {
                Text("Play as a movie")
                Text("Follows the golden star from the theme you choose to the last one.")
            }
            .disabled(!scenery.isMoving)
            Slider(value: $model.configuration.scenery.opacity, in: 0.3...1) { Text("Strength") }
        } footer: {
            Text("Themes stand still in Low Power Mode and when Reduce Motion is on. They turn light or dark to suit the menu bar text.")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var colors: some View {
        Section {
            RoundedRectangle(cornerRadius: 6)
                .fill(LinearGradient(colors: [color.start, color.isGradient ? color.end : color.start].map { Color(nsColor: $0.nsColor) },
                                     startPoint: .leading, endPoint: .trailing))
                .opacity(color.opacity).frame(height: 24).accessibilityHidden(true)
            ColorPicker(color.isGradient ? "Left color" : "Color", selection: binding(\.start), supportsOpacity: false)
            if color.isGradient { ColorPicker("Right color", selection: binding(\.end), supportsOpacity: false) }
            Slider(value: $model.configuration.color.opacity, in: 0.1...1) { Text("Strength") }
        } footer: {
            Text("macOS picks the color of the menu bar text from your wallpaper. If the text is hard to read, lower the strength.")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func binding(_ key: WritableKeyPath<BarColor, BarColor.RGB>) -> Binding<Color> {
        Binding(get: { Color(nsColor: color[keyPath: key].nsColor) },
                set: { model.configuration.color[keyPath: key] = BarColor.RGB(NSColor($0)) })
    }
}

/// A picture of a theme to choose it with.
struct ThemeCard: View {
    let theme: Scenery.Theme
    let isDark, isChosen: Bool
    let choose: () -> Void

    var body: some View {
        Button(action: choose) {
            VStack(alignment: .leading, spacing: 5) {
                SceneryPicture(theme: theme, isDark: isDark).id(isDark)
                    .frame(height: 40)
                    .clipShape(.rect(cornerRadius: 7))
                    .overlay { RoundedRectangle(cornerRadius: 7).strokeBorder(isChosen ? Color.accentColor : .primary.opacity(0.15), lineWidth: isChosen ? 3 : 1) }
                Text(theme.title).fontWeight(isChosen ? .semibold : .regular)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(theme.story)
        .accessibilityHint(theme.story)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

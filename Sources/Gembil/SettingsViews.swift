import GembilCore
import SwiftUI

struct CompactPage: View {
    @ObservedObject var model: AppModel
    @ObservedObject var hider: IconHider
    @ObservedObject var loginItem: LoginItem

    private var mascot: Mascot { Mascot(isCompact: model.configuration.isCompact && !hider.isRefused, isRevealed: hider.isRevealed) }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $model.configuration.isCompact) {
                    Text("Ringkas menu bar")
                    Text("Hanya ikon pilihan Anda yang tampil. Klik Gembil untuk melihat sisanya.")
                }
                if hider.isRefused {
                    Label("Versi macOS ini menolak menyembunyikan ikon, jadi semua ikon tetap tampil.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
                Picker("Mode", selection: $model.configuration.currentModeID) {
                    ForEach(model.configuration.modes) { Text($0.name).tag($0.id) }
                }
            } header: {
                MascotView(mascot: mascot).frame(maxWidth: .infinity)
            } footer: {
                Text("Selama menu bar diringkas, macOS juga menyembunyikan beberapa ikonnya sendiri, seperti Focus dan Now Playing, dan jam mungkin tidak bisa diklik.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Section("Menampilkan ikon tersembunyi") {
                Picker("Ringkas lagi", selection: $model.configuration.revealSeconds) {
                    ForEach([5.0, 8, 15, 30], id: \.self) { Text("Setelah \(Int($0)) detik").tag($0) }
                    Text("Saat Gembil diklik lagi").tag(0.0)
                }
                ShortcutRecorder(model: model, target: .toggle)
            }
            Section {
                Toggle(isOn: Binding(get: { loginItem.isOn }, set: { loginItem.set($0) })) {
                    Text("Buka otomatis saat Mac menyala")
                    if loginItem.hasFailed { Text("macOS menolak. Pastikan Gembil ada di folder Applications.").foregroundStyle(.red) }
                }
                if loginItem.needsApproval {
                    LabeledContent("Izinkan Gembil di System Settings dulu.") {
                        Button("Buka System Settings") { loginItem.openSystemSettings() }
                    }
                }
            }
        }
        .formStyle(.grouped)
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
                            Text(item.name.isEmpty ? "Tanpa nama" : item.name)
                            Spacer()
                            if model.configuration.isCompact, item.id == model.configuration.currentModeID {
                                Image(systemName: "checkmark").foregroundStyle(.secondary).accessibilityLabel("Sedang dipakai")
                            }
                        }
                        .tag(item.id)
                    }
                }
                .scrollContentBackground(.hidden)
                Divider()
                HStack {
                    Button("Tambah mode", systemImage: "plus") { selection = model.configuration.addMode() }
                    Button("Hapus mode", systemImage: "minus") {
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
                    TextField("Nama", text: Binding(get: { mode.name }, set: { name in model.configuration.update(mode.id) { $0.name = name } }))
                    ShortcutRecorder(model: model, target: .mode(mode.id))
                    if mode.id != model.configuration.currentModeID || !model.configuration.isCompact {
                        Button("Pakai mode ini") { model.choose(mode.id) }
                    }
                }
                Section {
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
                                    if app.isOutsideApplications {
                                        Text("Di luar folder Applications, jadi selalu ikut tersembunyi").font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .disabled(app.isOutsideApplications)
                    }
                } header: {
                    Text("Selalu tampil")
                } footer: {
                    Text("Gembil tidak bisa tahu aplikasi mana yang punya ikon di menu bar, jadi semua aplikasi yang berjalan ada di sini.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .formStyle(.grouped)
            .id(mode.id)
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
                        Picker("Jenis", selection: $separator.kind) {
                            ForEach(Separator.Kind.allCases, id: \.self) { Text($0.title).tag($0) }
                        }
                        .labelsHidden().fixedSize()
                        switch separator.kind {
                        case .label: TextField("Teks", text: $separator.text, prompt: Text("Ketik nama kelompok, misalnya Kerja")).labelsHidden()
                        case .space: Slider(value: $separator.width, in: 6...60) { Text("Lebar") }.labelsHidden()
                        case .line, .dot: Spacer()
                        }
                        Button("Hapus pemisah", systemImage: "trash") {
                            model.configuration.separators.removeAll { $0.id == separator.id }
                        }
                        .labelStyle(.iconOnly).buttonStyle(.borderless)
                    }
                }
                Menu("Tambah pemisah") {
                    ForEach(Separator.Kind.allCases, id: \.self) { kind in
                        Button(kind.title) { model.configuration.separators.append(Separator(kind: kind)) }
                    }
                }
                .fixedSize()
            } footer: {
                Text("Pemisah baru muncul di menu bar. Tahan ⌘ lalu geser pemisah atau ikon apa pun untuk mengatur urutannya.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
    }
}

extension Separator.Kind {
    var title: String {
        switch self {
        case .line: "Garis"
        case .dot: "Titik"
        case .space: "Jarak"
        case .label: "Label"
        }
    }
}

struct ColorPage: View {
    @ObservedObject var model: AppModel
    private var color: BarColor { model.configuration.color }

    var body: some View {
        Form {
            Section {
                Toggle("Warnai menu bar", isOn: $model.configuration.color.isOn)
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [color.start, color.isGradient ? color.end : color.start].map { Color(nsColor: $0.nsColor) },
                                         startPoint: .leading, endPoint: .trailing))
                    .opacity(color.opacity).frame(height: 24).accessibilityHidden(true)
            }
            Section {
                Picker("Gaya", selection: $model.configuration.color.isGradient) {
                    Text("Satu warna").tag(false)
                    Text("Gradasi").tag(true)
                }
                ColorPicker(color.isGradient ? "Warna kiri" : "Warna", selection: binding(\.start), supportsOpacity: false)
                if color.isGradient { ColorPicker("Warna kanan", selection: binding(\.end), supportsOpacity: false) }
                Slider(value: $model.configuration.color.opacity, in: 0.1...1) { Text("Kepekatan") }
            } footer: {
                Text("macOS memilih warna teks menu bar dari wallpaper. Kalau teksnya sulit dibaca, kurangi kepekatannya.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .disabled(!color.isOn)
        }
        .formStyle(.grouped)
    }

    private func binding(_ key: WritableKeyPath<BarColor, BarColor.RGB>) -> Binding<Color> {
        Binding(get: { Color(nsColor: color[keyPath: key].nsColor) },
                set: { model.configuration.color[keyPath: key] = BarColor.RGB(NSColor($0)) })
    }
}

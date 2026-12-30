import SwiftUI

/// The version and its updates.
struct AboutPage: View {
    @ObservedObject var updates: Updates

    var body: some View {
        Form {
            Section {
                LabeledContent("Versi", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Pengembangan")
            } header: {
                VStack(spacing: 4) {
                    Image(nsImage: Mascot.full.image).accessibilityHidden(true)
                    Text("Gembil").font(.title2.bold())
                }
                .frame(maxWidth: .infinity)
            }
            Section {
                if updates.isAvailable {
                    Toggle("Cari pembaruan otomatis", isOn: Binding(get: { updates.isAutomatic }, set: { updates.setAutomatic($0) }))
                    LabeledContent {
                        switch updates.phase {
                        case .ready: Button("Pasang dan buka ulang", action: updates.install).buttonStyle(.borderedProminent)
                        case .idle, .upToDate, .failed: Button("Periksa sekarang", action: updates.check)
                        case .checking, .downloading, .installing: ProgressView().controlSize(.small)
                        }
                    } label: {
                        Text(updates.phase.label)
                    }
                } else {
                    Text("Versi ini tidak mencari pembaruan.").foregroundStyle(.secondary)
                }
            } header: {
                Text("Pembaruan")
            } footer: {
                if updates.isAvailable {
                    Text("Gembil hanya terhubung ke GitHub untuk mencari dan mengunduh versi baru. Pemasangan selalu menunggu klik Anda.")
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
        case .idle: "Cari versi baru"
        case .checking: "Mencari versi baru…"
        case .upToDate: "Gembil sudah versi terbaru."
        case .downloading(let part): "Mengunduh, \(Int(part * 100))%"
        case .ready(let version): "Gembil \(version) siap dipasang."
        case .installing: "Memasang…"
        case .failed(whileInstalling: true): "Pemasangan gagal. Coba lagi, atau unduh versi baru dari GitHub."
        case .failed: "Tidak bisa memeriksa pembaruan. Cek internet Anda, lalu coba lagi."
        }
    }
}

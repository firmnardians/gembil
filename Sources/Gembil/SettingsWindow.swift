import AppKit
import SwiftUI

/// The settings window, with one page per toolbar tab.
@MainActor
final class SettingsWindow {
    static let size = NSSize(width: 580, height: 460)
    private let model: AppModel
    private(set) var window: NSWindow?

    init(model: AppModel) { self.model = model }

    static func pages(_ model: AppModel) -> [(title: String, symbol: String, view: AnyView)] {
        [("Ringkas", "menubar.rectangle", AnyView(CompactPage(model: model, hider: model.hider, loginItem: model.loginItem))),
         ("Mode", "square.stack", AnyView(ModesPage(model: model))),
         ("Pemisah", "distribute.horizontal.center", AnyView(SeparatorsPage(model: model))),
         ("Warna", "paintpalette", AnyView(ColorPage(model: model))),
         ("Tentang", "info.circle", AnyView(AboutPage(updates: model.updates)))]
    }

    func show(page title: String? = nil) {
        if window == nil {
            let tabs = NSTabViewController()
            tabs.tabStyle = .toolbar
            for page in Self.pages(model) {
                let host = NSHostingController(rootView: page.view.frame(width: Self.size.width, height: Self.size.height))
                host.title = page.title
                host.preferredContentSize = Self.size
                let item = NSTabViewItem(viewController: host)
                item.label = page.title
                item.image = NSImage(systemSymbolName: page.symbol, accessibilityDescription: nil)
                tabs.addTabViewItem(item)
            }
            let new = NSWindow(contentViewController: tabs)
            new.styleMask = [.titled, .closable, .miniaturizable]
            new.toolbarStyle = .preference
            new.isReleasedWhenClosed = false
            // The tab controller would otherwise open at its own default size.
            new.setContentSize(Self.size)
            new.center()
            window = new
        }
        if let title, let tabs = window?.contentViewController as? NSTabViewController,
           let index = tabs.tabViewItems.firstIndex(where: { $0.label == title }) {
            tabs.selectedTabViewItemIndex = index
        }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }
}

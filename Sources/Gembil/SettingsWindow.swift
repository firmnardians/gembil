import AppKit
import SwiftUI

/// The settings window, with one page per toolbar tab.
@MainActor
final class SettingsWindow {
    static let size = NSSize(width: 580, height: 524)
    private let model: AppModel
    private(set) var window: NSWindow?

    init(model: AppModel) { self.model = model }

    static func pages(_ model: AppModel) -> [(title: String, symbol: String, view: AnyView)] {
        [("Compact", "menubar.rectangle", AnyView(CompactPage(model: model, hider: model.hider, loginItem: model.loginItem))),
         ("Modes", "square.stack", AnyView(ModesPage(model: model))),
         ("Separators", "distribute.horizontal.center", AnyView(SeparatorsPage(model: model))),
         ("Background", "paintpalette", AnyView(BackgroundPage(model: model))),
         ("About", "info.circle", AnyView(AboutPage(updates: model.updates, showWelcome: { model.showWelcome() })))]
    }

    static func tabs(_ model: AppModel) -> NSTabViewController {
        let tabs = NSTabViewController()
        tabs.tabStyle = .toolbar
        for page in pages(model) {
            let host = NSHostingController(rootView: page.view.frame(width: size.width, height: size.height))
            host.title = page.title
            host.preferredContentSize = size
            let item = NSTabViewItem(viewController: host)
            item.label = page.title
            item.image = NSImage(systemSymbolName: page.symbol, accessibilityDescription: nil)
            tabs.addTabViewItem(item)
        }
        return tabs
    }

    func show(page title: String? = nil) {
        if window == nil {
            let new = NSWindow(contentViewController: Self.tabs(model))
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

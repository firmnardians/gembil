// swift render.swift <in.html> <out.png> <width> <height>
import AppKit
import WebKit
let a = CommandLine.arguments
let size = NSSize(width: Double(a[3])!, height: Double(a[4])!)
final class D: NSObject, WKNavigationDelegate {
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let c = WKSnapshotConfiguration(); c.rect = NSRect(origin: .zero, size: size)
            w.takeSnapshot(with: c) { img, err in
                guard let img, let t = img.tiffRepresentation, let r = NSBitmapImageRep(data: t) else { print(err as Any); exit(1) }
                try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2])); exit(0)
            }
        }
    }
}
NSApplication.shared.setActivationPolicy(.prohibited)
let w = WKWebView(frame: NSRect(origin: .zero, size: size)); let d = D(); w.navigationDelegate = d
w.setValue(false, forKey: "drawsBackground")
let win = NSWindow(contentRect: w.frame, styleMask: .borderless, backing: .buffered, defer: false); win.contentView = w
w.loadHTMLString(try! String(contentsOfFile: a[1], encoding: .utf8), baseURL: nil)
DispatchQueue.main.asyncAfter(deadline: .now() + 30) { print("timeout"); exit(2) }
NSApplication.shared.run()

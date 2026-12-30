import SwiftUI

/// In newer SDKs `@State` is a macro whose plug-in ships only with Xcode.
/// This alias uses the property wrapper directly, so the Command Line Tools are enough.
typealias ViewState<Value> = SwiftUI.State<Value>

import SwiftUI

final class AppState: ObservableObject {
    static let shared = AppState()
    @Published var privateMode = false
    private init() {}
}

@main
struct QuietScreenApp: App {
    @StateObject private var appState = AppState.shared
    @StateObject private var store = StoreManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(store)
                .onAppear {
                    let defaults = UserDefaults.standard
                    if defaults.bool(forKey: "qs_quick_launch") {
                        defaults.set(false, forKey: "qs_quick_launch")
                        appState.privateMode = true
                    }
                }
                .fullScreenCover(isPresented: $appState.privateMode) {
                    PrivateScreenView()
                        .environmentObject(appState)
                }
        }
    }
}

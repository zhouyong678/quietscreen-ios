import AppIntents

struct OpenPrivateScreenIntent: AppIntent {
    static var title: LocalizedStringResource = "Open QuietScreen Private Screen"
    static var openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(true, forKey: "qs_quick_launch")
        return .result()
    }
}

struct QuietScreenShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenPrivateScreenIntent(),
            phrases: ["Open \(.applicationName) private screen"],
            shortTitle: "Private Screen",
            systemImageName: "lock.shield"
        )
    }
}

import Foundation

struct ChecklistItem: Identifiable {
    let id: String
    let title: String
    let detail: String

    static let all: [ChecklistItem] = [
        ChecklistItem(
            id: "hide_lock_apps",
            title: "Hide and Lock Apps",
            detail: "Settings > Privacy & Security > Hide & Lock Apps. Select sensitive apps and require Face ID to reveal them."
        ),
        ChecklistItem(
            id: "notification_previews",
            title: "Turn Off Lock Screen Previews",
            detail: "Settings > Notifications > Show Previews > Never."
        ),
        ChecklistItem(
            id: "screen_time",
            title: "Add a Screen Time Passcode",
            detail: "Settings > Screen Time > Use Screen Time Passcode, then set App Limits for sensitive apps."
        ),
        ChecklistItem(
            id: "siri_suggestions",
            title: "Hide Siri & Search Suggestions",
            detail: "Settings > Siri & Search > Show Suggestions in Search / Look Up: off."
        ),
        ChecklistItem(
            id: "home_widgets",
            title: "Clean Up Home Screen Widgets",
            detail: "Remove message, mail, and calendar widgets that preview private content on the Home Screen."
        ),
        ChecklistItem(
            id: "guided_access",
            title: "Set Up Guided Access",
            detail: "Settings > Accessibility > Guided Access. Triple-click the side button to lock your phone to one app when handing it over."
        ),
        ChecklistItem(
            id: "family_sharing",
            title: "Review Family Sharing",
            detail: "Settings > [Your Name] > Family Sharing. Check purchase sharing and location sharing."
        ),
        ChecklistItem(
            id: "icloud_backup",
            title: "Review iCloud Backup & Find My",
            detail: "Settings > [Your Name] > iCloud and Find My. Confirm who can see your device location."
        )
    ]
}

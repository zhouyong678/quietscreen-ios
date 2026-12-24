import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var store: StoreManager

    var body: some View {
        TabView {
            PrivateIntroView()
                .tabItem { Label("Private", systemImage: "lock.shield") }
            ChecklistView()
                .tabItem { Label("Checklist", systemImage: "list.bullet.clipboard") }
            ProView()
                .tabItem { Label("Pro", systemImage: "star.fill") }
        }
    }
}

struct PrivateIntroView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.blue)
                Text("QuietScreen")
                    .font(.largeTitle.bold())
                Text("One tap to a clean, neutral screen when you hand over your phone or use it in public.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Button {
                    appState.privateMode = true
                } label: {
                    Text("Enter Private Screen")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                Text("Add the \"Private Screen\" action to Shortcuts or set Back Tap to Double Tap to open it instantly.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Spacer()
            }
            .navigationTitle("Private Mode")
        }
    }
}

struct PrivateScreenView: View {
    @EnvironmentObject var appState: AppState
    @State private var headerTaps = 0
    @State private var lastTap = Date.distantPast
    @State private var needsReauth = false
    @State private var captureAlert = false
    @State private var showError = false

    private let tools = ["Calculator", "Calendar", "Clock", "Notes"]

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(alignment: .leading) {
                Text("Quick Tools")
                    .font(.largeTitle.bold())
                    .padding(.top, 60)
                    .padding(.horizontal)
                    .onTapGesture { handleHeaderTap() }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(tools, id: \.self) { name in
                        Button {} label: {
                            Text(name)
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 90)
                                .background(Color(.secondarySystemGroupedBackground))
                                .foregroundColor(.primary)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding()

                Spacer()
                Text("Version 1.0")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 20)
                    .onLongPressGesture { requestUnlock() }
            }

            if needsReauth || captureAlert {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                    .overlay(
                        VStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .font(.title)
                            Text(captureAlert ? "Screen capture detected" : "Welcome back")
                                .font(.headline)
                            Button("Verify to continue") { requestUnlock() }
                                .buttonStyle(.borderedProminent)
                        }
                    )
            }
        }
        .alert("Unlock failed", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Face ID, Touch ID, or your passcode is required to exit the private screen.")
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            needsReauth = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.userDidTakeScreenshotNotification)) { _ in
            captureAlert = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScreen.capturedDidChangeNotification)) { _ in
            if UIScreen.main.isCaptured { captureAlert = true }
        }
    }

    private func handleHeaderTap() {
        let now = Date()
        headerTaps = now.timeIntervalSince(lastTap) < 0.7 ? headerTaps + 1 : 1
        lastTap = now
        if headerTaps >= 5 {
            headerTaps = 0
            requestUnlock()
        }
    }

    private func requestUnlock() {
        LockManager.shared.unlock { success in
            if success {
                appState.privateMode = false
                needsReauth = false
                captureAlert = false
            } else {
                showError = true
            }
        }
    }
}

struct ChecklistView: View {
    @EnvironmentObject var store: StoreManager
    @AppStorage("qs_checklist_done") private var doneIDs: Data = Data()

    private var doneSet: Set<String> {
        get { (try? JSONDecoder().decode(Set<String>.self, from: doneIDs)) ?? [] }
        set { doneIDs = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(doneSet.count) of \(ChecklistItem.all.count) steps completed")
                            .font(.headline)
                        ProgressView(value: Double(doneSet.count), total: Double(ChecklistItem.all.count))
                    }
                    .padding(.vertical, 4)
                }
                ForEach(Array(ChecklistItem.all.enumerated()), id: \.element.id) { index, item in
                    let locked = !store.isProEffective() && index >= StoreManager.freeChecklistLimit
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: doneSet.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(doneSet.contains(item.id) ? .green : .secondary)
                            Text(item.title).font(.headline)
                            Spacer()
                            if locked {
                                Image(systemName: "lock.fill").foregroundColor(.secondary)
                            }
                        }
                        Text(item.detail)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                        if !locked {
                            Button("Open Settings") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.caption)
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard !locked else { return }
                        var set = (try? JSONDecoder().decode(Set<String>.self, from: doneIDs)) ?? []
                        if set.contains(item.id) { set.remove(item.id) } else { set.insert(item.id) }
                        doneIDs = (try? JSONEncoder().encode(set)) ?? Data()
                    }
                }
            }
            .navigationTitle("Privacy Checklist")
        }
    }
}

struct ProView: View {
    @EnvironmentObject var store: StoreManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "star.fill").font(.system(size: 48)).foregroundColor(.blue)
                Text(store.isProEffective() ? "QuietScreen Pro Active" : "Upgrade to Pro")
                    .font(.title2.bold())
                Text("Unlock all 8 privacy checklist steps, including Guided Access, Family Sharing, and iCloud review.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                if !store.isProEffective() {
                    Button("Buy Pro - \(store.displayPrice)") {
                        Task { await store.purchase() }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal)
                    Button("Restore Purchases") {
                        Task { await store.restore() }
                    }
                    .font(.footnote)
                }
                if !store.statusMessage.isEmpty {
                    Text(store.statusMessage).font(.footnote).foregroundColor(.secondary)
                }
                Spacer()
                Text("All private screen features run on-device. No account, no tracking, no data collection.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .navigationTitle("Pro")
        }
    }
}

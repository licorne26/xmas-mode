import SwiftUI

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .xmasMode()   // snow + lights; shows Dec 1 – Jan 6, or with -xmasMode on
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house") }
            SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

struct HomeView: View {
    @State private var taps = 0
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(LinearGradient(colors: [.indigo, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 56, height: 56)
                            .overlay(Text("A").font(.title.bold()).foregroundStyle(.white))
                            .xmasHat()
                        VStack(alignment: .leading) {
                            Text("Acme").font(.title2.bold())
                            Text("Good evening, Sam").foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 18)

                    card("Revenue", "$12,480", "this week")
                    card("Active users", "3,912", "+8% vs last week")

                    Button { taps += 1 } label: {
                        Text(taps == 0 ? "Tap me (snow never blocks taps)" : "Tapped \(taps)×")
                            .frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent).tint(.green)
                    .xmasSnowCap(cornerRadius: 10)
                }
                .padding(20)
            }
            .navigationTitle("Dashboard")
        }
    }

    func card(_ title: String, _ value: String, _ note: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Text(value).font(.system(size: 32, weight: .bold, design: .rounded))
            Text(note).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
        .xmasSnowCap(cornerRadius: 16)
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") { XmasModeToggle() }
                Section { Text("Turn the switch off and the snow fades out. The choice is saved.").foregroundStyle(.secondary) }
            }
            .navigationTitle("Settings")
        }
    }
}

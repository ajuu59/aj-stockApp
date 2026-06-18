import SwiftData
import SwiftUI

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Broker.createdAt) private var brokers: [Broker]
    @State private var settingsViewModel = SettingsViewModel()

    var body: some View {
        TabView {
            DashboardView(settingsViewModel: settingsViewModel)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.line.uptrend.xyaxis")
                }

            AddEntryView()
                .tabItem {
                    Label("Add Entry", systemImage: "plus.circle")
                }

            HistoryView(settingsViewModel: settingsViewModel)
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }

            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .preferredColorScheme(settingsViewModel.appearanceMode.colorScheme)
        .task {
            SampleData.ensureDefaultBrokers(in: modelContext, existingBrokers: brokers)
        }
    }
}

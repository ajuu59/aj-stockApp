import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Broker.name) private var brokers: [Broker]
    @Query private var entries: [PortfolioEntry]
    @Bindable var viewModel: SettingsViewModel
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Broker Management") {
                    NavigationLink("View Brokers") {
                        BrokerManagementView(viewModel: viewModel)
                    }
                }

                Section("Currency") {
                    Picker("Currency", selection: $viewModel.selectedCurrency) {
                        ForEach(CurrencyCode.allCases) { currency in
                            Text(currency.rawValue).tag(currency)
                        }
                    }
                }

                Section("Data") {
                    Button {
                        viewModel.export(entries: entries)
                    } label: {
                        Label("Export CSV", systemImage: "square.and.arrow.up")
                    }

                    if let exportURL = viewModel.exportURL {
                        ShareLink(item: exportURL) {
                            Label("Share Export", systemImage: "paperplane")
                        }
                    }

                    Label("Import CSV Coming Later", systemImage: "tray.and.arrow.down")
                        .foregroundStyle(.secondary)

                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                }

                Section("Appearance") {
                    Picker("Mode", selection: $viewModel.appearanceMode) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Build", value: "1")
                    Text("Your portfolio data stays on this device. No login, backend, or third-party market API is used.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .alert("Reset All Data?", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    viewModel.resetAllData(brokers: brokers, entries: entries, in: modelContext)
                }
            } message: {
                Text("All entries and custom brokers will be deleted. Default brokers will be recreated.")
            }
            .alert("Settings Error", isPresented: errorBinding) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Unexpected storage error.")
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.errorMessage = nil
                }
            }
        )
    }
}

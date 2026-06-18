import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var entries: [PortfolioEntry]
    @Query(sort: \Broker.name) private var brokers: [Broker]
    @State private var viewModel = HistoryViewModel()
    @State private var editingEntry: PortfolioEntry?
    @State private var entryPendingDeletion: PortfolioEntry?
    let settingsViewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            List {
                filterSection

                ForEach(viewModel.filteredEntries(from: entries)) { entry in
                    EntryRowView(entry: entry, currencyCode: settingsViewModel.selectedCurrency)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingEntry = entry
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                entryPendingDeletion = entry
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                editingEntry = entry
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                }
            }
            .navigationTitle("History")
            .searchable(text: $viewModel.searchText, prompt: "Search broker or notes")
            .toolbar {
                Button("Clear") {
                    viewModel.clearFilters()
                }
            }
            .sheet(item: $editingEntry) { entry in
                AddEntryView(editingEntry: entry)
            }
            .alert("Delete Entry?", isPresented: deleteAlertBinding) {
                Button("Cancel", role: .cancel) {
                    entryPendingDeletion = nil
                }
                Button("Delete", role: .destructive) {
                    if let entryPendingDeletion {
                        viewModel.delete(entryPendingDeletion, in: modelContext)
                    }
                    entryPendingDeletion = nil
                }
            } message: {
                Text("This portfolio entry will be permanently deleted.")
            }
        }
    }

    private var filterSection: some View {
        Section("Filters") {
            Picker("Broker", selection: $viewModel.brokerFilter) {
                Text("All brokers").tag(String?.none)
                ForEach(brokers) { broker in
                    Text(broker.name).tag(String?.some(broker.name))
                }
            }

            Toggle("Date Range", isOn: $viewModel.isDateFilterEnabled)

            if viewModel.isDateFilterEnabled {
                DatePicker(
                    "From",
                    selection: Binding(
                        get: { viewModel.startDate ?? Date() },
                        set: { viewModel.startDate = $0 }
                    ),
                    displayedComponents: .date
                )

                DatePicker(
                    "To",
                    selection: Binding(
                        get: { viewModel.endDate ?? Date() },
                        set: { viewModel.endDate = $0 }
                    ),
                    displayedComponents: .date
                )
            }
        }
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { entryPendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    entryPendingDeletion = nil
                }
            }
        )
    }
}

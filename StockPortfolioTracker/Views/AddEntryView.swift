import SwiftData
import SwiftUI

struct AddEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Broker.name) private var brokers: [Broker]
    @Query private var entries: [PortfolioEntry]
    @State private var viewModel = EntryViewModel()
    @State private var duplicateEntry: PortfolioEntry?
    @State private var showError = false

    let editingEntry: PortfolioEntry?

    init(editingEntry: PortfolioEntry? = nil) {
        self.editingEntry = editingEntry
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry") {
                    Picker("Broker", selection: $viewModel.selectedBrokerName) {
                        ForEach(brokers) { broker in
                            Text(broker.name).tag(broker.name)
                        }
                    }

                    TextField("Portfolio Value", text: $viewModel.portfolioValueText)
                        .keyboardType(.decimalPad)

                    TextField("Daily Gain/Loss", text: $viewModel.dailyGainLossText)
                        .keyboardType(.numbersAndPunctuation)

                    DatePicker("Date", selection: $viewModel.entryDate, displayedComponents: .date)

                    TextField("Notes", text: $viewModel.note, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(editingEntry == nil ? "Add Entry" : "Edit Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if editingEntry == nil {
                            viewModel.clear()
                            viewModel.configureDefaultBroker(from: brokers)
                        } else {
                            dismiss()
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                }
            }
            .onAppear {
                if let editingEntry {
                    viewModel.load(entry: editingEntry)
                } else {
                    viewModel.configureDefaultBroker(from: brokers)
                }
            }
            .alert("Entry already exists. Do you want to update it?", isPresented: duplicateAlertBinding) {
                Button("Cancel", role: .cancel) {
                    duplicateEntry = nil
                }
                Button("Update") {
                    _ = viewModel.save(
                        in: modelContext,
                        entries: entries,
                        editingEntry: editingEntry,
                        shouldUpdateDuplicate: true
                    )
                    duplicateEntry = nil
                    dismiss()
                }
            }
            .alert("Unable to Save", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Unexpected storage error.")
            }
        }
    }

    private var duplicateAlertBinding: Binding<Bool> {
        Binding(
            get: { duplicateEntry != nil },
            set: { isPresented in
                if !isPresented {
                    duplicateEntry = nil
                }
            }
        )
    }

    private func save() {
        guard let result = viewModel.save(in: modelContext, entries: entries, editingEntry: editingEntry) else {
            showError = true
            return
        }

        switch result {
        case .created, .updated:
            dismiss()
        case .duplicate(let entry):
            duplicateEntry = entry
        }
    }
}

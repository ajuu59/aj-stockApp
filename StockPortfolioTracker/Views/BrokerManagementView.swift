import SwiftData
import SwiftUI

struct BrokerManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Broker.name) private var brokers: [Broker]
    @Query private var entries: [PortfolioEntry]
    @Bindable var viewModel: SettingsViewModel
    @State private var brokerPendingDeletion: Broker?

    var body: some View {
        Form {
            Section("Add Broker") {
                TextField("Broker name", text: $viewModel.newBrokerName)
                Button("Add Broker") {
                    viewModel.addBroker(in: modelContext, existingBrokers: brokers)
                }
            }

            Section("Brokers") {
                ForEach(brokers) { broker in
                    BrokerManagementRow(
                        broker: broker,
                        onRename: { newName in
                            viewModel.rename(broker, to: newName, entries: entries, in: modelContext)
                        },
                        onDelete: {
                            brokerPendingDeletion = broker
                        }
                    )
                }
            }
        }
        .navigationTitle("Brokers")
        .alert("Delete Broker?", isPresented: deleteAlertBinding) {
            Button("Cancel", role: .cancel) {
                brokerPendingDeletion = nil
            }
            Button("Delete", role: .destructive) {
                if let brokerPendingDeletion {
                    viewModel.delete(brokerPendingDeletion, entries: entries, in: modelContext)
                }
                brokerPendingDeletion = nil
            }
        } message: {
            Text("Deleting a broker also deletes its portfolio entries.")
        }
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { brokerPendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    brokerPendingDeletion = nil
                }
            }
        )
    }
}

private struct BrokerManagementRow: View {
    let broker: Broker
    let onRename: (String) -> Void
    let onDelete: () -> Void

    @State private var editedName: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TextField("Broker name", text: $editedName)

                if broker.isDefault {
                    Text("Default")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Button("Rename") {
                    onRename(editedName)
                }

                Spacer()

                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            }
            .font(.subheadline)
        }
        .onAppear {
            editedName = broker.name
        }
    }
}

import Foundation
import Observation
import SwiftData

enum EntrySaveResult {
    case created
    case updated
    case duplicate(PortfolioEntry)
}

@Observable
final class EntryViewModel {
    var selectedBrokerName = ""
    var portfolioValueText = ""
    var dailyGainLossText = ""
    var entryDate = Date()
    var note = ""
    var errorMessage: String?

    var portfolioValue: Double? {
        Double(portfolioValueText.replacingOccurrences(of: ",", with: "."))
    }

    var dailyGainLoss: Double? {
        Double(dailyGainLossText.replacingOccurrences(of: ",", with: "."))
    }

    func configureDefaultBroker(from brokers: [Broker]) {
        guard selectedBrokerName.isEmpty else { return }
        selectedBrokerName = brokers.first(where: \.isDefault)?.name ?? brokers.first?.name ?? ""
    }

    func load(entry: PortfolioEntry) {
        selectedBrokerName = entry.brokerName
        portfolioValueText = String(format: "%.2f", entry.portfolioValue)
        dailyGainLossText = String(format: "%.2f", entry.dailyGainLoss)
        entryDate = entry.entryDate
        note = entry.note ?? ""
    }

    func validate() -> Bool {
        guard !selectedBrokerName.isEmpty else {
            errorMessage = "Choose a broker."
            return false
        }

        guard let portfolioValue, portfolioValue > 0 else {
            errorMessage = "Portfolio value must be greater than zero."
            return false
        }

        guard dailyGainLoss != nil else {
            errorMessage = "Enter a valid daily gain/loss amount."
            return false
        }

        errorMessage = nil
        return true
    }

    func save(
        in context: ModelContext,
        entries: [PortfolioEntry],
        editingEntry: PortfolioEntry? = nil,
        shouldUpdateDuplicate: Bool = false
    ) -> EntrySaveResult? {
        guard validate(), let portfolioValue, let dailyGainLoss else { return nil }

        if let duplicate = duplicateEntry(in: entries, editingEntry: editingEntry) {
            guard shouldUpdateDuplicate else {
                return .duplicate(duplicate)
            }

            duplicate.portfolioValue = portfolioValue
            duplicate.dailyGainLoss = dailyGainLoss
            duplicate.note = normalizedNote
            duplicate.updatedAt = Date()
            try? context.save()
            return .updated
        }

        if let editingEntry {
            editingEntry.brokerName = selectedBrokerName
            editingEntry.portfolioValue = portfolioValue
            editingEntry.dailyGainLoss = dailyGainLoss
            editingEntry.entryDate = entryDate
            editingEntry.note = normalizedNote
            editingEntry.updatedAt = Date()
            try? context.save()
            return .updated
        }

        let entry = PortfolioEntry(
            brokerName: selectedBrokerName,
            portfolioValue: portfolioValue,
            dailyGainLoss: dailyGainLoss,
            entryDate: entryDate,
            note: normalizedNote
        )
        context.insert(entry)
        try? context.save()
        clear()
        return .created
    }

    func delete(_ entry: PortfolioEntry, in context: ModelContext) {
        context.delete(entry)
        try? context.save()
    }

    func clear() {
        portfolioValueText = ""
        dailyGainLossText = ""
        entryDate = Date()
        note = ""
        errorMessage = nil
    }

    private var normalizedNote: String? {
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedNote.isEmpty ? nil : trimmedNote
    }

    private func duplicateEntry(in entries: [PortfolioEntry], editingEntry: PortfolioEntry?) -> PortfolioEntry? {
        entries.first { entry in
            entry.id != editingEntry?.id &&
            entry.brokerName == selectedBrokerName &&
            DateHelper.isSameDay(entry.entryDate, entryDate)
        }
    }
}

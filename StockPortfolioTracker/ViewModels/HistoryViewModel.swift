import Foundation
import Observation
import SwiftData

@Observable
final class HistoryViewModel {
    var searchText = ""
    var brokerFilter: String?
    var startDate: Date?
    var endDate: Date?
    var isDateFilterEnabled = false

    func filteredEntries(from entries: [PortfolioEntry]) -> [PortfolioEntry] {
        entries
            .filter(matchesSearch)
            .filter(matchesBroker)
            .filter(matchesDateRange)
            .sorted {
                if $0.entryDate == $1.entryDate {
                    return $0.updatedAt > $1.updatedAt
                }
                return $0.entryDate > $1.entryDate
            }
    }

    func delete(_ entry: PortfolioEntry, in context: ModelContext) {
        context.delete(entry)
        try? context.save()
    }

    func clearFilters() {
        searchText = ""
        brokerFilter = nil
        startDate = nil
        endDate = nil
        isDateFilterEnabled = false
    }

    private func matchesSearch(_ entry: PortfolioEntry) -> Bool {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return true }

        return entry.brokerName.localizedCaseInsensitiveContains(trimmedSearch) ||
            (entry.note?.localizedCaseInsensitiveContains(trimmedSearch) ?? false)
    }

    private func matchesBroker(_ entry: PortfolioEntry) -> Bool {
        guard let brokerFilter, !brokerFilter.isEmpty else { return true }
        return entry.brokerName == brokerFilter
    }

    private func matchesDateRange(_ entry: PortfolioEntry) -> Bool {
        guard isDateFilterEnabled else { return true }

        if let startDate, entry.entryDate < DateHelper.startOfDay(for: startDate) {
            return false
        }

        if let endDate {
            let endOfDay = Calendar.current.date(byAdding: DateComponents(day: 1, second: -1), to: DateHelper.startOfDay(for: endDate)) ?? endDate
            if entry.entryDate > endOfDay {
                return false
            }
        }

        return true
    }
}

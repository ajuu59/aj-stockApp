import Foundation

struct BrokerSummary: Identifiable {
    var id: String { brokerName }
    let brokerName: String
    let currentPortfolioValue: Double
    let dailyGainLoss: Double
    let lastUpdateDate: Date
    let minimumValue: Double
    let maximumValue: Double
}

struct ChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    let brokerName: String?
}

struct PortfolioCalculationService {
    func latestEntriesByBroker(from entries: [PortfolioEntry]) -> [String: PortfolioEntry] {
        Dictionary(grouping: entries, by: \.brokerName).compactMapValues { brokerEntries in
            brokerEntries.max { lhs, rhs in
                if lhs.entryDate == rhs.entryDate {
                    return lhs.updatedAt < rhs.updatedAt
                }
                return lhs.entryDate < rhs.entryDate
            }
        }
    }

    func totalPortfolioValue(from entries: [PortfolioEntry]) -> Double {
        latestEntriesByBroker(from: entries).values.reduce(0) { $0 + $1.portfolioValue }
    }

    func totalDailyGainLoss(from entries: [PortfolioEntry]) -> Double {
        latestEntriesByBroker(from: entries).values.reduce(0) { $0 + $1.dailyGainLoss }
    }

    func brokerSummaries(from entries: [PortfolioEntry]) -> [BrokerSummary] {
        let groupedEntries = Dictionary(grouping: entries, by: \.brokerName)
        let latestEntries = latestEntriesByBroker(from: entries)

        return groupedEntries.compactMap { brokerName, brokerEntries in
            guard let latestEntry = latestEntries[brokerName] else { return nil }
            let values = brokerEntries.map(\.portfolioValue)

            return BrokerSummary(
                brokerName: brokerName,
                currentPortfolioValue: latestEntry.portfolioValue,
                dailyGainLoss: latestEntry.dailyGainLoss,
                lastUpdateDate: latestEntry.entryDate,
                minimumValue: values.min() ?? latestEntry.portfolioValue,
                maximumValue: values.max() ?? latestEntry.portfolioValue
            )
        }
        .sorted { $0.brokerName.localizedCaseInsensitiveCompare($1.brokerName) == .orderedAscending }
    }

    func portfolioTrendPoints(from entries: [PortfolioEntry], brokerFilter: String? = nil) -> [ChartPoint] {
        let filteredEntries = filtered(entries, brokerFilter: brokerFilter)

        if let brokerFilter {
            return filteredEntries
                .sorted { $0.entryDate < $1.entryDate }
                .map { ChartPoint(date: $0.entryDate, value: $0.portfolioValue, brokerName: brokerFilter) }
        }

        return Dictionary(grouping: filteredEntries) { DateHelper.startOfDay(for: $0.entryDate) }
            .map { date, dayEntries in
                ChartPoint(date: date, value: totalPortfolioValue(from: dayEntries), brokerName: nil)
            }
            .sorted { $0.date < $1.date }
    }

    func gainLossPoints(from entries: [PortfolioEntry], brokerFilter: String? = nil) -> [ChartPoint] {
        let filteredEntries = filtered(entries, brokerFilter: brokerFilter)

        if let brokerFilter {
            return filteredEntries
                .sorted { $0.entryDate < $1.entryDate }
                .map { ChartPoint(date: $0.entryDate, value: $0.dailyGainLoss, brokerName: brokerFilter) }
        }

        return Dictionary(grouping: filteredEntries) { DateHelper.startOfDay(for: $0.entryDate) }
            .map { date, dayEntries in
                ChartPoint(date: date, value: dayEntries.reduce(0) { $0 + $1.dailyGainLoss }, brokerName: nil)
            }
            .sorted { $0.date < $1.date }
    }

    private func filtered(_ entries: [PortfolioEntry], brokerFilter: String?) -> [PortfolioEntry] {
        guard let brokerFilter, !brokerFilter.isEmpty else { return entries }
        return entries.filter { $0.brokerName == brokerFilter }
    }
}

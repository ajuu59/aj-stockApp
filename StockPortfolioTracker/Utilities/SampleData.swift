import Foundation
import SwiftData

enum SampleData {
    static let defaultBrokerNames = ["Trade Republic", "N26", "Scalable Capital"]

    static var brokers: [Broker] {
        defaultBrokerNames.map { Broker(name: $0, isDefault: true) }
    }

    static var entries: [PortfolioEntry] {
        let calendar = Calendar.current

        return defaultBrokerNames.flatMap { brokerName in
            (0..<30).compactMap { offset in
                guard let date = calendar.date(byAdding: .day, value: -offset, to: Date()) else { return nil }
                let baseValue = Double.random(in: 5_000...35_000)
                let dailyGainLoss = Double.random(in: -450...700)

                return PortfolioEntry(
                    brokerName: brokerName,
                    portfolioValue: baseValue,
                    dailyGainLoss: dailyGainLoss,
                    entryDate: date,
                    note: offset.isMultiple(of: 7) ? "Weekly review" : nil
                )
            }
        }
    }

    static func ensureDefaultBrokers(in context: ModelContext, existingBrokers: [Broker]) {
        let existingNames = Set(existingBrokers.map(\.name))

        for brokerName in defaultBrokerNames where !existingNames.contains(brokerName) {
            context.insert(Broker(name: brokerName, isDefault: true))
        }

        try? context.save()
    }
}

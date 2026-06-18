import Foundation
import Observation
import SwiftData
import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            nil
        case .light:
            .light
        case .dark:
            .dark
        }
    }
}

@Observable
final class SettingsViewModel {
    var selectedCurrency: CurrencyCode {
        didSet { UserDefaults.standard.set(selectedCurrency.rawValue, forKey: Self.currencyKey) }
    }

    var appearanceMode: AppearanceMode {
        didSet { UserDefaults.standard.set(appearanceMode.rawValue, forKey: Self.appearanceKey) }
    }

    var exportURL: URL?
    var errorMessage: String?
    var newBrokerName = ""

    private let csvExportService: CSVExportService
    private static let currencyKey = "selectedCurrency"
    private static let appearanceKey = "appearanceMode"

    init(csvExportService: CSVExportService = CSVExportService()) {
        self.csvExportService = csvExportService

        let savedCurrency = UserDefaults.standard.string(forKey: Self.currencyKey)
        self.selectedCurrency = CurrencyCode(rawValue: savedCurrency ?? "") ?? .eur

        let savedAppearance = UserDefaults.standard.string(forKey: Self.appearanceKey)
        self.appearanceMode = AppearanceMode(rawValue: savedAppearance ?? "") ?? .system
    }

    func addBroker(in context: ModelContext, existingBrokers: [Broker]) {
        let trimmedName = newBrokerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Broker name cannot be empty."
            return
        }

        guard !existingBrokers.contains(where: { $0.name.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame }) else {
            errorMessage = "Broker already exists."
            return
        }

        context.insert(Broker(name: trimmedName))
        try? context.save()
        newBrokerName = ""
        errorMessage = nil
    }

    func rename(_ broker: Broker, to newName: String, entries: [PortfolioEntry], in context: ModelContext) {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Broker name cannot be empty."
            return
        }

        let oldName = broker.name
        broker.name = trimmedName
        for entry in entries where entry.brokerName == oldName {
            entry.brokerName = trimmedName
            entry.updatedAt = Date()
        }

        try? context.save()
    }

    func delete(_ broker: Broker, entries: [PortfolioEntry], in context: ModelContext) {
        for entry in entries where entry.brokerName == broker.name {
            context.delete(entry)
        }
        context.delete(broker)
        try? context.save()
    }

    func resetAllData(brokers: [Broker], entries: [PortfolioEntry], in context: ModelContext) {
        entries.forEach(context.delete)
        brokers.forEach(context.delete)
        try? context.save()
        SampleData.ensureDefaultBrokers(in: context, existingBrokers: [])
    }

    func export(entries: [PortfolioEntry]) {
        do {
            exportURL = try csvExportService.export(entries: entries)
            errorMessage = nil
        } catch {
            errorMessage = "CSV export failed. Please try again."
        }
    }
}

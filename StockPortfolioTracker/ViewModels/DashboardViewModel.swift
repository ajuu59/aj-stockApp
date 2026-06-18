import Foundation
import Observation

@Observable
final class DashboardViewModel {
    var selectedBroker: String?

    private let calculationService: PortfolioCalculationService

    init(calculationService: PortfolioCalculationService = PortfolioCalculationService()) {
        self.calculationService = calculationService
    }

    func totalPortfolioValue(from entries: [PortfolioEntry]) -> Double {
        calculationService.totalPortfolioValue(from: entries)
    }

    func totalDailyGainLoss(from entries: [PortfolioEntry]) -> Double {
        calculationService.totalDailyGainLoss(from: entries)
    }

    func brokerSummaries(from entries: [PortfolioEntry]) -> [BrokerSummary] {
        calculationService.brokerSummaries(from: entries)
    }

    func portfolioTrendPoints(from entries: [PortfolioEntry]) -> [ChartPoint] {
        calculationService.portfolioTrendPoints(from: entries, brokerFilter: selectedBroker)
    }

    func gainLossPoints(from entries: [PortfolioEntry]) -> [ChartPoint] {
        calculationService.gainLossPoints(from: entries, brokerFilter: selectedBroker)
    }

    func latestUpdate(from entries: [PortfolioEntry]) -> Date? {
        entries.map(\.updatedAt).max()
    }
}

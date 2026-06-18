import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \PortfolioEntry.entryDate, order: .reverse) private var entries: [PortfolioEntry]
    @Query(sort: \Broker.name) private var brokers: [Broker]
    @State private var viewModel = DashboardViewModel()
    let settingsViewModel: SettingsViewModel

    private let formatter = CurrencyFormatterService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    summarySection
                    brokerFilter
                    brokerSection
                    chartsSection
                }
                .padding()
            }
            .navigationTitle("Dashboard")
        }
    }

    private var summarySection: some View {
        let totalValue = viewModel.totalPortfolioValue(from: entries)
        let totalGainLoss = viewModel.totalDailyGainLoss(from: entries)

        return VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                SummaryCardView(
                    title: "Total Portfolio",
                    value: formatter.format(totalValue, currencyCode: settingsViewModel.selectedCurrency),
                    systemImage: "banknote",
                    tint: .blue
                )

                SummaryCardView(
                    title: "Daily Gain/Loss",
                    value: formatter.format(totalGainLoss, currencyCode: settingsViewModel.selectedCurrency),
                    systemImage: totalGainLoss >= 0 ? "arrow.up.right" : "arrow.down.right",
                    tint: totalGainLoss >= 0 ? .green : .red
                )
            }

            if let latestUpdate = viewModel.latestUpdate(from: entries) {
                Label("Latest update \(DateHelper.timestampFormatter.string(from: latestUpdate))", systemImage: "calendar.badge.clock")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var brokerFilter: some View {
        Picker("Chart Broker", selection: $viewModel.selectedBroker) {
            Text("All brokers").tag(String?.none)
            ForEach(brokers) { broker in
                Text(broker.name).tag(String?.some(broker.name))
            }
        }
        .pickerStyle(.segmented)
    }

    private var brokerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Brokers")
                .font(.title3.weight(.semibold))

            let summaries = viewModel.brokerSummaries(from: entries)
            if summaries.isEmpty {
                ContentUnavailableView("No entries yet", systemImage: "tray", description: Text("Add your first portfolio entry to see broker summaries."))
            } else {
                ForEach(summaries) { summary in
                    BrokerCardView(summary: summary, currencyCode: settingsViewModel.selectedCurrency)
                }
            }
        }
    }

    private var chartsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            GroupBox("Portfolio Trend") {
                if viewModel.portfolioTrendPoints(from: entries).isEmpty {
                    ContentUnavailableView("No chart data", systemImage: "chart.line.uptrend.xyaxis")
                } else {
                    PortfolioChartView(
                        points: viewModel.portfolioTrendPoints(from: entries),
                        currencyCode: settingsViewModel.selectedCurrency
                    )
                }
            }

            GroupBox("Daily Gain/Loss") {
                if viewModel.gainLossPoints(from: entries).isEmpty {
                    ContentUnavailableView("No chart data", systemImage: "chart.bar")
                } else {
                    GainLossChartView(
                        points: viewModel.gainLossPoints(from: entries),
                        currencyCode: settingsViewModel.selectedCurrency
                    )
                }
            }
        }
    }
}

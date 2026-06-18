import Charts
import SwiftUI

struct PortfolioChartView: View {
    let points: [ChartPoint]
    let currencyCode: CurrencyCode

    var body: some View {
        Chart(points) { point in
            LineMark(
                x: .value("Date", point.date),
                y: .value("Portfolio Value", point.value)
            )
            .foregroundStyle(.blue)

            AreaMark(
                x: .value("Date", point.date),
                y: .value("Portfolio Value", point.value)
            )
            .foregroundStyle(.blue.opacity(0.12))
        }
        .chartYAxisLabel(currencyCode.rawValue)
        .frame(height: 220)
        .accessibilityLabel("Portfolio trend chart")
    }
}

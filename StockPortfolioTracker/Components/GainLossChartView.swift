import Charts
import SwiftUI

struct GainLossChartView: View {
    let points: [ChartPoint]
    let currencyCode: CurrencyCode

    var body: some View {
        Chart(points) { point in
            BarMark(
                x: .value("Date", point.date),
                y: .value("Daily Gain Loss", point.value)
            )
            .foregroundStyle(point.value >= 0 ? .green : .red)
        }
        .chartYAxisLabel(currencyCode.rawValue)
        .frame(height: 220)
        .accessibilityLabel("Daily gain and loss chart")
    }
}

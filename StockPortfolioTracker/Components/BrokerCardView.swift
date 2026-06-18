import SwiftUI

struct BrokerCardView: View {
    let summary: BrokerSummary
    let currencyCode: CurrencyCode

    private let formatter = CurrencyFormatterService()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(summary.brokerName)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                Text(DateHelper.displayFormatter.string(from: summary.lastUpdateDate))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(formatter.format(summary.currentPortfolioValue, currencyCode: currencyCode))
                .font(.title3.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            HStack {
                Label(formatter.format(summary.dailyGainLoss, currencyCode: currencyCode), systemImage: summary.dailyGainLoss >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .foregroundStyle(summary.dailyGainLoss >= 0 ? .green : .red)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Min \(formatter.format(summary.minimumValue, currencyCode: currencyCode))")
                    Text("Max \(formatter.format(summary.maximumValue, currencyCode: currencyCode))")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.quaternary)
        )
    }
}

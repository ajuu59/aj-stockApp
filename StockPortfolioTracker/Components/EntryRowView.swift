import SwiftUI

struct EntryRowView: View {
    let entry: PortfolioEntry
    let currencyCode: CurrencyCode

    private let formatter = CurrencyFormatterService()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.brokerName)
                        .font(.headline)
                    Text(DateHelper.displayFormatter.string(from: entry.entryDate))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatter.format(entry.portfolioValue, currencyCode: currencyCode))
                        .font(.subheadline.weight(.semibold))
                    Text(formatter.format(entry.dailyGainLoss, currencyCode: currencyCode))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(entry.dailyGainLoss >= 0 ? .green : .red)
                }
            }

            if let note = entry.note, !note.isEmpty {
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

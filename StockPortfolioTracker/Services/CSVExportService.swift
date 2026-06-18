import Foundation

struct CSVExportService {
    enum ExportError: Error {
        case unableToWriteFile
    }

    func export(entries: [PortfolioEntry]) throws -> URL {
        let sortedEntries = entries.sorted { $0.entryDate > $1.entryDate }
        let rows = sortedEntries.map { entry in
            [
                DateHelper.csvFormatter.string(from: entry.entryDate),
                entry.brokerName,
                String(format: "%.2f", entry.portfolioValue),
                String(format: "%.2f", entry.dailyGainLoss),
                entry.note ?? ""
            ]
            .map(escape)
            .joined(separator: ",")
        }

        let csv = (["Date,Broker,Portfolio Value,Daily Gain/Loss,Notes"] + rows).joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("portfolio-export.csv")

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            throw ExportError.unableToWriteFile
        }
    }

    private func escape(_ value: String) -> String {
        let escapedValue = value.replacingOccurrences(of: "\"", with: "\"\"")
        if escapedValue.contains(",") || escapedValue.contains("\n") || escapedValue.contains("\"") {
            return "\"\(escapedValue)\""
        }
        return escapedValue
    }
}

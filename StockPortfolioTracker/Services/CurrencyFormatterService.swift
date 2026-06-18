import Foundation

enum CurrencyCode: String, CaseIterable, Identifiable {
    case eur = "EUR"
    case usd = "USD"
    case inr = "INR"

    var id: String { rawValue }
}

struct CurrencyFormatterService {
    func format(_ value: Double, currencyCode: CurrencyCode) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode.rawValue
        formatter.maximumFractionDigits = 2
        formatter.locale = locale(for: currencyCode)
        return formatter.string(from: NSNumber(value: value)) ?? "\(currencyCode.rawValue) \(value)"
    }

    private func locale(for currencyCode: CurrencyCode) -> Locale {
        switch currencyCode {
        case .eur:
            Locale(identifier: "de_DE")
        case .usd:
            Locale(identifier: "en_US")
        case .inr:
            Locale(identifier: "en_IN")
        }
    }
}

import Foundation
import SwiftData

@Model
final class PortfolioEntry: Identifiable {
    var id: UUID
    var brokerName: String
    var portfolioValue: Double
    var dailyGainLoss: Double
    var entryDate: Date
    var note: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        brokerName: String,
        portfolioValue: Double,
        dailyGainLoss: Double,
        entryDate: Date,
        note: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.brokerName = brokerName
        self.portfolioValue = portfolioValue
        self.dailyGainLoss = dailyGainLoss
        self.entryDate = entryDate
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

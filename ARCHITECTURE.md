# ARCHITECTURE

## Pattern

The app follows MVVM:

- Views render SwiftUI UI and collect user input
- ViewModels validate input, prepare presentation data, and coordinate actions
- Services contain reusable business logic
- SwiftData persists local brokers and portfolio entries

## Folders

- `StockPortfolioTracker/Models`: SwiftData entities
- `StockPortfolioTracker/ViewModels`: Dashboard, entry, history, and settings state
- `StockPortfolioTracker/Views`: App screens and navigation
- `StockPortfolioTracker/Components`: Reusable cards, charts, and rows
- `StockPortfolioTracker/Services`: Calculation, CSV export, currency formatting, and future backup hook
- `StockPortfolioTracker/Utilities`: Date helpers and sample/default data
- `StockPortfolioTracker/Resources`: Assets and app icons

## Data Flow

Views read SwiftData collections through `@Query`, pass those collections into view models, and call view model actions with the current `ModelContext` when persistence changes are needed.

## Extension Points

- `BackupService` is reserved for future iCloud sync.
- `CurrencyFormatterService` centralizes display formatting for additional currencies.
- `PortfolioCalculationService` is isolated for future analytics, dividends, and AI insights.

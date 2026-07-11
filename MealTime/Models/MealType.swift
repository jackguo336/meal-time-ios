import Foundation

enum MealType: String, Codable, CaseIterable, Identifiable, Hashable {
    case breakfast
    case lunch
    case dinner

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: String(localized: "Breakfast", comment: "Meal type")
        case .lunch: String(localized: "Lunch", comment: "Meal type")
        case .dinner: String(localized: "Dinner", comment: "Meal type")
        }
    }

    var iconName: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        }
    }
}

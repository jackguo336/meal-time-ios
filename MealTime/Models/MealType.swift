import Foundation

enum MealType: String, Codable, CaseIterable, Identifiable, Hashable {
    case breakfast
    case lunch
    case dinner

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: String.appLocalized("Breakfast")
        case .lunch: String.appLocalized("Lunch")
        case .dinner: String.appLocalized("Dinner")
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

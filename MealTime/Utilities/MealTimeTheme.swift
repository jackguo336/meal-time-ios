import SwiftUI
import UIKit

enum MealTimeTheme {
    static let background = Color(red: 0.97, green: 0.94, blue: 0.88)
    static let listRow = Color(red: 0.95, green: 0.92, blue: 0.86)
    static let card = Color(red: 0.99, green: 0.97, blue: 0.94)
    static let headerBackground = Color(red: 0.96, green: 0.95, blue: 0.93)
    static let todayBackground = Color(red: 0.98, green: 0.93, blue: 0.84)
    static let border = Color(red: 0.86, green: 0.80, blue: 0.70).opacity(0.55)
    static let mutedForeground = Color(red: 0.52, green: 0.47, blue: 0.40)
    static let primary = Color(red: 0.92, green: 0.45, blue: 0.17)
    static let overrideText = Color(red: 0.85, green: 0.47, blue: 0.02)

    static func configureAppearance() {
        let uiBackground = UIColor(red: 0.97, green: 0.94, blue: 0.88, alpha: 1)
        let titleColor = UIColor.label

        UIWindow.appearance().backgroundColor = uiBackground
        UIScrollView.appearance().backgroundColor = uiBackground
        UITableView.appearance().backgroundColor = uiBackground
        UITableViewCell.appearance().backgroundColor = uiBackground
        UICollectionView.appearance().backgroundColor = uiBackground

        let standard = UINavigationBarAppearance()
        standard.configureWithOpaqueBackground()
        standard.backgroundColor = uiBackground
        standard.titleTextAttributes = [.foregroundColor: titleColor]
        standard.largeTitleTextAttributes = [.foregroundColor: titleColor]

        let scrollEdge = UINavigationBarAppearance()
        scrollEdge.configureWithTransparentBackground()
        scrollEdge.titleTextAttributes = [.foregroundColor: titleColor]
        scrollEdge.largeTitleTextAttributes = [.foregroundColor: titleColor]

        UINavigationBar.appearance().standardAppearance = standard
        UINavigationBar.appearance().compactAppearance = standard
        UINavigationBar.appearance().scrollEdgeAppearance = scrollEdge

        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = uiBackground
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
    }
}

extension View {
    func mealTimeScrollStyle() -> some View {
        scrollContentBackground(.hidden)
            .background(MealTimeTheme.background)
    }

    func mealTimeContentBackground() -> some View {
        background(MealTimeTheme.background)
    }

    func mealTimeTabStyle() -> some View {
        background(MealTimeTheme.background)
    }

    func mealTimeListStyle() -> some View {
        listStyle(.plain)
            .listSectionSpacing(16)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
    }

    func mealTimeListSectionRow() -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
    }
}

struct MealTimeListSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                content()
            }
            .background(MealTimeTheme.listRow)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(MealTimeTheme.border, lineWidth: 1)
            }
        }
    }
}

struct MealTimeListSectionDivider: View {
    var body: some View {
        Divider()
            .overlay(MealTimeTheme.border.opacity(0.6))
            .padding(.leading, 16)
    }
}

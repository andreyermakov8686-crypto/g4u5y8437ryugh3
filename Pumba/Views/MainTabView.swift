import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showAddBook = false
    @EnvironmentObject var bookStore: BookStore

    var body: some View {
        ZStack(alignment: .bottom) {
            AnimatedBackground()

            Group {
                switch selectedTab {
                case 0:
                    DashboardView()
                case 1:
                    BookListView()
                case 3:
                    StatisticsView()
                case 4:
                    SettingsView()
                default:
                    DashboardView()
                }
            }

            NeomorphicTabBar(selectedTab: $selectedTab, showAddBook: $showAddBook)
        }
        .sheet(isPresented: $showAddBook) {
            AddBookView()
        }
    }
}

struct NeomorphicTabBar: View {
    @Binding var selectedTab: Int
    @Binding var showAddBook: Bool

    var body: some View {
        HStack(spacing: 0) {
            NeomorphicTabIcon(icon: "house", selectedIcon: "house.fill", isSelected: selectedTab == 0) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    selectedTab = 0
                }
            }

            NeomorphicTabIcon(icon: "book", selectedIcon: "book.fill", isSelected: selectedTab == 1) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    selectedTab = 1
                }
            }

            NeomorphicAddButton {
                showAddBook = true
            }

            NeomorphicTabIcon(icon: "chart.bar", selectedIcon: "chart.bar.fill", isSelected: selectedTab == 3) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    selectedTab = 3
                }
            }

            NeomorphicTabIcon(icon: "gearshape", selectedIcon: "gearshape.fill", isSelected: selectedTab == 4) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    selectedTab = 4
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(AppTheme.cardBackground)
                .shadow(color: AppTheme.shadow.opacity(0.35), radius: 10, x: 6, y: 6)
                .shadow(color: AppTheme.highlight.opacity(0.95), radius: 10, x: -6, y: -6)
        )
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }
}

struct NeomorphicTabIcon: View {
    let icon: String
    let selectedIcon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.15))
                            .frame(width: 44, height: 44)
                    }

                    Image(systemName: isSelected ? selectedIcon : icon)
                        .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? AppTheme.accent : AppTheme.textSecondary)
                }
                .frame(width: 44, height: 44)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct NeomorphicAddButton: View {
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.accent, AppTheme.accent.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                    .shadow(color: AppTheme.accent.opacity(0.4), radius: 10, y: 4)

                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }
            .scaleEffect(isPressed ? 0.92 : 1.0)
        }
        .buttonStyle(.plain)
        .offset(y: -12)
    }
}

#Preview {
    MainTabView()
        .environmentObject(BookStore())
}

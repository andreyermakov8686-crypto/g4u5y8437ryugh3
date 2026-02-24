import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var bookStore: BookStore
    @State private var showingGoalSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        profileCard
                        readingGoalSection
                        summaryGrid
                        aboutSection

                        Spacer(minLength: 120)
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingGoalSheet) {
            GoalSettingSheet()
        }
    }

    private var profileCard: some View {
        NeomorphicCard(padding: 28, cornerRadius: 28) {
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent.opacity(0.2), AppTheme.accent.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 90, height: 90)
                        .shadow(color: AppTheme.shadow.opacity(0.2), radius: 6, x: 3, y: 3)
                        .shadow(color: AppTheme.highlight.opacity(0.9), radius: 6, x: -3, y: -3)

                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(AppTheme.accent)
                }

                VStack(spacing: 6) {
                    Text("My Reading Profile")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("\(bookStore.books.count) books in library")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var readingGoalSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Reading Goal")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)

            NeomorphicCard(padding: 20, cornerRadius: 24) {
                VStack(spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Yearly Goal")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)

                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("\(bookStore.yearlyGoal)")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundStyle(AppTheme.textPrimary)

                                Text("books")
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                        }

                        Spacer()

                        Button {
                            showingGoalSheet = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "pencil")
                                Text("Edit")
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.accent)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(AppTheme.accent.opacity(0.15))
                            .clipShape(Capsule())
                        }
                    }

                    VStack(spacing: 10) {
                        HStack {
                            Text("Progress")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(AppTheme.textSecondary)

                            Spacer()

                            Text("\(bookStore.completedThisYear) / \(bookStore.yearlyGoal)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.accent)
                        }

                        NeomorphicProgress(
                            progress: bookStore.goalProgress,
                            height: 12,
                            accentColor: AppTheme.accent
                        )
                    }
                }
            }
        }
    }

    private var summaryGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Library Summary")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                SummaryCard(
                    title: "Total Books",
                    value: "\(bookStore.books.count)",
                    icon: "books.vertical.fill",
                    color: AppTheme.accent
                )

                SummaryCard(
                    title: "Completed",
                    value: "\(bookStore.completedBooks.count)",
                    icon: "checkmark.circle.fill",
                    color: AppTheme.success
                )

                SummaryCard(
                    title: "In Progress",
                    value: "\(bookStore.currentlyReading.count)",
                    icon: "book.fill",
                    color: Color(hex: "74B9FF")
                )

                SummaryCard(
                    title: "Wishlist",
                    value: "\(bookStore.wishlistBooks.count)",
                    icon: "heart.fill",
                    color: AppTheme.accentSecondary
                )
            }
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("About")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)

            NeomorphicCard(padding: 20, cornerRadius: 24) {
                VStack(spacing: 18) {
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.accent, AppTheme.accent.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 64, height: 64)
                                .shadow(color: AppTheme.accent.opacity(0.3), radius: 8, y: 4)

                            Image(systemName: "books.vertical.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("BookShelf")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.textPrimary)

                            Text("Version 1.0.0")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }

                        Spacer()
                    }

                    Text("Track your reading journey, set goals, and discover insights about your reading habits.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        NeomorphicCard(padding: 16, cornerRadius: 20) {
            VStack(alignment: .leading, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)

                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.textPrimary)

                    Text(title)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct GoalSettingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var bookStore: BookStore
    @State private var goalValue: Int = 24

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                VStack(spacing: 36) {
                    VStack(spacing: 10) {
                        Text("Set Your Reading Goal")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(AppTheme.textPrimary)

                        Text("How many books do you want to read this year?")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    ZStack {
                        Circle()
                            .fill(AppTheme.cardBackground)
                            .frame(width: 180, height: 180)
                            .shadow(color: AppTheme.shadow.opacity(0.35), radius: 12, x: 8, y: 8)
                            .shadow(color: AppTheme.highlight.opacity(0.95), radius: 12, x: -8, y: -8)

                        VStack(spacing: 4) {
                            Text("\(goalValue)")
                                .font(.system(size: 56, weight: .bold))
                                .foregroundStyle(AppTheme.accent)

                            Text("books")
                                .font(.title3)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }

                    HStack(spacing: 40) {
                        GoalAdjustButton(systemName: "minus") {
                            if goalValue > 1 {
                                withAnimation(.spring(response: 0.2)) {
                                    goalValue -= 1
                                }
                            }
                        }

                        GoalAdjustButton(systemName: "plus") {
                            if goalValue < 100 {
                                withAnimation(.spring(response: 0.2)) {
                                    goalValue += 1
                                }
                            }
                        }
                    }

                    VStack(spacing: 14) {
                        Text("Suggested goals")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(AppTheme.textSecondary)

                        HStack(spacing: 14) {
                            ForEach([12, 24, 36, 52], id: \.self) { value in
                                Button {
                                    withAnimation(.spring(response: 0.3)) {
                                        goalValue = value
                                    }
                                } label: {
                                    Text("\(value)")
                                        .font(.headline)
                                        .foregroundStyle(goalValue == value ? .white : AppTheme.accent)
                                        .frame(width: 60, height: 48)
                                        .background(
                                            Group {
                                                if goalValue == value {
                                                    AppTheme.accent
                                                } else {
                                                    AppTheme.cardBackground
                                                }
                                            }
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                        .shadow(color: goalValue == value ? AppTheme.accent.opacity(0.3) : AppTheme.shadow.opacity(0.2), radius: goalValue == value ? 6 : 4, x: goalValue == value ? 0 : 2, y: goalValue == value ? 3 : 2)
                                        .shadow(color: goalValue == value ? .clear : AppTheme.highlight.opacity(0.9), radius: 4, x: -2, y: -2)
                                }
                            }
                        }
                    }

                    Spacer()

                    Button {
                        bookStore.yearlyGoal = goalValue
                        dismiss()
                    } label: {
                        Text("Save Goal")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [AppTheme.accent, AppTheme.accent.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .shadow(color: AppTheme.accent.opacity(0.4), radius: 10, y: 5)
                    }
                }
                .padding(24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.accent)
                }
            }
            .onAppear {
                goalValue = bookStore.yearlyGoal
            }
        }
    }
}

struct GoalAdjustButton: View {
    let systemName: String
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(AppTheme.cardBackground)
                    .frame(width: 64, height: 64)
                    .shadow(color: isPressed ? AppTheme.shadow.opacity(0.15) : AppTheme.shadow.opacity(0.3), radius: isPressed ? 2 : 6, x: isPressed ? 1 : 4, y: isPressed ? 1 : 4)
                    .shadow(color: isPressed ? AppTheme.highlight.opacity(0.5) : AppTheme.highlight.opacity(0.9), radius: isPressed ? 2 : 6, x: isPressed ? -1 : -4, y: isPressed ? -1 : -4)

                Image(systemName: systemName)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.accent)
            }
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(BookStore())
}

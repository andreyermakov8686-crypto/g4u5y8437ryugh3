import SwiftUI
import Charts

enum StatisticsTab: String, CaseIterable, Identifiable {
    case monthly
    case genres
    case authors

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monthly: return "Monthly"
        case .genres: return "Genres"
        case .authors: return "Authors"
        }
    }

    var icon: String {
        switch self {
        case .monthly: return "calendar"
        case .genres: return "tag.fill"
        case .authors: return "person.fill"
        }
    }
}

struct StatisticsView: View {
    @EnvironmentObject var bookStore: BookStore
    @State private var selectedTab: StatisticsTab = .monthly

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        headerCard
                        tabSelector

                        switch selectedTab {
                        case .monthly:
                            monthlyContent
                        case .genres:
                            genresContent
                        case .authors:
                            authorsContent
                        }

                        insightsSection

                        Spacer(minLength: 120)
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var headerCard: some View {
        NeomorphicCard(padding: 24, cornerRadius: 28) {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Statistics")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(AppTheme.textPrimary)

                        Text("Your reading insights")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    Spacer()

                    ZStack {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.15))
                            .frame(width: 50, height: 50)

                        Image(systemName: "chart.bar.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.accent)
                    }
                }

                HStack(spacing: 0) {
                    StatHeaderItem(
                        value: "\(bookStore.books.count)",
                        label: "Total Books",
                        color: AppTheme.accent
                    )

                    StatHeaderItem(
                        value: formatNumber(bookStore.totalPagesRead),
                        label: "Pages Read",
                        color: AppTheme.accentSecondary
                    )

                    StatHeaderItem(
                        value: bookStore.averageRating > 0 ?
                            String(format: "%.1f", bookStore.averageRating) : "-",
                        label: "Avg Rating",
                        color: AppTheme.warning
                    )
                }
            }
        }
    }

    private var tabSelector: some View {
        HStack(spacing: 10) {
            ForEach(StatisticsTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.subheadline)
                        Text(tab.displayName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(selectedTab == tab ? .white : AppTheme.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(
                        Group {
                            if selectedTab == tab {
                                AppTheme.accent
                            } else {
                                AppTheme.cardBackground
                            }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: selectedTab == tab ? AppTheme.accent.opacity(0.3) : AppTheme.shadow.opacity(0.2), radius: selectedTab == tab ? 6 : 4, x: selectedTab == tab ? 0 : 2, y: selectedTab == tab ? 3 : 2)
                    .shadow(color: selectedTab == tab ? .clear : AppTheme.highlight.opacity(0.9), radius: 4, x: -2, y: -2)
                }
            }
        }
    }

    private var monthlyContent: some View {
        VStack(spacing: 16) {
            NeomorphicCard(padding: 20, cornerRadius: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Books by Month")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)

                    if bookStore.booksByMonth.allSatisfy({ $0.count == 0 }) {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.bar")
                                .font(.largeTitle)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text("Complete books to see monthly stats")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                    } else {
                        Chart(bookStore.booksByMonth, id: \.month) { item in
                            BarMark(
                                x: .value("Month", item.month),
                                y: .value("Count", item.count)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppTheme.accent, AppTheme.success],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .cornerRadius(6)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { _ in
                                AxisValueLabel()
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                        }
                        .frame(height: 180)
                    }
                }
            }

            if let bestMonth = bookStore.bestMonth, bestMonth.count > 0 {
                NeomorphicCard(padding: 18, cornerRadius: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Best Month")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text(bestMonth.month)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.textPrimary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(bestMonth.count)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.accent)
                            Text("books")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }

            NeomorphicCard(padding: 18, cornerRadius: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly Average")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                        Text(String(format: "%.1f", bookStore.averageBooksPerMonth))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(AppTheme.textPrimary)
                    }

                    Spacer()

                    Text("books/month")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }

    private var genresContent: some View {
        VStack(spacing: 16) {
            if !bookStore.genreDistribution.isEmpty {
                NeomorphicCard(padding: 20, cornerRadius: 24) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Genre Distribution")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)

                        HStack(spacing: 20) {
                            Chart(bookStore.genreDistribution, id: \.genre) { item in
                                SectorMark(
                                    angle: .value("Count", item.count),
                                    innerRadius: .ratio(0.5),
                                    angularInset: 2
                                )
                                .foregroundStyle(item.genre.color)
                                .cornerRadius(4)
                            }
                            .frame(width: 140, height: 140)

                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(bookStore.genreDistribution.prefix(4), id: \.genre) { item in
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(item.genre.color)
                                            .frame(width: 10, height: 10)

                                        Text(item.genre.displayName)
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.textPrimary)
                                            .lineLimit(1)

                                        Spacer()

                                        Text("\(item.count)")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .foregroundStyle(item.genre.color)
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(spacing: 12) {
                    ForEach(bookStore.genreDistribution.prefix(5), id: \.genre) { item in
                        GenreDetailCard(
                            genre: item.genre,
                            count: item.count,
                            percentage: item.percentage
                        )
                    }
                }
            } else {
                emptyGenreState
            }
        }
    }

    private var authorsContent: some View {
        VStack(spacing: 16) {
            NeomorphicCard(padding: 20, cornerRadius: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Top Authors")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)

                    if bookStore.topAuthors.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "person.3")
                                .font(.largeTitle)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text("No completed books yet")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 150)
                    } else {
                        VStack(spacing: 14) {
                            ForEach(Array(bookStore.topAuthors.enumerated()), id: \.offset) { index, item in
                                AuthorRow(rank: index + 1, author: item.author, count: item.count, maxCount: bookStore.topAuthors.first?.count ?? 1)
                            }
                        }
                    }
                }
            }

            if let topAuthor = bookStore.topAuthors.first {
                NeomorphicCard(padding: 18, cornerRadius: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Favorite Author")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                            Text(topAuthor.author)
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.textPrimary)
                                .lineLimit(1)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(topAuthor.count)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.warning)
                            Text("books")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Insights")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                InsightCard(
                    title: "Reading Speed",
                    value: bookStore.readingSpeed > 0 ?
                        String(format: "%.0f", bookStore.readingSpeed) : "-",
                    subtitle: "pages/day",
                    icon: "speedometer",
                    color: Color(hex: "74B9FF")
                )

                if let longest = bookStore.longestBook {
                    InsightCard(
                        title: "Longest Book",
                        value: "\(longest.totalPages)",
                        subtitle: longest.title,
                        icon: "book.fill",
                        color: AppTheme.accentSecondary
                    )
                } else {
                    InsightCard(
                        title: "Longest Book",
                        value: "-",
                        subtitle: "Complete a book",
                        icon: "book.fill",
                        color: AppTheme.accentSecondary
                    )
                }

                if let bestRated = bookStore.bestRatedGenre {
                    InsightCard(
                        title: "Best Rated Genre",
                        value: String(format: "%.1f★", bestRated.rating),
                        subtitle: bestRated.genre.displayName,
                        icon: "star.fill",
                        color: AppTheme.warning
                    )
                } else {
                    InsightCard(
                        title: "Best Rated Genre",
                        value: "-",
                        subtitle: "Rate some books",
                        icon: "star.fill",
                        color: AppTheme.warning
                    )
                }

                InsightCard(
                    title: "Completed",
                    value: "\(bookStore.completedBooks.count)",
                    subtitle: "books finished",
                    icon: "checkmark.circle.fill",
                    color: AppTheme.success
                )
            }
        }
    }

    private var emptyGenreState: some View {
        NeomorphicCard(padding: 24, cornerRadius: 24) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(AppTheme.accent.opacity(0.1))
                        .frame(width: 70, height: 70)

                    Image(systemName: "chart.pie")
                        .font(.system(size: 30))
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Text("No genre data yet")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Add books to see your genre distribution")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }

    private func formatNumber(_ number: Int) -> String {
        if number >= 1000 {
            return String(format: "%.1fK", Double(number) / 1000)
        }
        return "\(number)"
    }
}

struct StatHeaderItem: View {
    let value: String
    let label: String
    var color: Color = AppTheme.accent

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)

            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AuthorRow: View {
    let rank: Int
    let author: String
    let count: Int
    let maxCount: Int

    var progress: Double {
        guard maxCount > 0 else { return 0 }
        return Double(count) / Double(maxCount)
    }

    var rankColor: Color {
        switch rank {
        case 1: return Color(hex: "FFD700")
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return AppTheme.accent
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(rankColor)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 4) {
                Text(author)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppTheme.shadow.opacity(0.15))

                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [rankColor, rankColor.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(height: 6)
            }

            Text("\(count)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textSecondary)
                .frame(width: 30, alignment: .trailing)
        }
    }
}

struct GenreDetailCard: View {
    let genre: BookGenre
    let count: Int
    let percentage: Double

    var body: some View {
        NeomorphicCard(padding: 14, cornerRadius: 18) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(genre.color.opacity(0.15))
                        .frame(width: 46, height: 46)

                    Image(systemName: genre.icon)
                        .font(.title3)
                        .foregroundStyle(genre.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(genre.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("\(count) books")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "%.0f%%", percentage * 100))
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(genre.color)

                    NeomorphicProgress(
                        progress: percentage,
                        height: 6,
                        accentColor: genre.color
                    )
                    .frame(width: 60)
                }
            }
        }
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        NeomorphicCard(padding: 16, cornerRadius: 20) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)

                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)

                    Text(value)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.textPrimary)

                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                }

                Spacer()
            }
        }
    }
}

#Preview {
    StatisticsView()
        .environmentObject(BookStore())
}

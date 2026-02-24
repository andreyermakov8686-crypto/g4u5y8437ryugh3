import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var bookStore: BookStore
    @State private var showAddBook = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        headerSection

                        if !bookStore.currentlyReading.isEmpty {
                            currentlyReadingSection
                        }

                        readingGoalCard

                        statsGrid

                        if !bookStore.recentlyFinished.isEmpty {
                            recentlyFinishedSection
                        }

                        Spacer(minLength: 120)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAddBook) {
            AddBookView()
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Library")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("\(bookStore.books.count) books")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            Button {
                showAddBook = true
            } label: {
                ZStack {
                    Circle()
                        .fill(AppTheme.cardBackground)
                        .frame(width: 48, height: 48)
                        .shadow(color: AppTheme.shadow.opacity(0.3), radius: 5, x: 3, y: 3)
                        .shadow(color: AppTheme.highlight.opacity(0.9), radius: 5, x: -3, y: -3)

                    Image(systemName: "plus")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var currentlyReadingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Currently Reading")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.textPrimary)

                Spacer()

                Text("\(bookStore.currentlyReading.count)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(AppTheme.accent.opacity(0.1))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(bookStore.currentlyReading) { book in
                        CurrentlyReadingCard(book: book)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var readingGoalCard: some View {
        NeomorphicCard(padding: 24, cornerRadius: 28) {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "target")
                            .font(.title3)
                            .foregroundStyle(AppTheme.accent)

                        Text("Reading Goal")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    Text("\(bookStore.completedThisYear) of \(bookStore.yearlyGoal)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("books this year")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                ZStack {
                    NeomorphicCircularProgress(
                        progress: bookStore.goalProgress,
                        lineWidth: 10,
                        size: 100,
                        accentColor: AppTheme.accent
                    )

                    Text("\(Int(bookStore.goalProgress * 100))%")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                title: "Books This Year",
                value: "\(bookStore.completedThisYear)",
                icon: "book.fill",
                color: AppTheme.accent
            )

            StatCard(
                title: "Pages Read",
                value: formatNumber(bookStore.totalPagesRead),
                icon: "doc.text.fill",
                color: AppTheme.accentSecondary
            )

            StatCard(
                title: "Average Rating",
                value: bookStore.averageRating > 0 ? String(format: "%.1f", bookStore.averageRating) : "-",
                icon: "star.fill",
                color: AppTheme.warning
            )

            StatCard(
                title: "Favorite Genre",
                value: bookStore.favoriteGenre?.displayName ?? "-",
                icon: bookStore.favoriteGenre?.icon ?? "questionmark",
                color: bookStore.favoriteGenre?.color ?? AppTheme.textSecondary
            )
        }
        .padding(.horizontal, 20)
    }

    private var recentlyFinishedSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recently Finished")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 20)

            VStack(spacing: 12) {
                ForEach(bookStore.recentlyFinished) { book in
                    RecentBookRow(book: book)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func formatNumber(_ number: Int) -> String {
        if number >= 1000 {
            return String(format: "%.1fK", Double(number) / 1000)
        }
        return "\(number)"
    }
}

struct CurrentlyReadingCard: View {
    let book: Book
    @EnvironmentObject var bookStore: BookStore
    @State private var showEditSheet = false

    var body: some View {
        Button {
            showEditSheet = true
        } label: {
            NeomorphicCard(padding: 16, cornerRadius: 24) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        BookCoverPlaceholder(genre: book.genre, size: CGSize(width: 55, height: 80))

                        VStack(alignment: .leading, spacing: 6) {
                            Text(book.title)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(AppTheme.textPrimary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

                            Text(book.author)
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                                .lineLimit(1)

                            Spacer()

                            GenreBadge(genre: book.genre)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Page \(book.currentPage) of \(book.totalPages)")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)

                            Spacer()

                            Text("\(book.progressPercentage)%")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(book.genre.color)
                        }

                        NeomorphicProgress(
                            progress: book.readingProgress,
                            height: 8,
                            accentColor: book.genre.color
                        )
                    }
                }
                .frame(width: 200)
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showEditSheet) {
            AddBookView(bookToEdit: book)
        }
    }
}

struct RecentBookRow: View {
    let book: Book
    @State private var showEditSheet = false

    var body: some View {
        Button {
            showEditSheet = true
        } label: {
            NeomorphicCard(padding: 14, cornerRadius: 18) {
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(book.genre.color)
                        .frame(width: 4, height: 50)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(book.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.textPrimary)
                            .lineLimit(1)

                        Text(book.author)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    if let rating = book.rating {
                        RatingView(rating: rating, size: 12)
                    }

                    if let finishDate = book.finishDate {
                        Text(finishDate, style: .date)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showEditSheet) {
            AddBookView(bookToEdit: book)
        }
    }
}

#Preview {
    DashboardView()
        .environmentObject(BookStore())
}

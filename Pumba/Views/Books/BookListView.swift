import SwiftUI

struct BookListView: View {
    @EnvironmentObject var bookStore: BookStore
    @State private var searchText = ""
    @State private var selectedStatus: ReadingStatus?
    @State private var selectedGenre: BookGenre?
    @State private var sortOption: SortOption = .dateAdded
    @State private var showAddBook = false
    @State private var bookToEdit: Book?

    var filteredBooks: [Book] {
        bookStore.sortedBooks(
            bookStore.filteredBooks(
                searchText: searchText,
                status: selectedStatus,
                genre: selectedGenre
            ),
            by: sortOption
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                VStack(spacing: 0) {
                    headerSection
                    searchBar
                    statusFilter
                    genreFilter
                    bookList
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAddBook) {
            AddBookView()
        }
        .sheet(item: $bookToEdit) { book in
            AddBookView(bookToEdit: book)
        }
    }

    private var headerSection: some View {
        HStack {
            Text("Library")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()

            Menu {
                ForEach(SortOption.allCases) { option in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            sortOption = option
                        }
                    } label: {
                        Label(option.displayName, systemImage: option.icon)
                    }
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(AppTheme.cardBackground)
                        .frame(width: 44, height: 44)
                        .shadow(color: AppTheme.shadow.opacity(0.3), radius: 4, x: 3, y: 3)
                        .shadow(color: AppTheme.highlight.opacity(0.9), radius: 4, x: -3, y: -3)

                    Image(systemName: "arrow.up.arrow.down")
                        .font(.body)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var searchBar: some View {
        NeomorphicTextField(placeholder: "Search books or authors...", text: $searchText, icon: "magnifyingglass")
            .padding(.horizontal, 20)
            .padding(.top, 16)
    }

    private var statusFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(
                    title: "All",
                    isSelected: selectedStatus == nil,
                    color: AppTheme.accent
                ) {
                    withAnimation(.spring(response: 0.3)) {
                        selectedStatus = nil
                    }
                }

                ForEach(ReadingStatus.allCases) { status in
                    FilterChip(
                        title: status.shortName,
                        isSelected: selectedStatus == status,
                        color: status.color
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedStatus = selectedStatus == status ? nil : status
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 16)
    }

    private var genreFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(BookGenre.allCases) { genre in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            selectedGenre = selectedGenre == genre ? nil : genre
                        }
                    } label: {
                        GenreBadge(genre: genre, isSelected: selectedGenre == genre)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 12)
    }

    private var bookList: some View {
        Group {
            if filteredBooks.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredBooks) { book in
                            BookRow(book: book)
                                .onTapGesture {
                                    bookToEdit = book
                                }
                                .contextMenu {
                                    Button {
                                        bookToEdit = book
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }

                                    Menu {
                                        ForEach(ReadingStatus.allCases) { status in
                                            Button {
                                                var updatedBook = book
                                                updatedBook.status = status
                                                if status == .completed {
                                                    updatedBook.currentPage = updatedBook.totalPages
                                                    updatedBook.finishDate = Date()
                                                } else if status == .reading && book.startDate == nil {
                                                    updatedBook.startDate = Date()
                                                }
                                                bookStore.updateBook(updatedBook)
                                            } label: {
                                                Label(status.displayName, systemImage: status.icon)
                                            }
                                        }
                                    } label: {
                                        Label("Change Status", systemImage: "arrow.triangle.2.circlepath")
                                    }

                                    Divider()

                                    Button(role: .destructive) {
                                        bookStore.deleteBook(book)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }

                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.cardBackground)
                    .frame(width: 100, height: 100)
                    .shadow(color: AppTheme.shadow.opacity(0.3), radius: 8, x: 5, y: 5)
                    .shadow(color: AppTheme.highlight.opacity(0.9), radius: 8, x: -5, y: -5)

                Image(systemName: "books.vertical")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            VStack(spacing: 8) {
                Text(searchText.isEmpty && selectedStatus == nil && selectedGenre == nil ?
                     "Your library is empty" : "No books found")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(searchText.isEmpty && selectedStatus == nil && selectedGenre == nil ?
                     "Add your first book to get started" : "Try adjusting your filters")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if searchText.isEmpty && selectedStatus == nil && selectedGenre == nil {
                Button {
                    showAddBook = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Add Book")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.accent, AppTheme.accent.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: AppTheme.accent.opacity(0.4), radius: 10, y: 4)
                }
            }

            Spacer(minLength: 120)
        }
        .padding(20)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if isSelected {
                            color
                        } else {
                            AppTheme.cardBackground
                        }
                    }
                )
                .clipShape(Capsule())
                .shadow(color: isSelected ? color.opacity(0.3) : AppTheme.shadow.opacity(0.2), radius: 4, x: 2, y: 2)
                .shadow(color: isSelected ? .clear : AppTheme.highlight.opacity(0.9), radius: 4, x: -2, y: -2)
        }
    }
}

struct BookRow: View {
    let book: Book

    var body: some View {
        NeomorphicCard(padding: 14, cornerRadius: 20) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(book.genre.color)
                    .frame(width: 4, height: 60)

                VStack(alignment: .leading, spacing: 6) {
                    Text(book.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)

                    Text(book.author)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        if book.status == .reading {
                            HStack(spacing: 6) {
                                NeomorphicProgress(
                                    progress: book.readingProgress,
                                    height: 6,
                                    accentColor: book.genre.color
                                )
                                .frame(width: 60)

                                Text("\(book.progressPercentage)%")
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundStyle(book.genre.color)
                            }
                        } else if let rating = book.rating {
                            RatingView(rating: rating, size: 12)
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 8) {
                    StatusBadge(status: book.status)

                    if book.totalPages > 0 {
                        Text("\(book.totalPages) pages")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }
            }
        }
    }
}

#Preview {
    BookListView()
        .environmentObject(BookStore())
}

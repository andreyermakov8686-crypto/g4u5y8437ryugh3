import Foundation
import SwiftUI
import Combine

class BookStore: ObservableObject {
    @Published var books: [Book] = [] {
        didSet {
            saveBooks()
        }
    }

    @Published var yearlyGoal: Int = 24 {
        didSet {
            UserDefaults.standard.set(yearlyGoal, forKey: "yearlyGoal")
        }
    }

    private let booksKey = "savedBooks"

    init() {
        loadBooks()
        yearlyGoal = UserDefaults.standard.integer(forKey: "yearlyGoal")
        if yearlyGoal == 0 {
            yearlyGoal = 24
        }
    }

    private func loadBooks() {
        guard let data = UserDefaults.standard.data(forKey: booksKey),
              let decoded = try? JSONDecoder().decode([Book].self, from: data) else {
            return
        }
        books = decoded
    }

    private func saveBooks() {
        guard let encoded = try? JSONEncoder().encode(books) else { return }
        UserDefaults.standard.set(encoded, forKey: booksKey)
    }

    func addBook(_ book: Book) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            books.append(book)
        }
    }

    func updateBook(_ book: Book) {
        if let index = books.firstIndex(where: { $0.id == book.id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                books[index] = book
            }
        }
    }

    func deleteBook(_ book: Book) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            books.removeAll { $0.id == book.id }
        }
    }

    func deleteBooks(at offsets: IndexSet, from filteredBooks: [Book]) {
        let idsToDelete = offsets.map { filteredBooks[$0].id }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            books.removeAll { idsToDelete.contains($0.id) }
        }
    }

    var currentlyReading: [Book] {
        books.filter { $0.status == .reading }
    }

    var completedBooks: [Book] {
        books.filter { $0.status == .completed }
    }

    var wishlistBooks: [Book] {
        books.filter { $0.status == .wishlist }
    }

    var droppedBooks: [Book] {
        books.filter { $0.status == .dropped }
    }

    var totalPagesRead: Int {
        completedBooks.reduce(0) { $0 + $1.totalPages } +
        currentlyReading.reduce(0) { $0 + $1.currentPage }
    }

    var averageRating: Double {
        let ratedBooks = completedBooks.compactMap { $0.rating }
        guard !ratedBooks.isEmpty else { return 0 }
        return Double(ratedBooks.reduce(0, +)) / Double(ratedBooks.count)
    }

    var booksByGenre: [BookGenre: [Book]] {
        Dictionary(grouping: books, by: { $0.genre })
    }

    var booksThisYear: [Book] {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        return completedBooks.filter { book in
            guard let finishDate = book.finishDate else { return false }
            return calendar.component(.year, from: finishDate) == currentYear
        }
    }

    var completedThisYear: Int {
        booksThisYear.count
    }

    var goalProgress: Double {
        guard yearlyGoal > 0 else { return 0 }
        return min(Double(completedThisYear) / Double(yearlyGoal), 1.0)
    }

    func readingProgress(for book: Book) -> Double {
        book.readingProgress
    }

    var favoriteGenre: BookGenre? {
        let genreCounts = Dictionary(grouping: completedBooks, by: { $0.genre })
            .mapValues { $0.count }
        return genreCounts.max(by: { $0.value < $1.value })?.key
    }

    var topAuthors: [(author: String, count: Int)] {
        let authorCounts = Dictionary(grouping: completedBooks, by: { $0.author })
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        return authorCounts.prefix(5).map { (author: $0.key, count: $0.value) }
    }

    var recentlyFinished: [Book] {
        completedBooks
            .sorted { ($0.finishDate ?? .distantPast) > ($1.finishDate ?? .distantPast) }
            .prefix(5)
            .map { $0 }
    }

    var genreDistribution: [(genre: BookGenre, count: Int, percentage: Double)] {
        let total = Double(books.count)
        guard total > 0 else { return [] }
        return booksByGenre
            .map { (genre: $0.key, count: $0.value.count, percentage: Double($0.value.count) / total) }
            .sorted { $0.count > $1.count }
    }

    var booksByMonth: [(month: String, count: Int)] {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        var monthlyData: [Int: Int] = [:]
        for month in 1...12 {
            monthlyData[month] = 0
        }

        for book in completedBooks {
            guard let finishDate = book.finishDate,
                  calendar.component(.year, from: finishDate) == currentYear else { continue }
            let month = calendar.component(.month, from: finishDate)
            monthlyData[month, default: 0] += 1
        }

        return monthlyData.sorted { $0.key < $1.key }.map { entry in
            var components = DateComponents()
            components.month = entry.key
            let date = calendar.date(from: components) ?? Date()
            return (month: formatter.string(from: date), count: entry.value)
        }
    }

    var bestMonth: (month: String, count: Int)? {
        booksByMonth.max(by: { $0.count < $1.count })
    }

    var averageBooksPerMonth: Double {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        guard currentMonth > 0 else { return 0 }
        return Double(completedThisYear) / Double(currentMonth)
    }

    var readingSpeed: Double {
        let booksWithDates = completedBooks.filter { $0.startDate != nil && $0.finishDate != nil }
        guard !booksWithDates.isEmpty else { return 0 }

        var totalPages = 0
        var totalDays = 0

        for book in booksWithDates {
            guard let start = book.startDate, let finish = book.finishDate else { continue }
            let days = Calendar.current.dateComponents([.day], from: start, to: finish).day ?? 1
            totalPages += book.totalPages
            totalDays += max(days, 1)
        }

        guard totalDays > 0 else { return 0 }
        return Double(totalPages) / Double(totalDays)
    }

    var longestBook: Book? {
        completedBooks.max(by: { $0.totalPages < $1.totalPages })
    }

    var bestRatedGenre: (genre: BookGenre, rating: Double)? {
        let genreRatings = Dictionary(grouping: completedBooks.filter { $0.rating != nil }, by: { $0.genre })
            .mapValues { books -> Double in
                let ratings = books.compactMap { $0.rating }
                guard !ratings.isEmpty else { return 0 }
                return Double(ratings.reduce(0, +)) / Double(ratings.count)
            }
        guard let best = genreRatings.max(by: { $0.value < $1.value }) else { return nil }
        return (genre: best.key, rating: best.value)
    }

    func filteredBooks(searchText: String, status: ReadingStatus?, genre: BookGenre?) -> [Book] {
        var result = books

        if let status = status {
            result = result.filter { $0.status == status }
        }

        if let genre = genre {
            result = result.filter { $0.genre == genre }
        }

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.author.localizedCaseInsensitiveContains(searchText)
            }
        }

        return result
    }

    func sortedBooks(_ books: [Book], by sortOption: SortOption) -> [Book] {
        switch sortOption {
        case .dateAdded:
            return books.reversed()
        case .title:
            return books.sorted { $0.title.localizedCompare($1.title) == .orderedAscending }
        case .author:
            return books.sorted { $0.author.localizedCompare($1.author) == .orderedAscending }
        case .rating:
            return books.sorted { ($0.rating ?? 0) > ($1.rating ?? 0) }
        case .progress:
            return books.sorted { $0.readingProgress > $1.readingProgress }
        }
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case dateAdded
    case title
    case author
    case rating
    case progress

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dateAdded: return "Date Added"
        case .title: return "Title"
        case .author: return "Author"
        case .rating: return "Rating"
        case .progress: return "Progress"
        }
    }

    var icon: String {
        switch self {
        case .dateAdded: return "calendar"
        case .title: return "textformat"
        case .author: return "person"
        case .rating: return "star.fill"
        case .progress: return "chart.line.uptrend.xyaxis"
        }
    }
}

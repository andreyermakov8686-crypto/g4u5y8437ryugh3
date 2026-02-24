import Foundation
import SwiftUI

enum BookGenre: String, Codable, CaseIterable, Identifiable {
    case fiction
    case nonFiction
    case sciFi
    case fantasy
    case mystery
    case biography
    case business
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fiction: return "Fiction"
        case .nonFiction: return "Non-Fiction"
        case .sciFi: return "Sci-Fi"
        case .fantasy: return "Fantasy"
        case .mystery: return "Mystery"
        case .biography: return "Biography"
        case .business: return "Business"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .fiction: return "book.fill"
        case .nonFiction: return "text.book.closed.fill"
        case .sciFi: return "sparkles"
        case .fantasy: return "wand.and.stars"
        case .mystery: return "magnifyingglass"
        case .biography: return "person.fill"
        case .business: return "briefcase.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .fiction: return Color(hex: "FF6B6B")
        case .nonFiction: return Color(hex: "4ECDC4")
        case .sciFi: return Color(hex: "74B9FF")
        case .fantasy: return Color(hex: "DDA0DD")
        case .mystery: return Color(hex: "FFE66D")
        case .biography: return Color(hex: "95E1D3")
        case .business: return Color(hex: "FF8E53")
        case .other: return Color(hex: "A8A8A8")
        }
    }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [color, color.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum ReadingStatus: String, Codable, CaseIterable, Identifiable {
    case reading
    case completed
    case wishlist
    case dropped

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .reading: return "Currently Reading"
        case .completed: return "Completed"
        case .wishlist: return "Want to Read"
        case .dropped: return "Dropped"
        }
    }

    var shortName: String {
        switch self {
        case .reading: return "Reading"
        case .completed: return "Completed"
        case .wishlist: return "Wishlist"
        case .dropped: return "Dropped"
        }
    }

    var icon: String {
        switch self {
        case .reading: return "book.fill"
        case .completed: return "checkmark.circle.fill"
        case .wishlist: return "heart.fill"
        case .dropped: return "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .reading: return Color(hex: "4ECDC4")
        case .completed: return Color(hex: "38EF7D")
        case .wishlist: return Color(hex: "FF6B6B")
        case .dropped: return Color(hex: "A8A8A8")
        }
    }
}

enum TimePeriod: String, CaseIterable, Identifiable {
    case week
    case month
    case quarter
    case year
    case allTime

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        case .quarter: return "Quarter"
        case .year: return "Year"
        case .allTime: return "All Time"
        }
    }
}

struct Book: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var author: String
    var genre: BookGenre
    var status: ReadingStatus
    var totalPages: Int
    var currentPage: Int
    var rating: Int?
    var startDate: Date?
    var finishDate: Date?
    var note: String

    init(
        id: UUID = UUID(),
        title: String = "",
        author: String = "",
        genre: BookGenre = .fiction,
        status: ReadingStatus = .wishlist,
        totalPages: Int = 0,
        currentPage: Int = 0,
        rating: Int? = nil,
        startDate: Date? = nil,
        finishDate: Date? = nil,
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.genre = genre
        self.status = status
        self.totalPages = totalPages
        self.currentPage = currentPage
        self.rating = rating
        self.startDate = startDate
        self.finishDate = finishDate
        self.note = note
    }

    var readingProgress: Double {
        guard totalPages > 0 else { return 0 }
        return Double(currentPage) / Double(totalPages)
    }

    var progressPercentage: Int {
        Int(readingProgress * 100)
    }

    var ratingStars: String {
        guard let rating = rating else { return "" }
        return String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating)
    }
}


import SwiftUI

struct AddBookView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var bookStore: BookStore

    let bookToEdit: Book?

    @State private var title: String = ""
    @State private var author: String = ""
    @State private var genre: BookGenre = .fiction
    @State private var status: ReadingStatus = .wishlist
    @State private var totalPages: String = ""
    @State private var currentPage: String = ""
    @State private var rating: Int? = nil
    @State private var startDate: Date = Date()
    @State private var finishDate: Date = Date()
    @State private var hasStartDate: Bool = false
    @State private var hasFinishDate: Bool = false
    @State private var note: String = ""
    @State private var showDeleteAlert = false

    var isEditing: Bool {
        bookToEdit != nil
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !author.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(bookToEdit: Book? = nil) {
        self.bookToEdit = bookToEdit
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        titleSection
                        authorSection
                        genreSection
                        statusSection
                        pagesSection
                        ratingSection
                        datesSection
                        noteSection

                        saveButton

                        if isEditing {
                            deleteButton
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle(isEditing ? "Edit Book" : "Add Book")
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
                if let book = bookToEdit {
                    loadBook(book)
                }
            }
            .alert("Delete Book", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let book = bookToEdit {
                        bookStore.deleteBook(book)
                        dismiss()
                    }
                }
            } message: {
                Text("Are you sure you want to delete this book? This action cannot be undone.")
            }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Title", systemImage: "book.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            NeomorphicTextField(placeholder: "Book title", text: $title)
        }
    }

    private var authorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Author", systemImage: "person.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            NeomorphicTextField(placeholder: "Author name", text: $author)
        }
    }

    private var genreSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Genre", systemImage: "tag.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 14) {
                ForEach(BookGenre.allCases) { g in
                    GenreButton(genre: g, isSelected: genre == g) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            genre = g
                        }
                    }
                }
            }
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Status", systemImage: "flag.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            HStack(spacing: 10) {
                ForEach([ReadingStatus.reading, .completed, .wishlist], id: \.self) { s in
                    StatusButton(status: s, isSelected: status == s) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            status = s
                            if s == .reading && !hasStartDate {
                                hasStartDate = true
                                startDate = Date()
                            }
                            if s == .completed && !hasFinishDate {
                                hasFinishDate = true
                                finishDate = Date()
                            }
                        }
                    }
                }
            }
        }
    }

    private var pagesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Pages", systemImage: "doc.text.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Total")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)

                    NeomorphicTextField(placeholder: "0", text: $totalPages)
                }

                if status == .reading {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Current")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)

                        NeomorphicTextField(placeholder: "0", text: $currentPage)
                    }
                }
            }

            if status == .reading, let total = Int(totalPages), total > 0 {
                let current = Int(currentPage) ?? 0
                let progress = min(Double(current) / Double(total), 1.0)

                VStack(spacing: 10) {
                    NeomorphicProgress(progress: progress, height: 10, accentColor: genre.color)

                    Text("\(Int(progress * 100))% complete")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(genre.color)
                }
            }
        }
    }

    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Rating", systemImage: "star.fill")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            NeomorphicCard(padding: 16, cornerRadius: 18) {
                HStack {
                    InteractiveRatingView(rating: $rating)
                    Spacer()
                    if rating != nil {
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                rating = nil
                            }
                        } label: {
                            Text("Clear")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var datesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Dates", systemImage: "calendar")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            VStack(spacing: 12) {
                DateToggleRow(
                    title: "Start Date",
                    isEnabled: $hasStartDate,
                    date: $startDate
                )

                DateToggleRow(
                    title: "Finish Date",
                    isEnabled: $hasFinishDate,
                    date: $finishDate
                )
            }
        }
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Notes / Review", systemImage: "note.text")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)

            TextEditor(text: $note)
                .frame(minHeight: 100)
                .scrollContentBackground(.hidden)
                .foregroundStyle(AppTheme.textPrimary)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(AppTheme.cardBackground)
                        .shadow(color: AppTheme.shadow.opacity(0.25), radius: 4, x: 3, y: 3)
                        .shadow(color: AppTheme.highlight.opacity(0.9), radius: 4, x: -3, y: -3)
                )
        }
    }

    private var saveButton: some View {
        Button {
            saveBook()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isEditing ? "checkmark" : "plus")
                Text(isEditing ? "Save Changes" : "Add Book")
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: isValid ? [AppTheme.accent, AppTheme.accent.opacity(0.8)] : [AppTheme.shadow, AppTheme.shadow.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: isValid ? AppTheme.accent.opacity(0.4) : .clear, radius: 10, y: 5)
        }
        .disabled(!isValid)
    }

    private var deleteButton: some View {
        Button {
            showDeleteAlert = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trash")
                Text("Delete Book")
            }
            .font(.headline)
            .foregroundStyle(AppTheme.accentSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(AppTheme.accentSecondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppTheme.accentSecondary.opacity(0.3), lineWidth: 1)
            )
        }
    }

    private func loadBook(_ book: Book) {
        title = book.title
        author = book.author
        genre = book.genre
        status = book.status
        totalPages = book.totalPages > 0 ? String(book.totalPages) : ""
        currentPage = book.currentPage > 0 ? String(book.currentPage) : ""
        rating = book.rating
        if let start = book.startDate {
            hasStartDate = true
            startDate = start
        }
        if let finish = book.finishDate {
            hasFinishDate = true
            finishDate = finish
        }
        note = book.note
    }

    private func saveBook() {
        let book = Book(
            id: bookToEdit?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespaces),
            author: author.trimmingCharacters(in: .whitespaces),
            genre: genre,
            status: status,
            totalPages: Int(totalPages) ?? 0,
            currentPage: status == .completed ? (Int(totalPages) ?? 0) : (Int(currentPage) ?? 0),
            rating: rating,
            startDate: hasStartDate ? startDate : nil,
            finishDate: hasFinishDate ? finishDate : nil,
            note: note
        )

        if isEditing {
            bookStore.updateBook(book)
        } else {
            bookStore.addBook(book)
        }

        dismiss()
    }
}

struct GenreButton: View {
    let genre: BookGenre
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? genre.color : AppTheme.cardBackground)
                        .frame(width: 52, height: 52)
                        .shadow(color: isSelected ? genre.color.opacity(0.4) : AppTheme.shadow.opacity(0.25), radius: isSelected ? 6 : 4, x: isSelected ? 0 : 2, y: isSelected ? 3 : 2)
                        .shadow(color: isSelected ? .clear : AppTheme.highlight.opacity(0.9), radius: 4, x: -2, y: -2)

                    Image(systemName: genre.icon)
                        .font(.title3)
                        .foregroundStyle(isSelected ? .white : genre.color)
                }
                .scaleEffect(isSelected ? 1.08 : 1.0)

                Text(genre.displayName)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? genre.color : AppTheme.textSecondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}

struct StatusButton: View {
    let status: ReadingStatus
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: status.icon)
                    .font(.subheadline)
                Text(status.shortName)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(isSelected ? .white : status.color)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                Group {
                    if isSelected {
                        status.color
                    } else {
                        AppTheme.cardBackground
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: isSelected ? status.color.opacity(0.35) : AppTheme.shadow.opacity(0.2), radius: isSelected ? 6 : 4, x: isSelected ? 0 : 2, y: isSelected ? 3 : 2)
            .shadow(color: isSelected ? .clear : AppTheme.highlight.opacity(0.9), radius: 4, x: -2, y: -2)
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

struct DateToggleRow: View {
    let title: String
    @Binding var isEnabled: Bool
    @Binding var date: Date

    var body: some View {
        NeomorphicCard(padding: 16, cornerRadius: 16) {
            VStack(spacing: 10) {
                HStack {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(AppTheme.textPrimary)

                    Spacer()

                    Toggle("", isOn: $isEnabled)
                        .tint(AppTheme.accent)
                }

                if isEnabled {
                    DatePicker(
                        "",
                        selection: $date,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .tint(AppTheme.accent)
                }
            }
        }
        .animation(.spring(response: 0.3), value: isEnabled)
    }
}

#Preview {
    AddBookView()
        .environmentObject(BookStore())
}

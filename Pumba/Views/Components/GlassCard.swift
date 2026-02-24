import SwiftUI

struct AppTheme {
    static let background = Color(hex: "220127")
    static let cardBackground = Color(hex: "2E0735")
    static let accent = Color(hex: "6C63FF")
    static let accentSecondary = Color(hex: "FF6584")
    static let textPrimary = Color(hex: "F2E8F5")
    static let textSecondary = Color(hex: "9A8B9E")
    static let success = Color(hex: "00B894")
    static let warning = Color(hex: "FDCB6E")
    static let shadow = Color(hex: "150019")
    static let highlight = Color(hex: "3D1045")
}

struct NeomorphicCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 20
    var cornerRadius: CGFloat = 24

    init(padding: CGFloat = 20, cornerRadius: CGFloat = 24, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        content
            .padding(padding)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: AppTheme.shadow.opacity(0.4), radius: 8, x: 6, y: 6)
            .shadow(color: AppTheme.highlight.opacity(0.9), radius: 8, x: -6, y: -6)
    }
}

struct NeomorphicInset<Content: View>: View {
    let content: Content
    var padding: CGFloat = 16
    var cornerRadius: CGFloat = 16

    init(padding: CGFloat = 16, cornerRadius: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(AppTheme.shadow.opacity(0.15), lineWidth: 1)
                            .blur(radius: 1)
                            .offset(x: 1, y: 1)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(AppTheme.highlight.opacity(0.8), lineWidth: 1)
                            .blur(radius: 1)
                            .offset(x: -1, y: -1)
                    )
            )
    }
}

struct NeomorphicTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            TextField(placeholder, text: $text)
                .font(.body)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.cardBackground)
                .shadow(color: AppTheme.shadow.opacity(0.25), radius: 3, x: 2, y: 2)
                .shadow(color: AppTheme.highlight.opacity(0.9), radius: 3, x: -2, y: -2)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppTheme.shadow.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

struct NeomorphicProgress: View {
    let progress: Double
    var height: CGFloat = 10
    var accentColor: Color = AppTheme.accent

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(AppTheme.cardBackground)
                    .shadow(color: AppTheme.shadow.opacity(0.25), radius: 2, x: 2, y: 2)
                    .shadow(color: AppTheme.highlight.opacity(0.9), radius: 2, x: -2, y: -2)

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [accentColor, accentColor.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, min(geometry.size.width * progress, geometry.size.width)))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
            }
        }
        .frame(height: height)
    }
}

struct NeomorphicCircularProgress: View {
    let progress: Double
    var lineWidth: CGFloat = 10
    var size: CGFloat = 100
    var accentColor: Color = AppTheme.accent

    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.cardBackground)
                .shadow(color: AppTheme.shadow.opacity(0.35), radius: 6, x: 4, y: 4)
                .shadow(color: AppTheme.highlight.opacity(0.9), radius: 6, x: -4, y: -4)

            Circle()
                .stroke(AppTheme.shadow.opacity(0.15), lineWidth: lineWidth)
                .padding(lineWidth / 2 + 6)

            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    LinearGradient(
                        colors: [accentColor, accentColor.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .padding(lineWidth / 2 + 6)
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progress)
        }
        .frame(width: size, height: size)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        NeomorphicCard(padding: 16, cornerRadius: 20) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)

                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(color)
                }

                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct RatingView: View {
    let rating: Int?
    var maxRating: Int = 5
    var size: CGFloat = 16
    var color: Color = AppTheme.warning

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= (rating ?? 0) ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index <= (rating ?? 0) ? color : AppTheme.shadow.opacity(0.4))
            }
        }
    }
}

struct InteractiveRatingView: View {
    @Binding var rating: Int?
    var maxRating: Int = 5
    var size: CGFloat = 32
    var color: Color = AppTheme.warning

    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= (rating ?? 0) ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index <= (rating ?? 0) ? color : AppTheme.shadow.opacity(0.4))
                    .scaleEffect(index <= (rating ?? 0) ? 1.15 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: rating)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            if rating == index {
                                rating = nil
                            } else {
                                rating = index
                            }
                        }
                    }
            }
        }
    }
}

struct StatusBadge: View {
    let status: ReadingStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption2)
            Text(status.shortName)
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(status.color.opacity(0.15))
        .foregroundStyle(status.color)
        .clipShape(Capsule())
    }
}

struct GenreBadge: View {
    let genre: BookGenre
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: genre.icon)
                .font(.caption)
            Text(genre.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Group {
                if isSelected {
                    genre.color
                } else {
                    AppTheme.cardBackground
                        .shadow(color: AppTheme.shadow.opacity(0.25), radius: 3, x: 2, y: 2)
                        .shadow(color: AppTheme.highlight.opacity(0.9), radius: 3, x: -2, y: -2)
                }
            }
        )
        .foregroundStyle(isSelected ? .white : genre.color)
        .clipShape(Capsule())
    }
}

struct BookCoverPlaceholder: View {
    let genre: BookGenre
    var size: CGSize = CGSize(width: 65, height: 95)

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    colors: [genre.color, genre.color.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size.width, height: size.height)
            .overlay(
                Image(systemName: genre.icon)
                    .font(.system(size: size.width * 0.35))
                    .foregroundStyle(.white.opacity(0.8))
            )
            .shadow(color: genre.color.opacity(0.35), radius: 8, y: 4)
    }
}

struct AnimatedBackground: View {
    var body: some View {
        AppTheme.background
            .ignoresSafeArea()
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

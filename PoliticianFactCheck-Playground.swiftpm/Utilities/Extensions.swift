import SwiftUI

// MARK: - Color Extensions

extension Color {
    static let lightGreen = Color(red: 0.6, green: 0.9, blue: 0.6)
    static let darkRed = Color(red: 0.6, green: 0, blue: 0)
    static let crimson = Color(red: 0.86, green: 0.08, blue: 0.24)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    func colorForRating(_ rating: String) -> Color {
        switch rating.lowercased() {
        case "green": return .green
        case "lightgreen": return .lightGreen
        case "yellow": return .yellow
        case "orange": return .orange
        case "red": return .red
        case "darkred": return .darkRed
        case "crimson": return .crimson
        case "blue": return .blue
        case "gray": return .gray
        default: return .gray
        }
    }
}

// MARK: - Date Extensions

extension Date {
    func formatted(style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        return formatter.string(from: self)
    }
}

// MARK: - String Extensions

extension String {
    func toDate(format: String = "yyyy-MM-dd") -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.date(from: self)
    }
}

// MARK: - View Extensions

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }

    func sectionHeaderStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.primary)
            .padding(.vertical, 8)
    }
}

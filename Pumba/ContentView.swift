import SwiftUI

struct ContentView: View {
    @StateObject private var bookStore = BookStore()

    var body: some View {
        MainTabView()
            .environmentObject(bookStore)
            .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}

import SwiftUI

@main
struct LiquidFoldersApp: App {
    @StateObject private var store = FolderStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
        }
    }
}

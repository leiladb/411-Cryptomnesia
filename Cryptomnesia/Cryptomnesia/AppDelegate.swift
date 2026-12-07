import SwiftUI

// SwiftUI app entry point, replaces the old AppDelegate + SceneDelegate.
@main
struct CryptomnesiaApp: App {

    // One shared copy of the app's data, created once at the top so every screen sees the same thing.
    @State private var store = MediaStore()

    var body: some Scene {
        WindowGroup {
            // NavigationStack is SwiftUI's version of UINavigationController.
            NavigationStack {
                HomeView()
            }
            // Hands the store to every screen so we don't pass it around manually.
            .environment(store)
        }
    }
}
//code assisted by claude.ai

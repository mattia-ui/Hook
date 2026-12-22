import SwiftUI
import SwiftData

@main
struct HookApp: App {
    init() {
        // SwiftUI non permette di colorare i titoli di navigazione: si passa da UIKit.
        let inchiostro = UIColor(named: "Inchiostro") ?? .label
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: inchiostro]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: inchiostro]
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Capo.self, Outfit.self])
    }
}

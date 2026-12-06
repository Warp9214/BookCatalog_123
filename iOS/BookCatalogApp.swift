import SwiftUI

@main
struct BookCatalogApp: App {
    @StateObject private var viewModel = CatalogComposition.makeViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}

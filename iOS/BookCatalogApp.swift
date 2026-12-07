import SwiftUI

@main
struct BookCatalogApp: App {
    @StateObject private var viewModel = CatalogComposition.makeViewModel()
    @StateObject private var router = CatalogRouter()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel, router: router)
        }
    }
}

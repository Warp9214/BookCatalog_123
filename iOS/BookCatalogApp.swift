import SwiftUI

@main
@MainActor
struct BookCatalogApp: App {
    @StateObject private var viewModel = CatalogComposition.makeViewModel()
    @StateObject private var router = CatalogRouter()

    @StateObject private var searchViewModel = CatalogComposition.makeSearchViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel, router: router, searchViewModel: searchViewModel)
        }
    }
}

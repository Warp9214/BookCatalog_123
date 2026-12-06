import BookCatalogCore

if CommandLine.arguments.contains("--practical-1") {
    print(CatalogDemo.run().consoleOutput)
} else {
    let viewModel = CatalogComposition.makeViewModel()
    print("=== Каталог книг: MVVM ===")
    print("Початкова кількість: \(viewModel.state.books.count)")
    if let book = viewModel.state.books.first(where: { $0.status == .planned }) {
        viewModel.changeStatus(id: book.id, to: .reading)
        print(viewModel.state.message ?? "")
    }
    for book in viewModel.state.visibleBooks {
        print("• \(book.title) — \(book.author), \(book.publicationDescription) [\(book.status.rawValue)]")
    }
    print("Усього книг: \(viewModel.state.books.count)")
}

import BookCatalogCore

if CommandLine.arguments.contains("--practical-1") {
    print(CatalogDemo.run().consoleOutput)
} else {
    let viewModel = CatalogComposition.makeViewModel()
    print("=== Каталог книг: MVVM ===")
    print("Початкова кількість: \(viewModel.state.books.count)")
    if viewModel.addBook(title: "Тигролови", author: "Іван Багряний", yearText: "1944") {
        print(viewModel.state.message ?? "")
        if let book = viewModel.state.books.last {
            viewModel.changeStatus(id: book.id, to: .reading)
        }
    }
    viewModel.filter(by: .reading)
    print("Фільтр: \(viewModel.state.filterTitle)")
    for book in viewModel.state.visibleBooks {
        print("• \(book.title) — \(book.author), \(book.publicationDescription) [\(book.status.rawValue)]")
    }
    viewModel.showAll()
    print("Усього книг: \(viewModel.state.books.count)")
}

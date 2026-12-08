import BookCatalogCore
import Foundation

@MainActor
func showSearchStates() async {
    let viewModel = BookSearchViewModel(
        live: OpenLibraryService(),
        empty: DemoBookSearchService(result: .empty, delayNanoseconds: 0),
        error: DemoBookSearchService(result: .error(.http(503)), delayNanoseconds: 0)
    )
    print("=== Контрольовані стани онлайн-пошуку ===")
    await viewModel.search(query: " ")
    if case .failure(let error) = viewModel.state {
        print("Порожній запит: \(error.localizedDescription)")
    }
    await viewModel.search(query: "The Hobbit", mode: .empty)
    if case .empty = viewModel.state {
        print("Порожня відповідь: книг не знайдено.")
    }
    await viewModel.search(query: "The Hobbit", mode: .error)
    if case .failure(let error) = viewModel.state {
        print("Контрольована помилка: \(error.localizedDescription)")
    }
    await viewModel.search(query: "The Hobbit", mode: .error)
    if case .failure(.http(503)) = viewModel.state {
        print("Повторення запиту: HTTP 503; це демонстраційний сервіс.")
    }
    viewModel.reset()
    print("Пошук скинуто: \(viewModel.state == .idle)")
}

if CommandLine.arguments.contains("--practical-4-live") {
    do {
        let books = try await OpenLibraryService().search(query: "The Hobbit")
        guard !books.isEmpty else {
            print("Open Library повернула порожній результат. Повторіть запит пізніше.")
            exit(1)
        }
        print("Open Library: отримано \(books.count) книг через справжній HTTP-запит.")
        for book in books {
            print("\(book.title) — \(book.authorDescription), \(book.yearDescription)")
        }
    } catch {
        print("Справжній запит не пройшов: \(error.localizedDescription)")
        exit(1)
    }
} else if CommandLine.arguments.contains("--practical-4") {
    await showSearchStates()
} else if CommandLine.arguments.contains("--practical-1") {
    print(CatalogDemo.run().consoleOutput)
} else if CommandLine.arguments.contains("--practical-3") {
    let viewModel = CatalogComposition.makeViewModel()
    let router = CatalogRouter()
    print("=== Каталог книг: навігація ===")
    if let book = viewModel.state.books.first(where: { $0.title == "Місто" }) {
        router.openBook(id: book.id)
        router.openBook(id: book.id)
        print("Відкрито: \(book.title). Маршрутів: \(router.path.count)")
        viewModel.changeStatus(id: book.id, to: .finished)
        router.goBack()
        if let updated = viewModel.state.books.first(where: { $0.id == book.id }) {
            print("Після повернення: \(updated.status.rawValue). Маршрутів: \(router.path.count)")
        }
        router.openBook(id: book.id)
        router.goBack()
        print("Повторне відкриття й повернення: \(router.path.isEmpty ? "успішно" : "незавершено")")
    }
    router.openAddBook()
    print("Форма відкрита: \(router.sheet == .addBook)")
    if viewModel.addBook(title: "Тигролови", author: "Іван Багряний", yearText: "1944") {
        viewModel.showAll()
        router.dismissSheet()
    }
    print("Після збереження: \(viewModel.state.books.count) книги. Форма закрита: \(router.sheet == nil)")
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

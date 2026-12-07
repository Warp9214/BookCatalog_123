import Foundation
#if canImport(Combine)
import Combine
#endif

public struct CatalogViewState {
    public let collectionName: String
    public let books: [Book]
    public let visibleBooks: [Book]
    public let filterTitle: String
    public let message: String?
}

public final class CatalogViewModel {
    private let repository: any BookRepository
    private var strategy: any BookFilteringStrategy

    #if canImport(Combine)
    @Published
    #endif
    public private(set) var state: CatalogViewState

    public init(repository: any BookRepository,
                strategy: any BookFilteringStrategy = AllBooksStrategy()) {
        self.repository = repository
        self.strategy = strategy
        let books = repository.fetchBooks()
        self.state = CatalogViewState(collectionName: repository.collectionName,
                                      books: books, visibleBooks: strategy.apply(to: books),
                                      filterTitle: strategy.title, message: nil)
    }

    @discardableResult
    public func addBook(title: String, author: String, yearText: String = "") -> Bool {
        do {
            let book = try BookBuilder()
                .withTitle(title)
                .withAuthor(author)
                .withYear(yearText)
                .build()
            let added = repository.insert(book)
            refresh(message: added ? "Книгу додано." : "Не вдалося додати книгу.")
            return added
        } catch {
            refresh(message: error.localizedDescription)
            return false
        }
    }

    @discardableResult
    public func changeStatus(id: UUID, to status: ReadingStatus) -> Bool {
        let updated = repository.updateStatus(id: id, status: status)
        refresh(message: updated ? "Статус оновлено." : "Книгу не знайдено.")
        return updated
    }

    public func showAll() {
        applyFilter(AllBooksStrategy())
    }

    public func filter(by status: ReadingStatus) {
        applyFilter(ReadingStatusStrategy(status: status))
    }

    public func applyFilter(_ strategy: any BookFilteringStrategy) {
        self.strategy = strategy
        refresh()
    }

    private func refresh(message: String? = nil) {
        let books = repository.fetchBooks()
        state = CatalogViewState(collectionName: repository.collectionName,
                                 books: books, visibleBooks: strategy.apply(to: books),
                                 filterTitle: strategy.title, message: message)
    }
}

#if canImport(Combine)
extension CatalogViewModel: ObservableObject {}
#endif

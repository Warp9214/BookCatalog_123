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

    #if canImport(Combine)
    @Published
    #endif
    public private(set) var state: CatalogViewState

    public init(repository: any BookRepository) {
        self.repository = repository
        let books = repository.fetchBooks()
        self.state = CatalogViewState(collectionName: repository.collectionName,
                                      books: books, visibleBooks: books,
                                      filterTitle: "Усі книги", message: nil)
    }

    @discardableResult
    public func changeStatus(id: UUID, to status: ReadingStatus) -> Bool {
        let updated = repository.updateStatus(id: id, status: status)
        refresh(message: updated ? "Статус оновлено." : "Книгу не знайдено.")
        return updated
    }

    private func refresh(message: String? = nil) {
        let books = repository.fetchBooks()
        state = CatalogViewState(collectionName: repository.collectionName,
                                 books: books, visibleBooks: books,
                                 filterTitle: "Усі книги", message: message)
    }
}

#if canImport(Combine)
extension CatalogViewModel: ObservableObject {}
#endif

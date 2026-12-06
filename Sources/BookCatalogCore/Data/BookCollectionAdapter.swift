import Foundation

public final class BookCollectionAdapter: BookRepository {
    private let catalog: any BookCataloging

    public init(catalog: any BookCataloging) {
        self.catalog = catalog
    }

    public var collectionName: String { catalog.name }
    public func fetchBooks() -> [Book] { catalog.books }

    @discardableResult
    public func insert(_ book: Book) -> Bool {
        catalog.add(book)
    }

    @discardableResult
    public func updateStatus(id: UUID, status: ReadingStatus) -> Bool {
        catalog.changeStatus(of: id, to: status)
    }
}

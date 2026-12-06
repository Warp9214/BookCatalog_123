import Foundation

public protocol BookReading: AnyObject {
    var collectionName: String { get }
    func fetchBooks() -> [Book]
}

public protocol BookWriting: AnyObject {
    @discardableResult func insert(_ book: Book) -> Bool
    @discardableResult func updateStatus(id: UUID, status: ReadingStatus) -> Bool
}

public protocol BookRepository: BookReading, BookWriting {}

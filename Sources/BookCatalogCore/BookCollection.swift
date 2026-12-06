import Foundation

public final class BookCollection {
    public let name: String
    public private(set) var books: [Book]

    public init(name: String) {
        self.name = name
        self.books = []
    }

    @discardableResult
    public func add(_ book: Book) -> Bool {
        guard !book.title.isEmpty, !book.author.isEmpty else {
            return false
        }
        guard !books.contains(where: { $0.id == book.id }) else {
            return false
        }

        books.append(book)
        return true
    }

}

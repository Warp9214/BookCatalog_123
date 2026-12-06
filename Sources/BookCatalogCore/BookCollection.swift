import Foundation

public final class BookCollection: BookCataloging {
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
        guard self.book(withID: book.id) == nil else {
            return false
        }

        books.append(book)
        return true
    }

    public func book(withID id: UUID) -> Book? {
        books.first { $0.id == id }
    }

    @discardableResult
    public func changeStatus(of id: UUID, to status: ReadingStatus) -> Bool {
        guard let index = books.firstIndex(where: { $0.id == id }) else {
            return false
        }

        books[index].changeStatus(to: status)
        return true
    }

    public func books(with status: ReadingStatus) -> [Book] {
        books.filter { $0.status == status }
    }
}

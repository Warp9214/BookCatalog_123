public protocol BookFilteringStrategy {
    var title: String { get }
    func apply(to books: [Book]) -> [Book]
}

public struct AllBooksStrategy: BookFilteringStrategy {
    public let title = "Усі книги"
    public init() {}
    public func apply(to books: [Book]) -> [Book] { books }
}

public struct ReadingStatusStrategy: BookFilteringStrategy {
    public let status: ReadingStatus
    public var title: String { status.rawValue }

    public init(status: ReadingStatus) { self.status = status }

    public func apply(to books: [Book]) -> [Book] {
        books.filter { $0.status == status }
    }
}

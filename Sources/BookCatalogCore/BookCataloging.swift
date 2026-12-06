import Foundation

public protocol BookCataloging: AnyObject {
    var name: String { get }
    var books: [Book] { get }

    @discardableResult
    func add(_ book: Book) -> Bool

    func book(withID id: UUID) -> Book?

    @discardableResult
    func changeStatus(of id: UUID, to status: ReadingStatus) -> Bool

    func books(with status: ReadingStatus) -> [Book]
}

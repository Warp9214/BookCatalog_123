import Foundation

public struct Book: Identifiable, Equatable {
    public let id: UUID
    public let title: String
    public let author: String
    public var publicationYear: Int?
    public private(set) var status: ReadingStatus

    public init(
        id: UUID = UUID(),
        title: String,
        author: String,
        publicationYear: Int? = nil,
        status: ReadingStatus = .planned
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.author = author.trimmingCharacters(in: .whitespacesAndNewlines)
        self.publicationYear = publicationYear
        self.status = status
    }

    public mutating func changeStatus(to newStatus: ReadingStatus) {
        status = newStatus
    }

    public var publicationDescription: String {
        if let year = publicationYear {
            return String(year)
        }
        return "рік не вказано"
    }
}

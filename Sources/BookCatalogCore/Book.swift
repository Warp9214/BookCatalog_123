import Foundation

public struct Book: Identifiable, Equatable {
    public let id: UUID
    public let title: String
    public let author: String
    public var publicationYear: Int?

    public init(
        id: UUID = UUID(),
        title: String,
        author: String,
        publicationYear: Int? = nil
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.author = author.trimmingCharacters(in: .whitespacesAndNewlines)
        self.publicationYear = publicationYear
    }

    public var publicationDescription: String {
        if let year = publicationYear {
            return String(year)
        }
        return "рік не вказано"
    }
}

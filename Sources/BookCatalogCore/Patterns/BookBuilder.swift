import Foundation

public enum BookBuildError: LocalizedError, Equatable {
    case missingTitle, missingAuthor, invalidYear

    public var errorDescription: String? {
        switch self {
        case .missingTitle: return "Вкажіть назву книги."
        case .missingAuthor: return "Вкажіть автора книги."
        case .invalidYear: return "Введіть коректний рік (1–9999)."
        }
    }
}

public struct BookBuilder {
    private var title = ""
    private var author = ""
    private var yearText = ""
    private var status: ReadingStatus = .planned

    public init() {}

    public func withTitle(_ value: String) -> Self {
        var copy = self; copy.title = value; return copy
    }

    public func withAuthor(_ value: String) -> Self {
        var copy = self; copy.author = value; return copy
    }

    public func withYear(_ value: String) -> Self {
        var copy = self; copy.yearText = value; return copy
    }

    public func withStatus(_ value: ReadingStatus) -> Self {
        var copy = self; copy.status = value; return copy
    }

    public func build() throws -> Book {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let author = author.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = yearText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw BookBuildError.missingTitle }
        guard !author.isEmpty else { throw BookBuildError.missingAuthor }
        let year: Int?
        if text.isEmpty {
            year = nil
        } else {
            guard let value = Int(text), (1...9999).contains(value) else {
                throw BookBuildError.invalidYear
            }
            year = value
        }
        return Book(title: title, author: author, publicationYear: year, status: status)
    }
}

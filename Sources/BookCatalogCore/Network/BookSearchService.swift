import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct RemoteBook: Decodable, Equatable, Identifiable {
    public let key: String
    public let title: String
    public let authors: [String]?
    public let firstPublicationYear: Int?
    public var id: String { key }
    public var authorDescription: String {
        guard let authors, !authors.isEmpty else { return "Автор невідомий" }
        return authors.joined(separator: ", ")
    }
    public var yearDescription: String {
        firstPublicationYear.map(String.init) ?? "рік не вказано"
    }
    private enum CodingKeys: String, CodingKey {
        case key, title
        case authors = "author_name"
        case firstPublicationYear = "first_publish_year"
    }
}

private struct SearchResponse: Decodable { let docs: [RemoteBook] }

public protocol BookSearchService {
    func search(query: String) async throws -> [RemoteBook]
}

public struct OpenLibraryService: BookSearchService {
    private let session: URLSession
    public init(session: URLSession = .shared) { self.session = session }

    public func search(query: String) async throws -> [RemoteBook] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw URLError(.badURL) }
        var components = URLComponents()
        components.scheme = "https"
        components.host = "openlibrary.org"
        components.path = "/search.json"
        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "fields", value: "key,title,author_name,first_publish_year"),
            URLQueryItem(name: "limit", value: "10")
        ]
        guard let url = components.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("BookCatalog/4.0 (https://github.com/Warp9214/BookCatalog_123)", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        try Task.checkCancellation()
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let books = try JSONDecoder().decode(SearchResponse.self, from: data).docs
        var seen = Set<String>()
        return books.filter { seen.insert($0.id).inserted }
    }
}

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

public enum BookSearchError: Error, Equatable, LocalizedError {
    case invalidQuery
    case transport
    case http(Int)
    case decoding

    public var errorDescription: String? {
        switch self {
        case .invalidQuery: return "Введіть назву книги."
        case .transport: return "Не вдалося з’єднатися із сервером. Перевірте інтернет та повторіть запит."
        case .http(let status): return "Сервер повернув помилку HTTP \(status). Повторіть запит пізніше."
        case .decoding: return "Не вдалося прочитати відповідь сервера. Повторіть запит."
        }
    }
}

public protocol BookSearchService {
    func search(query: String) async throws -> [RemoteBook]
}

public protocol HTTPTransport {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

public struct URLSessionTransport: HTTPTransport {
    private let session: URLSession
    public init(session: URLSession = .shared) { self.session = session }
    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}

public struct OpenLibraryService: BookSearchService {
    private let transport: any HTTPTransport
    public init(transport: any HTTPTransport = URLSessionTransport()) {
        self.transport = transport
    }

    public func search(query: String) async throws -> [RemoteBook] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw BookSearchError.invalidQuery }
        var components = URLComponents()
        components.scheme = "https"
        components.host = "openlibrary.org"
        components.path = "/search.json"
        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "fields", value: "key,title,author_name,first_publish_year"),
            URLQueryItem(name: "limit", value: "10")
        ]
        guard let url = components.url else { throw BookSearchError.invalidQuery }
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("BookCatalog/4.0 (https://github.com/Warp9214/BookCatalog_123)", forHTTPHeaderField: "User-Agent")
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            if Task.isCancelled { throw CancellationError() }
            throw BookSearchError.transport
        }
        try Task.checkCancellation()
        guard let http = response as? HTTPURLResponse else { throw BookSearchError.transport }
        guard (200...299).contains(http.statusCode) else { throw BookSearchError.http(http.statusCode) }
        do {
            let books = try JSONDecoder().decode(SearchResponse.self, from: data).docs
            var seen = Set<String>()
            return books.filter { seen.insert($0.id).inserted }
        } catch {
            throw BookSearchError.decoding
        }
    }
}

public struct DemoBookSearchService: BookSearchService {
    public enum Result { case empty, error(BookSearchError) }
    private let result: Result
    private let delay: UInt64
    public init(result: Result, delayNanoseconds: UInt64 = 1_500_000_000) {
        self.result = result
        self.delay = delayNanoseconds
    }
    public func search(query: String) async throws -> [RemoteBook] {
        try await Task.sleep(nanoseconds: delay)
        switch result {
        case .empty: return []
        case .error(let error): throw error
        }
    }
}

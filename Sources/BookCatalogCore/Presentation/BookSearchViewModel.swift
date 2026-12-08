import Foundation
#if canImport(Combine)
import Combine
#endif

public enum BookSearchMode: String, CaseIterable, Identifiable {
    case live = "Реальний API"
    case empty = "Порожня відповідь (демо)"
    case error = "Помилка (демо)"
    public var id: String { rawValue }
}

public enum BookSearchState: Equatable {
    case idle, loading, success([RemoteBook]), empty, failure(BookSearchError)
}

@MainActor
public final class BookSearchViewModel {
    private let services: [BookSearchMode: any BookSearchService]
    private var requestID = UUID()
    #if canImport(Combine)
    @Published
    #endif
    public private(set) var state: BookSearchState = .idle

    public init(live: any BookSearchService, empty: any BookSearchService, error: any BookSearchService) {
        services = [.live: live, .empty: empty, .error: error]
    }

    public func reset() {
        requestID = UUID()
        state = .idle
    }

    public func search(query: String, mode: BookSearchMode = .live) async {
        let id = UUID()
        requestID = id
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            state = .failure(.invalidQuery)
            return
        }
        guard let service = services[mode] else { return }
        state = .loading
        do {
            let books = try await service.search(query: query)
            guard requestID == id else { return }
            guard !Task.isCancelled else { state = .idle; return }
            state = books.isEmpty ? .empty : .success(books)
        } catch {
            guard requestID == id else { return }
            if Task.isCancelled || error is CancellationError {
                state = .idle
            } else {
                state = .failure(error as? BookSearchError ?? .transport)
            }
        }
    }
}

#if canImport(Combine)
extension BookSearchViewModel: ObservableObject {}
#endif

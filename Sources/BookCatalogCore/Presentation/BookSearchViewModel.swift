import Foundation
#if canImport(Combine)
import Combine
#endif

public enum BookSearchState: Equatable {
    case idle, loading, success([RemoteBook]), empty, failure(String)
}

@MainActor
public final class BookSearchViewModel {
    private let service: any BookSearchService
    private var requestID = UUID()
    #if canImport(Combine)
    @Published
    #endif
    public private(set) var state: BookSearchState = .idle

    public init(service: any BookSearchService) { self.service = service }

    public func reset() {
        requestID = UUID()
        state = .idle
    }

    public func search(query: String) async {
        let id = UUID()
        requestID = id
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            state = .failure("Введіть назву книги.")
            return
        }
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
                state = .failure("Не вдалося завантажити книги. Перевірте інтернет і спробуйте ще раз.")
            }
        }
    }
}

#if canImport(Combine)
extension BookSearchViewModel: ObservableObject {}
#endif

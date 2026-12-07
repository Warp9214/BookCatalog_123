import Foundation
#if canImport(Combine)
import Combine
#endif

public enum CatalogRoute: Hashable {
    case bookDetails(UUID)
}

public enum CatalogSheet: String, Identifiable {
    case addBook
    public var id: String { rawValue }
}

public final class CatalogRouter {
    #if canImport(Combine)
    @Published
    #endif
    public var path: [CatalogRoute] = []

    #if canImport(Combine)
    @Published
    #endif
    public var sheet: CatalogSheet?

    public init() {}

    public func openBook(id: UUID) {
        let route = CatalogRoute.bookDetails(id)
        guard path.last != route else { return }
        path.append(route)
    }

    public func goBack() {
        if !path.isEmpty { path.removeLast() }
    }

    public func openAddBook() { sheet = .addBook }
    public func dismissSheet() { sheet = nil }
}

#if canImport(Combine)
extension CatalogRouter: ObservableObject {}
#endif

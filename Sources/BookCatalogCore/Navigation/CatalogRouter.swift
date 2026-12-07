import Foundation
#if canImport(Combine)
import Combine
#endif

public enum CatalogRoute: Hashable {
    case bookDetails(UUID)
}

public final class CatalogRouter {
    #if canImport(Combine)
    @Published
    #endif
    public var path: [CatalogRoute] = []

    public init() {}

    public func openBook(id: UUID) {
        let route = CatalogRoute.bookDetails(id)
        guard path.last != route else { return }
        path.append(route)
    }

    public func goBack() {
        if !path.isEmpty { path.removeLast() }
    }

}

#if canImport(Combine)
extension CatalogRouter: ObservableObject {}
#endif

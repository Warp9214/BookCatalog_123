public enum CatalogComposition {
    public static func makeViewModel() -> CatalogViewModel {
        let seed = CatalogDemo.run()
        let collection = BookCollection(name: seed.collectionName)
        for book in seed.books {
            collection.add(book)
        }
        let repository = BookCollectionAdapter(catalog: collection)
        return CatalogViewModel(repository: repository)
    }
    @MainActor
    public static func makeSearchViewModel() -> BookSearchViewModel {
        BookSearchViewModel(live: OpenLibraryService(),
                            empty: DemoBookSearchService(result: .empty),
                            error: DemoBookSearchService(result: .error(.http(503))))
    }
}

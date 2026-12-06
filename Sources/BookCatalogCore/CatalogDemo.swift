public struct CatalogDemoResult {
    public let collectionName: String
    public let books: [Book]
    public let consoleOutput: String
}

public enum CatalogDemo {
    public static func run() -> CatalogDemoResult {
        let catalog = BookCollection(name: "Моя книжкова полиця")

        let kobzar = Book(
            title: "Кобзар",
            author: "Тарас Шевченко",
            publicationYear: 1840
        )

        var city = Book(title: "Місто", author: "Валер’ян Підмогильний")
        city.publicationYear = 1928

        catalog.add(kobzar)
        catalog.add(city)

        var lines = ["=== Каталог книг ===", "Колекція: \(catalog.name)"]
        lines.append("Додано книг: \(catalog.books.count)")

        lines.append("")
        lines.append("Усі книги:")
        for book in catalog.books {
            lines.append(
                "• \(book.title) — \(book.author), \(book.publicationDescription)"
            )
        }

        lines.append("")
        lines.append("Усього: \(catalog.books.count).")

        return CatalogDemoResult(
            collectionName: catalog.name,
            books: catalog.books,
            consoleOutput: lines.joined(separator: "\n")
        )
    }
}

public struct CatalogDemoResult {
    public let collectionName: String
    public let books: [Book]
    public let plannedBooks: [Book]
    public let consoleOutput: String
}

public enum CatalogDemo {
    public static func run() -> CatalogDemoResult {
        let collection = BookCollection(name: "Моя книжкова полиця")
        let catalog: any BookCataloging = collection

        let kobzar = Book(
            title: "Кобзар",
            author: "Тарас Шевченко",
            publicationYear: 1840
        )

        var city = Book(title: "Місто", author: "Валер’ян Підмогильний")
        city.publicationYear = 1928

        let forestSong = Book(title: "Лісова пісня", author: "Леся Українка")

        catalog.add(kobzar)
        catalog.add(city)
        catalog.add(forestSong)

        var lines = ["=== Каталог книг ===", "Колекція: \(catalog.name)"]
        lines.append("Додано книг: \(catalog.books.count)")

        if catalog.changeStatus(of: kobzar.id, to: .finished) {
            lines.append("Позначено прочитаною: \(kobzar.title)")
        }

        if let selectedBook = catalog.book(withID: kobzar.id) {
            lines.append("Статус «\(selectedBook.title)»: \(selectedBook.status.rawValue)")
        }

        lines.append("")
        lines.append("Усі книги:")
        for book in catalog.books {
            lines.append(
                "• \(book.title) — \(book.author), \(book.publicationDescription) [\(book.status.rawValue)]"
            )
        }

        let plannedBooks = catalog.books(with: .planned)
        lines.append("")
        lines.append("Хочу прочитати (\(plannedBooks.count)):")
        for book in plannedBooks {
            lines.append("• \(book.title)")
        }

        let finishedCount = catalog.books(with: .finished).count
        lines.append("")
        lines.append("Усього: \(catalog.books.count). Прочитано: \(finishedCount). Хочу прочитати: \(plannedBooks.count).")

        return CatalogDemoResult(
            collectionName: catalog.name,
            books: catalog.books,
            plannedBooks: plannedBooks,
            consoleOutput: lines.joined(separator: "\n")
        )
    }
}

import SwiftUI

struct ContentView: View {
    @State private var result = CatalogDemo.run()

    var body: some View {
        NavigationStack {
            List {
                Section(result.collectionName) {
                    ForEach(result.books) { book in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: book.status == .finished ? "checkmark.circle.fill" : "book")
                                .foregroundStyle(book.status == .finished ? Color.green : Color.blue)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(book.title)
                                    .font(.headline)
                                Text(book.author)
                                Text(book.publicationDescription)
                                    .font(.caption)
                                Text(book.status.rawValue)
                                    .font(.caption)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Хочу прочитати: \(result.plannedBooks.count)") {
                    ForEach(result.plannedBooks) { book in
                        Text(book.title)
                    }
                }

                Section("Результат сценарію") {
                    Text("Усього: \(result.books.count). Прочитано: \(result.books.filter { $0.status == .finished }.count).")
                    Button("Повторити сценарій") {
                        result = CatalogDemo.run()
                        print(result.consoleOutput)
                    }
                }
            }
            .navigationTitle("Каталог книг")
        }
        .onAppear {
            print(result.consoleOutput)
        }
    }
}

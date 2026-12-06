import SwiftUI

struct ContentView: View {
    @State private var result = CatalogDemo.run()

    var body: some View {
        NavigationStack {
            List {
                Section(result.collectionName) {
                    ForEach(result.books) { book in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "book")
                                .foregroundStyle(Color.blue)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(book.title)
                                    .font(.headline)
                                Text(book.author)
                                Text(book.publicationDescription)
                                    .font(.caption)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Результат сценарію") {
                    Text("Усього: \(result.books.count).")
                }
            }
            .navigationTitle("Каталог книг")
        }
        .onAppear {
            print(result.consoleOutput)
        }
    }
}

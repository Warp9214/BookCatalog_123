import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: CatalogViewModel

    var body: some View {
        NavigationStack {
            List {
                Section(viewModel.state.collectionName) {
                    Text("Усього книг: \(viewModel.state.books.count)")
                }

                Section("Книги") {
                    ForEach(viewModel.state.visibleBooks) { book in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.title).font(.headline)
                            Text(book.author).foregroundStyle(.secondary)
                            Text(book.publicationDescription).font(.caption)
                            Menu {
                                ForEach(ReadingStatus.allCases, id: \.self) { status in
                                    Button(status.rawValue) {
                                        viewModel.changeStatus(id: book.id, to: status)
                                    }
                                }
                            } label: {
                                Label(book.status.rawValue, systemImage: book.status == .finished ? "checkmark.circle.fill" : "book")
                                    .font(.subheadline)
                            }
                            .accessibilityLabel("Статус книги \(book.title): \(book.status.rawValue)")
                        }
                        .padding(.vertical, 4)
                    }
                }

                if let message = viewModel.state.message {
                    Section("Результат дії") {
                        Text(message)
                    }
                }
            }
            .navigationTitle("Каталог книг")
        }
    }
}

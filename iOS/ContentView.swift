import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: CatalogViewModel
    @State private var title = ""
    @State private var author = ""
    @State private var year = ""

    var body: some View {
        NavigationStack {
            List {
                Section(viewModel.state.collectionName) {
                    Text("Усього книг: \(viewModel.state.books.count)")
                    Menu {
                        Button("Усі книги") { viewModel.showAll() }
                        ForEach(ReadingStatus.allCases, id: \.self) { status in
                            Button(status.rawValue) { viewModel.filter(by: status) }
                        }
                    } label: {
                        Label(viewModel.state.filterTitle, systemImage: "line.3.horizontal.decrease.circle")
                    }
                }

                Section("Книги (\(viewModel.state.visibleBooks.count))") {
                    if viewModel.state.visibleBooks.isEmpty {
                        Text("За цим фільтром книг немає.")
                            .foregroundStyle(.secondary)
                    }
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

                Section("Додати книгу") {
                    TextField("Назва", text: $title)
                    TextField("Автор", text: $author)
                    TextField("Рік (необов’язково)", text: $year)
                        .keyboardType(.numberPad)
                    Button("Додати") {
                        if viewModel.addBook(title: title, author: author, yearText: year) {
                            title = ""
                            author = ""
                            year = ""
                        }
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

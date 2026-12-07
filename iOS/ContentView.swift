import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: CatalogViewModel
    @ObservedObject var router: CatalogRouter
    @State private var title = ""
    @State private var author = ""
    @State private var year = ""

    var body: some View {
        NavigationStack(path: $router.path) {
            List {
                Section(viewModel.state.collectionName) {
                    Text("Усього книг: \(viewModel.state.books.count)")
                        .accessibilityIdentifier("bookCount")
                    Menu {
                        Button("Усі книги") { viewModel.showAll() }
                        ForEach(ReadingStatus.allCases, id: \.self) { status in
                            Button(status.rawValue) { viewModel.filter(by: status) }
                        }
                    } label: {
                        Label(viewModel.state.filterTitle, systemImage: "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityIdentifier("filterMenu")
                }

                Section("Книги (\(viewModel.state.visibleBooks.count))") {
                    if viewModel.state.visibleBooks.isEmpty {
                        Text("За цим фільтром книг немає.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(viewModel.state.visibleBooks) { book in
                        Button {
                            router.openBook(id: book.id)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: book.status == .finished ? "checkmark.circle.fill" : "book")
                                    .foregroundStyle(book.status == .finished ? Color.green : Color.accentColor)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(book.title).font(.headline).foregroundStyle(.primary)
                                    Text(book.author).foregroundStyle(.secondary)
                                    Text(book.publicationDescription).font(.caption).foregroundStyle(.secondary)
                                    Text(book.status.rawValue).font(.subheadline).foregroundStyle(.primary)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: "chevron.right")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        .accessibilityLabel("\(book.title), \(book.author), \(book.status.rawValue)")
                        .accessibilityIdentifier("bookRow-\(book.title)")
                    }
                }

                Section("Додати книгу") {
                    TextField("Назва", text: $title)
                    TextField("Автор", text: $author)
                    TextField("Рік (необов’язково)", text: $year)
                        .keyboardType(.numberPad)
                    Button("Додати") {
                        if viewModel.addBook(title: title, author: author, yearText: year) {
                            viewModel.showAll()
                            title = ""
                            author = ""
                            year = ""
                        }
                    }
                }

                if let message = viewModel.state.message {
                    Section("Результат дії") { Text(message) }
                }
            }
            .navigationTitle("Каталог книг")
            .navigationDestination(for: CatalogRoute.self) { route in
                switch route {
                case .bookDetails(let id):
                    BookDetailView(bookID: id, viewModel: viewModel)
                }
            }
        }
    }
}

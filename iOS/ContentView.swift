import SwiftUI

@MainActor
struct ContentView: View {
    @ObservedObject var viewModel: CatalogViewModel
    @ObservedObject var router: CatalogRouter

    @ObservedObject var searchViewModel: BookSearchViewModel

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

                if let message = viewModel.state.message {
                    Section("Результат дії") { Text(message) }
                }
            }
            .navigationTitle("Каталог книг")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { router.openOnlineSearch() } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .accessibilityLabel("Пошук книг онлайн")
                    .accessibilityIdentifier("openOnlineSearch")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { router.openAddBook() } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Додати книгу")
                    .accessibilityIdentifier("addBook")
                }
            }
            .navigationDestination(for: CatalogRoute.self) { route in
                switch route {
                case .bookDetails(let id):
                    BookDetailView(bookID: id, viewModel: viewModel)
                case .onlineSearch:
                    BookSearchView(viewModel: searchViewModel)
                }
            }
            .sheet(item: $router.sheet) { sheet in
                switch sheet {
                case .addBook:
                    AddBookView(viewModel: viewModel, router: router)
                }
            }
        }
    }
}

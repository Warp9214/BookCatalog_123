import SwiftUI

@MainActor
struct BookSearchView: View {
    @ObservedObject var viewModel: BookSearchViewModel
    @State private var query = "The Hobbit"
    @State private var request: SearchRequest?
    @FocusState private var focused: Bool

    private struct SearchRequest: Equatable {
        let id = UUID()
        let query: String
    }

    var body: some View {
        List {
            Section("Пошук у Open Library") {
                TextField("Назва книги", text: $query)
                    .focused($focused)
                    .submitLabel(.search)
                    .onSubmit { startSearch() }
                    .disabled(viewModel.state == .loading)
                Button("Знайти книги", action: startSearch)
                    .disabled(viewModel.state == .loading || query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Section("Результат") {
                switch viewModel.state {
                case .idle: Text("Введіть назву та натисніть «Знайти книги».")
                case .loading: ProgressView("Завантаження…")
                case .empty: Text("Книг не знайдено.")
                case .success(let books):
                    Text("Знайдено книг: \(books.count)").font(.headline)
                    ForEach(books) { book in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.title).font(.headline)
                            Text(book.authorDescription).foregroundStyle(.secondary)
                            Text(book.yearDescription).font(.caption)
                        }
                    }
                case .failure(let message): Text(message).foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Пошук книг онлайн")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: request) {
            guard let request else { return }
            await viewModel.search(query: request.query)
        }
        .onDisappear { viewModel.reset(); request = nil }
    }

    private func startSearch() {
        guard viewModel.state != .loading else { return }
        focused = false
        request = SearchRequest(query: query)
    }
}

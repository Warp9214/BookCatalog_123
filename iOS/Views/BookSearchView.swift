import SwiftUI

@MainActor
struct BookSearchView: View {
    @ObservedObject var viewModel: BookSearchViewModel
    @State private var query = "The Hobbit"
    @State private var mode = BookSearchMode.live
    @State private var request: SearchRequest?
    @FocusState private var focused: Bool

    private struct SearchRequest: Equatable {
        let id = UUID()
        let query: String
        let mode: BookSearchMode
    }

    private var isLoading: Bool { viewModel.state == .loading }

    var body: some View {
        List {
            Section("Пошук у Open Library") {
                TextField("Назва книги", text: $query)
                    .focused($focused)
                    .submitLabel(.search)
                    .onSubmit { startSearch() }
                    .accessibilityIdentifier("remoteQuery")
                    .disabled(isLoading)
                Button("Знайти книги", action: startSearch)
                    .disabled(isLoading || query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("remoteSearch")
            }
            Section("Джерело даних") {
                Menu {
                    ForEach(BookSearchMode.allCases) { item in
                        Button(item.rawValue) {
                            mode = item
                            viewModel.reset()
                        }
                    }
                } label: {
                    Label(mode.rawValue, systemImage: "server.rack")
                }
                .disabled(isLoading)
                .accessibilityIdentifier("remoteMode")
                Text("Деморежими показують контрольовану порожню відповідь або помилку. Для пошуку оберіть «Реальний API».")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Результат") {
                switch viewModel.state {
                case .idle:
                    Text("Введіть назву та натисніть «Знайти книги».")
                        .foregroundStyle(.secondary)
                case .loading:
                    ProgressView("Завантаження…")
                        .accessibilityIdentifier("remoteLoading")
                case .empty:
                    Text("Книг не знайдено.")
                        .accessibilityIdentifier("remoteEmpty")
                case .success(let books):
                    Text("Знайдено книг: \(books.count)")
                        .font(.headline).accessibilityIdentifier("remoteSuccess")
                    ForEach(books) { book in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.title).font(.headline)
                            Text(book.authorDescription).foregroundStyle(.secondary)
                            Text(book.yearDescription).font(.caption)
                        }
                        .padding(.vertical, 4)
                    }
                case .failure(let error):
                    Text(error.localizedDescription)
                        .foregroundStyle(.red).accessibilityIdentifier("remoteError")
                    Button("Повторити запит", action: retry)
                        .accessibilityIdentifier("remoteRetry")
                }
            }
        }
        .navigationTitle("Пошук книг онлайн")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: request) {
            guard let request else { return }
            await viewModel.search(query: request.query, mode: request.mode)
        }
        .onDisappear { viewModel.reset(); request = nil }
    }

    private func startSearch() {
        guard !isLoading else { return }
        focused = false
        request = SearchRequest(query: query, mode: mode)
    }

    private func retry() {
        guard let previous = request else { return }
        focused = false
        request = SearchRequest(query: previous.query, mode: previous.mode)
    }
}

import SwiftUI

struct AddBookView: View {
    @ObservedObject var viewModel: CatalogViewModel
    @ObservedObject var router: CatalogRouter
    @State private var title = ""
    @State private var author = ""
    @State private var year = ""
    @State private var errorMessage: String?
    @FocusState private var focusedField: Field?
    private enum Field: Hashable { case title, author, year }

    var body: some View {
        NavigationStack {
            Form {
                Section("Дані книги") {
                    TextField("Назва", text: $title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .author }
                        .accessibilityIdentifier("titleField")
                    TextField("Автор", text: $author)
                        .focused($focusedField, equals: .author)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .year }
                        .accessibilityIdentifier("authorField")
                    TextField("Рік (необов’язково)", text: $year)
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .year)
                        .accessibilityIdentifier("yearField")
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                            .accessibilityIdentifier("formError")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Нова книга")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { router.dismissSheet() }
                        .accessibilityIdentifier("cancelBook")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") { save() }
                        .accessibilityIdentifier("saveBook")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { focusedField = nil }
                        .accessibilityIdentifier("dismissKeyboard")
                }
            }
        }
    }

    private func save() {
        focusedField = nil
        if viewModel.addBook(title: title, author: author, yearText: year) {
            viewModel.showAll()
            router.dismissSheet()
        } else {
            errorMessage = viewModel.state.message
        }
    }
}

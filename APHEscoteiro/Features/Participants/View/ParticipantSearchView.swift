import SwiftUI

struct ParticipantSearchView: View {
    @State var viewController: ParticipantSearchViewController
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            searchBar
            results
        }
        .screenBackground()
        .aphNavigationBar("Buscar participante")
    }

    private var searchBar: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass").foregroundStyle(AppColor.textSecondary)
            TextField("Nome ou número de registro", text: $viewController.query)
                .focused($isFieldFocused)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit { viewController.submit() }
                .foregroundStyle(AppColor.textPrimary)
            if !viewController.query.isEmpty {
                Button {
                    viewController.clear()
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AppColor.textSecondary)
                }
                .accessibilityLabel("Limpar busca")
            }
        }
        .padding(.horizontal, Spacing.md)
        .frame(height: 50)
        .background(.white, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .padding(.horizontal, Spacing.lg)
        .padding(.bottom, Spacing.md)
        .padding(.top, Spacing.xs)
        .background(AppColor.navy)
        .onChange(of: viewController.query) { viewController.queryDidChange() }
    }

    @ViewBuilder
    private var results: some View {
        switch viewController.state {
        case .hint:
            MessageStateView(icon: "person.text.rectangle",
                             title: "Encontre um jovem rapidamente",
                             message: "Digite pelo menos \(ParticipantSearch.minimumQueryLength) letras do nome ou números do registro escoteiro.")
                .onTapGesture { isFieldFocused = true }
        case .loading:
            LoadingStateView(message: "Buscando…")
        case let .empty(title, message):
            MessageStateView(icon: "magnifyingglass", title: title, message: message)
        case .failed(let error):
            MessageStateView(error: error) { viewController.submit() }
        case let .results(header, rows):
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(header)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColor.textSecondary)
                        .padding(.bottom, Spacing.xs)
                    ForEach(rows) { row in
                        NavigationLink(value: AppRoute.participant(registrationNumber: row.id)) {
                            ParticipantRow(viewModel: row)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(Spacing.lg)
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }
}

#Preview {
    NavigationStack { ParticipantsRouter.makeSearch(container: .preview).withAppRoutes() }
        .environment(DependencyContainer.preview)
        .environment(AppCoordinator())
}

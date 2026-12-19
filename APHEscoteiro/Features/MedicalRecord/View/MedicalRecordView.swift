import SwiftUI

struct MedicalRecordView: View {
    @State var viewController: MedicalRecordViewController
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch viewController.state {
            case .idle, .loading:
                LoadingStateView(message: "Consultando a ficha no PAXTU…")
            case .failed(let error):
                MessageStateView(error: error) { viewController.load() }
            case .loaded(let content):
                loaded(content)
            }
        }
        .screenBackground()
        .aphNavigationBar("Ficha médica")
        // Esconde a ficha no seletor de apps e quando o aparelho é bloqueado.
        .overlay {
            if scenePhase != .active {
                ZStack {
                    AppColor.navy.ignoresSafeArea()
                    Image(systemName: "lock.fill").font(.largeTitle).foregroundStyle(.white)
                }
            }
        }
        .onAppear { viewController.onAppear() }
        .onDisappear { viewController.onDisappear() }
    }

    private func loaded(_ content: MedicalRecordScene.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewController.participantName)
                        .font(AppFont.screenTitle)
                        .foregroundStyle(AppColor.textPrimary)
                    Text(content.sourceText)
                        .font(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }

                if content.hasAllergies {
                    AlertBanner(title: "Alergias", message: content.allergies.joined(separator: ", "),
                                icon: "allergens")
                }

                HStack(spacing: Spacing.md) {
                    KeyFact(icon: "drop.fill", label: "Tipo sanguíneo", value: content.bloodType)
                    KeyFact(icon: "creditcard.fill", label: "Plano de saúde", value: content.healthInsurance)
                }

                RecordSection(title: "Alergias", icon: "allergens") {
                    TagList(items: content.allergies, tone: .alert)
                }
                RecordSection(title: "Condições de saúde", icon: "stethoscope") {
                    TagList(items: content.conditions, tone: .warning)
                }
                RecordSection(title: "Medicamentos em uso", icon: "pills.fill") {
                    if content.medications.isEmpty {
                        Text("Nenhum informado").font(.subheadline).foregroundStyle(AppColor.textSecondary)
                    } else {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            ForEach(content.medications) { medication in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(medication.name).font(.subheadline.weight(.semibold))
                                    if let detail = medication.detail {
                                        Text(detail).font(.caption).foregroundStyle(AppColor.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                }
                RecordSection(title: "Restrições alimentares", icon: "fork.knife") {
                    TagList(items: content.dietaryRestrictions, tone: .info)
                }
                RecordSection(title: "Contatos de emergência", icon: "phone.fill") {
                    VStack(spacing: Spacing.sm) {
                        ForEach(content.contacts) { contact in
                            ContactRow(contact: contact)
                        }
                        if content.contacts.isEmpty {
                            Text("Nenhum informado").font(.subheadline).foregroundStyle(AppColor.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                if let notes = content.notes {
                    RecordSection(title: "Observações", icon: "note.text") {
                        Text(notes).font(.subheadline).foregroundStyle(AppColor.textPrimary)
                    }
                }

                Label("Informação confidencial. Use apenas para o atendimento.", systemImage: "lock.shield")
                    .font(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Spacing.sm)
            }
            .padding(Spacing.lg)
        }
        .refreshable { viewController.load() }
    }
}

private struct KeyFact: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(label, systemImage: icon)
                .font(.caption)
                .foregroundStyle(AppColor.textSecondary)
            Text(value)
                .font(.headline)
                .foregroundStyle(AppColor.navy)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .cardStyle(padding: Spacing.md)
        .accessibilityElement(children: .combine)
    }
}

private struct RecordSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Label(title, systemImage: icon)
                .font(AppFont.sectionTitle)
                .foregroundStyle(AppColor.textPrimary)
            content
        }
        .cardStyle()
    }
}

private struct ContactRow: View {
    let contact: MedicalRecordScene.ContactItem

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.textPrimary)
                Text("\(contact.relationship) • \(contact.phone)").font(.caption).foregroundStyle(AppColor.textSecondary)
            }
            Spacer()
            if let url = contact.phoneURL {
                Link(destination: url) {
                    Image(systemName: "phone.fill")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(AppColor.success, in: Circle())
                }
                .accessibilityLabel("Ligar para \(contact.name)")
            }
        }
    }
}

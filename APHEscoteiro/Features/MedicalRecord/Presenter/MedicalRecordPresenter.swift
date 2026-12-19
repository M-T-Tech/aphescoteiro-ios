import Foundation

@MainActor
protocol MedicalRecordPresentationLogic: AnyObject {
    func presentLoad(response: MedicalRecordScene.Load.Response)
}

@MainActor
final class MedicalRecordPresenter: MedicalRecordPresentationLogic {
    weak var viewController: MedicalRecordDisplayLogic?

    func presentLoad(response: MedicalRecordScene.Load.Response) {
        switch response {
        case .success(let record):
            let updated = record.updatedAt.map { " • atualizada em \(DateText.date($0))" } ?? ""
            let content = MedicalRecordScene.Content(
                sourceText: "Fonte: \(record.source)\(updated)",
                bloodType: record.bloodType ?? "Não informado",
                allergies: record.allergies,
                conditions: record.conditions,
                medications: record.medications.map {
                    MedicalRecordScene.MedicationItem(
                        name: $0.name,
                        detail: [$0.dosage, $0.schedule].compactMap { $0 }.joined(separator: " • ").nilIfBlank)
                },
                dietaryRestrictions: record.dietaryRestrictions,
                contacts: record.emergencyContacts.map {
                    MedicalRecordScene.ContactItem(name: $0.name, relationship: $0.relationship, phone: $0.phone,
                                                   phoneURL: Self.phoneURL($0.phone))
                },
                healthInsurance: record.healthInsurance ?? "Não informado",
                notes: record.notes?.nilIfBlank,
                hasAllergies: !record.allergies.isEmpty
            )
            viewController?.displayLoad(viewModel: .init(state: .loaded(content)))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }

    static func phoneURL(_ phone: String) -> URL? {
        let digits = phone.filter(\.isNumber)
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }
}

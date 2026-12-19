import Foundation

/// Namespace da cena (o modelo de domínio se chama `MedicalRecord`).
enum MedicalRecordScene {
    enum Load {
        struct Request {
            let registrationNumber: String
        }

        enum Response {
            case success(MedicalRecord)
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let sourceText: String
        let bloodType: String
        let allergies: [String]
        let conditions: [String]
        let medications: [MedicationItem]
        let dietaryRestrictions: [String]
        let contacts: [ContactItem]
        let healthInsurance: String
        let notes: String?
        let hasAllergies: Bool
    }

    struct MedicationItem: Identifiable {
        let id = UUID()
        let name: String
        let detail: String?
    }

    struct ContactItem: Identifiable {
        let id = UUID()
        let name: String
        let relationship: String
        let phone: String
        let phoneURL: URL?
    }
}

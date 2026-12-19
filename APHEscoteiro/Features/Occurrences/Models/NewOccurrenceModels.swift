import Foundation

// MARK: - Formulário (também é o rascunho local cifrado)

struct OccurrenceForm: Codable, Equatable {
    var idempotencyKey = UUID()
    var step = NewOccurrence.Step.identification
    var participant: Participant?
    var activityID: UUID?
    var activityName: String?
    var occurredAt = Date()
    var type: OccurrenceType?
    var chiefComplaint = ""
    var initialDescription = ""
    var procedures: [String] = []
    var vitalSigns: [VitalSignsInput] = []
    var interventions = ""
    var referralType = ReferralType.returnToActivity
    var referralDestination = ""
    var referralNotes = ""
    var finalNotes = ""
    var lastSavedAt: Date?

    /// Há algo preenchido que valha guardar como rascunho?
    var hasContent: Bool {
        participant != nil || type != nil || !chiefComplaint.trimmed.isEmpty
            || !initialDescription.trimmed.isEmpty || !procedures.isEmpty || !interventions.trimmed.isEmpty
    }
}

/// Sinais vitais como digitados (texto); a conversão e a validação ficam no Interactor.
struct VitalSignsInput: Codable, Equatable, Identifiable {
    var id = UUID()
    var measuredAt = Date()
    var heartRate = ""
    var respiratoryRate = ""
    var systolic = ""
    var diastolic = ""
    var temperature = ""
    var oxygenSaturation = ""
    var glucose = ""

    var isEmpty: Bool {
        [heartRate, respiratoryRate, systolic, diastolic, temperature, oxygenSaturation, glucose]
            .allSatisfy { $0.trimmed.isEmpty }
    }
}

// MARK: - Cena

enum NewOccurrence {
    enum Step: Int, Codable, CaseIterable {
        case identification = 1
        case care = 2
        case review = 3
    }

    enum Field: Hashable {
        case participant, activity, type, chiefComplaint, care, referralDestination
        case vitalSigns(UUID)
    }

    /// Sugestões de procedimentos. Decisão em aberto: lista fixa ou texto livre —
    /// a tela aceita os dois (sugestões + "Outro procedimento").
    static let procedureSuggestions = [
        "Avaliação primária (XABCDE)",
        "Controle de sangramento",
        "Limpeza de ferimento",
        "Curativo",
        "Imobilização",
        "Crioterapia (gelo)",
        "Repouso e observação",
        "Hidratação oral",
        "Medicação da ficha médica",
        "Posição de recuperação",
        "Oxigenoterapia",
        "RCP",
    ]

    enum Load {
        struct Request {
            let participant: Participant?
            let activityID: UUID?
        }

        struct Response {
            let form: OccurrenceForm
            let activities: [Activity]
            let restoredDraft: Bool
            let activitiesError: Error?
        }

        struct ViewModel {
            let form: OccurrenceForm
            let activityOptions: [ActivityOption]
            let notice: String?
            let activitiesError: String?
        }
    }

    struct ActivityOption: Identifiable, Hashable {
        let id: UUID
        let name: String
        let detail: String
    }

    enum SearchParticipant {
        struct Request {
            let query: String
        }

        enum Response {
            case tooShort
            case results(query: String, [Participant])
            case failure(query: String, Error)
        }

        struct ViewModel {
            let query: String?
            let participants: [Participant]
            let rows: [ParticipantRowViewModel]
            let message: String?
        }
    }

    enum Validate {
        struct Request {
            let form: OccurrenceForm
            let step: Step
        }

        struct Response {
            let step: Step
            let issues: [Field: Issue]
        }

        struct ViewModel {
            let errors: [Field: String]
            let nextStep: Step?
        }
    }

    enum Issue: Equatable {
        case missing
        case vitalSignOutOfRange(name: String, range: ClosedRange<Double>)
        case vitalSignNotNumeric(name: String)
    }

    enum SaveDraft {
        struct Request {
            let form: OccurrenceForm
        }
    }

    enum Submit {
        struct Request {
            let form: OccurrenceForm
        }

        enum Response {
            case invalid(Validate.Response)
            case success(Occurrence)
            case failure(Error, draftSaved: Bool)
        }

        struct ViewModel {
            let phase: Phase
            let errors: [Field: String]
            let returnToStep: Step?
        }
    }

    enum Discard {
        struct Request {}
    }

    enum Phase: Equatable {
        case editing
        case submitting
        case failed(title: String, message: String)
        case success(title: String, message: String)
    }
}

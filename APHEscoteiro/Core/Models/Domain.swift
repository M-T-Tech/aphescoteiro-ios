import Foundation

// Modelos de domínio compartilhados, espelhando o contrato v1 da API (JSON em camelCase,
// datas ISO 8601). Os modelos Request/Response/ViewModel de cada cena ficam em Features/*/Models.

// MARK: - Profissional e autenticação

struct User: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let email: String
    let phone: String?
    let scoutGroup: String?
    /// Situação no APH: em estágio ou habilitado. Opcional no JSON para não quebrar
    /// enquanto o backend não envia o campo (ausente = habilitado).
    let aphStatus: APHStatus?

    var firstName: String { name.split(separator: " ").first.map(String.init) ?? name }
}

enum APHStatus: String, Codable, Sendable {
    /// Ainda em estágio supervisionado de APH.
    case trainee
    /// Estágio concluído; atua sem supervisão.
    case certified
}

struct AuthTokens: Codable, Hashable, Sendable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date
}

struct RefreshTokenBody: Encodable {
    let refreshToken: String
}

// MARK: - Atividades

enum ActivityStatus: String, Codable, Sendable {
    case upcoming
    case inProgress = "in_progress"
    case finished
}

enum MembershipStatus: String, Codable, Sendable {
    case invited, requested, approved, rejected, declined
}

struct Membership: Codable, Hashable, Sendable {
    var status: MembershipStatus
    var role: String?
    var permissions: [String]
    /// Presente quando `status == .invited`.
    var invitationId: UUID?
}

enum ActivityScope: String, Sendable {
    case mine, available
}

struct Activity: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let description: String
    let location: String
    let startsAt: Date
    let endsAt: Date
    let status: ActivityStatus
    let coordinators: [String]
    let aphTeamCount: Int
    let participantsCount: Int
    var myMembership: Membership?

    var isApproved: Bool { myMembership?.status == .approved }
}

struct ActivityMember: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let role: String
    let profession: String?
}

struct Invitation: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let activityId: UUID
    let activityName: String
    let invitedBy: String
    let sentAt: Date
    let startsAt: Date
    let role: String?
}

// MARK: - Participantes e ficha médica

struct Participant: Codable, Hashable, Identifiable, Sendable {
    let registrationNumber: String
    let name: String
    let birthDate: Date
    let scoutGroup: String
    /// Ramo: Lobinho, Escoteiro, Sênior, Pioneiro.
    let branch: String
    let hasMedicalAlerts: Bool
    let alertsSummary: String?

    var id: String { registrationNumber }
}

struct MedicalRecord: Codable, Hashable, Sendable {
    let registrationNumber: String
    let bloodType: String?
    let allergies: [String]
    let conditions: [String]
    let medications: [Medication]
    let dietaryRestrictions: [String]
    let emergencyContacts: [EmergencyContact]
    let healthInsurance: String?
    let notes: String?
    let updatedAt: Date?
    let source: String
}

struct Medication: Codable, Hashable, Sendable {
    let name: String
    let dosage: String?
    let schedule: String?
}

struct EmergencyContact: Codable, Hashable, Sendable {
    let name: String
    let relationship: String
    let phone: String
}

// MARK: - Ocorrências (atendimentos)

enum OccurrenceType: String, Codable, CaseIterable, Sendable {
    case trauma, clinical, allergic, environmental, psychological, other
}

enum ReferralType: String, Codable, CaseIterable, Sendable {
    case returnToActivity = "return_to_activity"
    case observation
    case guardians
    case healthUnit = "health_unit"
    case emergencyService = "emergency_service"

    var requiresDestination: Bool { self == .healthUnit || self == .emergencyService }
}

struct Referral: Codable, Hashable, Sendable {
    let type: ReferralType
    let destination: String?
    let notes: String?
}

struct VitalSignReading: Codable, Hashable, Sendable {
    let measuredAt: Date
    let heartRate: Int?
    let respiratoryRate: Int?
    let systolicPressure: Int?
    let diastolicPressure: Int?
    let temperature: Double?
    let oxygenSaturation: Int?
    let bloodGlucose: Int?
}

struct ParticipantSummary: Codable, Hashable, Sendable {
    let registrationNumber: String
    let name: String
}

struct ActivitySummary: Codable, Hashable, Sendable {
    let id: UUID
    let name: String
}

struct Occurrence: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let participant: ParticipantSummary
    let activity: ActivitySummary
    let occurredAt: Date
    let type: OccurrenceType
    let chiefComplaint: String
    let initialDescription: String
    let procedures: [String]
    let interventions: String?
    let vitalSigns: [VitalSignReading]
    let referral: Referral
    let finalNotes: String?
    let registeredBy: String
    let createdAt: Date
}

struct CreateOccurrenceBody: Codable, Hashable, Sendable {
    let participantRegistrationNumber: String
    let activityId: UUID
    let occurredAt: Date
    let type: OccurrenceType
    let chiefComplaint: String
    let initialDescription: String
    let procedures: [String]
    let interventions: String?
    let vitalSigns: [VitalSignReading]
    let referral: Referral
    let finalNotes: String?
}

// MARK: - Dashboard

struct DashboardSummary: Codable, Hashable, Sendable {
    let totalOccurrences: Int
    let linkedActivities: Int
    let pendingItems: Int
    let currentActivity: Activity?
    let recentOccurrences: [Occurrence]
}

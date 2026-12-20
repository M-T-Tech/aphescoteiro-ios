import Foundation

// Rótulos em português e ícones usados pelos Presenters.

extension APHStatus {
    var label: String {
        switch self {
        case .trainee: "Em estágio de APH"
        case .certified: "APH habilitado"
        }
    }

    var icon: String {
        switch self {
        case .trainee: "graduationcap.fill"
        case .certified: "checkmark.seal.fill"
        }
    }

    var tone: BadgeTone {
        switch self {
        case .trainee: .warning
        case .certified: .success
        }
    }
}

extension ActivityStatus {
    var label: String {
        switch self {
        case .upcoming: "Próxima"
        case .inProgress: "Em andamento"
        case .finished: "Concluída"
        }
    }

    var tone: BadgeTone {
        switch self {
        case .upcoming: .info
        case .inProgress: .success
        case .finished: .neutral
        }
    }
}

extension MembershipStatus {
    var label: String {
        switch self {
        case .invited: "Convite pendente"
        case .requested: "Aguardando aprovação"
        case .approved: "Aprovado"
        case .rejected: "Solicitação recusada"
        case .declined: "Convite recusado"
        }
    }

    var tone: BadgeTone {
        switch self {
        case .invited, .requested: .warning
        case .approved: .success
        case .rejected, .declined: .neutral
        }
    }
}

extension OccurrenceType {
    var label: String {
        switch self {
        case .trauma: "Trauma"
        case .clinical: "Clínico"
        case .allergic: "Reação alérgica"
        case .environmental: "Calor, frio ou picada"
        case .psychological: "Emocional"
        case .other: "Outro"
        }
    }

    var icon: String {
        switch self {
        case .trauma: "bandage.fill"
        case .clinical: "stethoscope"
        case .allergic: "allergens"
        case .environmental: "thermometer.sun.fill"
        case .psychological: "heart.text.square.fill"
        case .other: "cross.case.fill"
        }
    }

    var tone: BadgeTone {
        switch self {
        case .trauma, .allergic: .alert
        case .clinical, .environmental: .warning
        case .psychological, .other: .info
        }
    }
}

extension ReferralType {
    var label: String {
        switch self {
        case .returnToActivity: "Liberado para a atividade"
        case .observation: "Em observação"
        case .guardians: "Entregue aos responsáveis"
        case .healthUnit: "Unidade de saúde"
        case .emergencyService: "SAMU / Resgate"
        }
    }

    var icon: String {
        switch self {
        case .returnToActivity: "figure.walk"
        case .observation: "eye.fill"
        case .guardians: "person.2.fill"
        case .healthUnit: "building.2.fill"
        case .emergencyService: "light.beacon.max.fill"
        }
    }
}

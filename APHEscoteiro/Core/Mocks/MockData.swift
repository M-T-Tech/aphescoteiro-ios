import Foundation

// Dados fictícios para desenvolvimento e piloto (nenhum dado real de jovens).
//
// Atalhos de teste no modo mock:
// • login com "erro@aph.com" → credenciais inválidas; "offline@aph.com" → sem conexão
// • registro 6789012 → ficha médica indisponível; 7890123 → PAXTU fora do ar
// • queixa principal contendo "#offline" → falha de envio (testa rascunho + reenvio)

enum MockData {
    static let acampamentoID = UUID(uuidString: "A1000000-0000-0000-0000-000000000001")!
    static let jamboreeID = UUID(uuidString: "A1000000-0000-0000-0000-000000000002")!
    static let pioneiriaID = UUID(uuidString: "A1000000-0000-0000-0000-000000000003")!
    static let trilhaID = UUID(uuidString: "A1000000-0000-0000-0000-000000000004")!
    static let acantonamentoID = UUID(uuidString: "A1000000-0000-0000-0000-000000000005")!
    static let cursoID = UUID(uuidString: "A1000000-0000-0000-0000-000000000006")!
    static let invitationID = UUID(uuidString: "B1000000-0000-0000-0000-000000000001")!

    static func user(email: String = "ana.ribeiro@aph.org.br") -> User {
        User(id: UUID(uuidString: "C1000000-0000-0000-0000-000000000001")!,
             name: "Ana Paula Ribeiro",
             email: email,
             phone: "(11) 98765-4321",
             profession: "Enfermeira",
             professionalRegistry: "COREN-SP 123.456",
             scoutGroup: "Grupo Escoteiro 42º Tupã")
    }

    private static func day(_ offset: Int, hour: Int = 8) -> Date {
        let base = Calendar.current.startOfDay(for: .now)
        let date = Calendar.current.date(byAdding: .day, value: offset, to: base)!
        return Calendar.current.date(byAdding: .hour, value: hour, to: date)!
    }

    private static func ago(minutes: Int) -> Date { Date.now.addingTimeInterval(TimeInterval(-minutes * 60)) }

    private static func birth(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private static let approved = Membership(status: .approved, role: "Equipe de APH",
                                             permissions: ["participants.read", "medical_record.read", "occurrences.write"])

    static let activities: [Activity] = [
        Activity(id: acampamentoID,
                 name: "Acampamento Regional de Verão",
                 description: "Acampamento de quatro dias com as tropas escoteiras e sênior da região, com atividades aquáticas, pioneiria e jornada noturna.",
                 location: "Campo Escola Serra Azul — Atibaia/SP",
                 startsAt: day(-1), endsAt: day(2, hour: 17), status: .inProgress,
                 coordinators: ["Carlos Menezes (Chefe de Campo)", "Fernanda Lopes"],
                 aphTeamCount: 4, participantsCount: 186, myMembership: approved),
        Activity(id: jamboreeID,
                 name: "Jamboree Distrital",
                 description: "Encontro de um dia entre os grupos do distrito, com oficinas e grande jogo.",
                 location: "Parque Municipal das Águas — Bragança Paulista/SP",
                 startsAt: day(20), endsAt: day(20, hour: 18), status: .upcoming,
                 coordinators: ["Roberto Siqueira"],
                 aphTeamCount: 3, participantsCount: 240, myMembership: approved),
        Activity(id: pioneiriaID,
                 name: "Atividade de Pioneiria — 42º Tupã",
                 description: "Construção de pontes e torres com amarras. Uso de ferramentas de corte.",
                 location: "Sede do Grupo 42º Tupã — São Paulo/SP",
                 startsAt: day(7, hour: 9), endsAt: day(7, hour: 16), status: .upcoming,
                 coordinators: ["Juliana Prado"],
                 aphTeamCount: 1, participantsCount: 38,
                 myMembership: Membership(status: .invited, role: "Socorrista responsável", permissions: [], invitationId: invitationID)),
        Activity(id: trilhaID,
                 name: "Excursão Trilha do Pico",
                 description: "Trilha de nível moderado com a tropa sênior.",
                 location: "Pico do Lopo — Extrema/MG",
                 startsAt: day(-30, hour: 7), endsAt: day(-30, hour: 15), status: .finished,
                 coordinators: ["Marcos Teixeira"],
                 aphTeamCount: 2, participantsCount: 24, myMembership: approved),
        Activity(id: acantonamentoID,
                 name: "Acantonamento de Lobinhos",
                 description: "Pernoite na sede com a alcateia. Atividades lúdicas e fogo de conselho.",
                 location: "Sede do Grupo 15º Bandeirantes — Campinas/SP",
                 startsAt: day(14, hour: 15), endsAt: day(15, hour: 12), status: .upcoming,
                 coordinators: ["Patrícia Gomes (Akelá)"],
                 aphTeamCount: 0, participantsCount: 30, myMembership: nil),
        Activity(id: cursoID,
                 name: "Oficina de Primeiros Socorros — Ramo Sênior",
                 description: "Oficina prática de primeiros socorros para jovens do ramo sênior.",
                 location: "Centro Regional — São Paulo/SP",
                 startsAt: day(40, hour: 9), endsAt: day(40, hour: 17), status: .upcoming,
                 coordinators: ["Diretoria Regional de Métodos Educativos"],
                 aphTeamCount: 1, participantsCount: 45,
                 myMembership: Membership(status: .requested, role: nil, permissions: [])),
    ]

    static let invitations: [Invitation] = [
        Invitation(id: invitationID, activityId: pioneiriaID, activityName: "Atividade de Pioneiria — 42º Tupã",
                   invitedBy: "Juliana Prado", sentAt: ago(minutes: 60 * 26), startsAt: day(7, hour: 9),
                   role: "Socorrista responsável"),
    ]

    static let members: [ActivityMember] = [
        ActivityMember(id: UUID(), name: "Ana Paula Ribeiro", role: "Equipe de APH", profession: "Enfermeira"),
        ActivityMember(id: UUID(), name: "Dr. Henrique Alves", role: "Coordenador de APH", profession: "Médico"),
        ActivityMember(id: UUID(), name: "Tiago Moreira", role: "Equipe de APH", profession: "Socorrista"),
        ActivityMember(id: UUID(), name: "Beatriz Nogueira", role: "Equipe de APH", profession: "Técnica de enfermagem"),
    ]

    static let participants: [Participant] = [
        Participant(registrationNumber: "1234567", name: "Lucas Andrade Silva", birthDate: birth(2012, 3, 14),
                    scoutGroup: "Grupo Escoteiro 42º Tupã", branch: "Escoteiro", hasMedicalAlerts: true,
                    alertsSummary: "Alergia grave a penicilina"),
        Participant(registrationNumber: "2345678", name: "Mariana Costa Rocha", birthDate: birth(2010, 8, 2),
                    scoutGroup: "Grupo Escoteiro 15º Bandeirantes", branch: "Sênior", hasMedicalAlerts: true,
                    alertsSummary: "Asma — usa bombinha de resgate"),
        Participant(registrationNumber: "3456789", name: "Pedro Henrique Lima", birthDate: birth(2016, 1, 20),
                    scoutGroup: "Grupo Escoteiro 42º Tupã", branch: "Lobinho", hasMedicalAlerts: false, alertsSummary: nil),
        Participant(registrationNumber: "4567890", name: "Ana Beatriz Souza", birthDate: birth(2007, 11, 5),
                    scoutGroup: "Grupo Escoteiro 8º Anhanguera", branch: "Pioneiro", hasMedicalAlerts: false, alertsSummary: nil),
        Participant(registrationNumber: "5678901", name: "Gabriel Martins", birthDate: birth(2013, 6, 30),
                    scoutGroup: "Grupo Escoteiro 15º Bandeirantes", branch: "Escoteiro", hasMedicalAlerts: true,
                    alertsSummary: "Diabetes tipo 1 — insulina"),
        Participant(registrationNumber: "6789012", name: "Júlia Fernandes", birthDate: birth(2014, 2, 11),
                    scoutGroup: "Grupo Escoteiro 8º Anhanguera", branch: "Escoteiro", hasMedicalAlerts: false, alertsSummary: nil),
        Participant(registrationNumber: "7890123", name: "Rafael Oliveira", birthDate: birth(2011, 9, 9),
                    scoutGroup: "Grupo Escoteiro 42º Tupã", branch: "Sênior", hasMedicalAlerts: false, alertsSummary: nil),
    ]

    static let medicalRecords: [String: MedicalRecord] = [
        "1234567": MedicalRecord(registrationNumber: "1234567", bloodType: "O+",
                                 allergies: ["Penicilina (anafilaxia)", "Picada de abelha"],
                                 conditions: [],
                                 medications: [Medication(name: "Loratadina", dosage: "10 mg", schedule: "Se necessário")],
                                 dietaryRestrictions: [],
                                 emergencyContacts: [EmergencyContact(name: "Cláudia Andrade", relationship: "Mãe", phone: "(11) 99876-5432"),
                                                     EmergencyContact(name: "Rogério Silva", relationship: "Pai", phone: "(11) 98111-2233")],
                                 healthInsurance: "Unimed — 0 123 456789 00-1",
                                 notes: "Possui caneta de adrenalina na mochila (bolso lateral).",
                                 updatedAt: day(-45), source: "PAXTU"),
        "2345678": MedicalRecord(registrationNumber: "2345678", bloodType: "A+",
                                 allergies: ["Poeira", "Ácaros"],
                                 conditions: ["Asma moderada"],
                                 medications: [Medication(name: "Salbutamol spray", dosage: "2 jatos", schedule: "Em crise"),
                                               Medication(name: "Budesonida", dosage: "200 mcg", schedule: "12/12h")],
                                 dietaryRestrictions: ["Vegetariana"],
                                 emergencyContacts: [EmergencyContact(name: "Helena Costa", relationship: "Mãe", phone: "(11) 97654-3210")],
                                 healthInsurance: nil, notes: nil, updatedAt: day(-90), source: "PAXTU"),
        "3456789": MedicalRecord(registrationNumber: "3456789", bloodType: "B+", allergies: [], conditions: [], medications: [],
                                 dietaryRestrictions: ["Intolerância à lactose"],
                                 emergencyContacts: [EmergencyContact(name: "Renata Lima", relationship: "Mãe", phone: "(11) 96543-2109")],
                                 healthInsurance: "SulAmérica", notes: nil, updatedAt: day(-12), source: "PAXTU"),
        "4567890": MedicalRecord(registrationNumber: "4567890", bloodType: "AB−", allergies: [], conditions: ["Enxaqueca"],
                                 medications: [Medication(name: "Dipirona", dosage: "500 mg", schedule: "Se dor")],
                                 dietaryRestrictions: [],
                                 emergencyContacts: [EmergencyContact(name: "Marcelo Souza", relationship: "Pai", phone: "(11) 95432-1098")],
                                 healthInsurance: nil, notes: nil, updatedAt: day(-200), source: "PAXTU"),
        "5678901": MedicalRecord(registrationNumber: "5678901", bloodType: "O−", allergies: [],
                                 conditions: ["Diabetes mellitus tipo 1"],
                                 medications: [Medication(name: "Insulina glargina", dosage: "18 UI", schedule: "22h"),
                                               Medication(name: "Insulina lispro", dosage: "Conforme contagem", schedule: "Refeições")],
                                 dietaryRestrictions: ["Controle de carboidratos"],
                                 emergencyContacts: [EmergencyContact(name: "Sandra Martins", relationship: "Mãe", phone: "(11) 94321-0987")],
                                 healthInsurance: "Bradesco Saúde",
                                 notes: "Leva glicosímetro e sachês de glicose. Sinais de hipoglicemia: sudorese e tremor.",
                                 updatedAt: day(-20), source: "PAXTU"),
    ]

    static let occurrences: [Occurrence] = [
        Occurrence(id: UUID(uuidString: "D1000000-0000-0000-0000-000000000001")!,
                   participant: ParticipantSummary(registrationNumber: "1234567", name: "Lucas Andrade Silva"),
                   activity: ActivitySummary(id: acampamentoID, name: "Acampamento Regional de Verão"),
                   occurredAt: ago(minutes: 95), type: .trauma,
                   chiefComplaint: "Corte superficial na mão esquerda",
                   initialDescription: "Corte de cerca de 2 cm ao manusear canivete durante pioneiria. Sangramento leve.",
                   procedures: ["Limpeza de ferimento", "Curativo"],
                   interventions: "Compressão por 5 min, limpeza com soro fisiológico e curativo oclusivo.",
                   vitalSigns: [VitalSignReading(measuredAt: ago(minutes: 90), heartRate: 92, respiratoryRate: 18,
                                                 systolicPressure: 110, diastolicPressure: 70, temperature: 36.5,
                                                 oxygenSaturation: 98, bloodGlucose: nil)],
                   referral: Referral(type: .returnToActivity, destination: nil, notes: "Reavaliar curativo à noite."),
                   finalNotes: nil, registeredBy: "Ana Paula Ribeiro", createdAt: ago(minutes: 80)),
        Occurrence(id: UUID(uuidString: "D1000000-0000-0000-0000-000000000002")!,
                   participant: ParticipantSummary(registrationNumber: "2345678", name: "Mariana Costa Rocha"),
                   activity: ActivitySummary(id: acampamentoID, name: "Acampamento Regional de Verão"),
                   occurredAt: ago(minutes: 60 * 20), type: .clinical,
                   chiefComplaint: "Falta de ar após atividade física",
                   initialDescription: "Dispneia leve e sibilância após corrida no grande jogo.",
                   procedures: ["Repouso e observação", "Medicação da ficha médica"],
                   interventions: "Salbutamol 2 jatos conforme ficha. Melhora em 10 min.",
                   vitalSigns: [VitalSignReading(measuredAt: ago(minutes: 60 * 20), heartRate: 118, respiratoryRate: 26,
                                                 systolicPressure: nil, diastolicPressure: nil, temperature: 36.8,
                                                 oxygenSaturation: 93, bloodGlucose: nil),
                                VitalSignReading(measuredAt: ago(minutes: 60 * 20 - 15), heartRate: 96, respiratoryRate: 18,
                                                 systolicPressure: nil, diastolicPressure: nil, temperature: nil,
                                                 oxygenSaturation: 97, bloodGlucose: nil)],
                   referral: Referral(type: .observation, destination: nil, notes: "Liberada após 1 h sem sintomas."),
                   finalNotes: "Responsável avisada por telefone.", registeredBy: "Ana Paula Ribeiro",
                   createdAt: ago(minutes: 60 * 19)),
        Occurrence(id: UUID(uuidString: "D1000000-0000-0000-0000-000000000003")!,
                   participant: ParticipantSummary(registrationNumber: "7890123", name: "Rafael Oliveira"),
                   activity: ActivitySummary(id: trilhaID, name: "Excursão Trilha do Pico"),
                   occurredAt: day(-30, hour: 11), type: .environmental,
                   chiefComplaint: "Tontura e cefaleia por calor",
                   initialDescription: "Queixa de tontura na subida, pele quente e avermelhada.",
                   procedures: ["Hidratação oral", "Repouso e observação"],
                   interventions: "Levado à sombra, hidratação oral e compressas frias.",
                   vitalSigns: [],
                   referral: Referral(type: .returnToActivity, destination: nil, notes: nil),
                   finalNotes: nil, registeredBy: "Ana Paula Ribeiro", createdAt: day(-30, hour: 12)),
    ]
}

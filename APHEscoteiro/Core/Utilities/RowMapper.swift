import Foundation

/// Formatação comum de linhas de lista, usada por vários Presenters.
enum RowMapper {
    static func occurrence(_ occurrence: Occurrence, showParticipant: Bool = true) -> OccurrenceRowViewModel {
        OccurrenceRowViewModel(
            id: occurrence.id,
            title: showParticipant ? occurrence.participant.name : occurrence.chiefComplaint,
            subtitle: showParticipant
                ? "\(occurrence.chiefComplaint) • \(occurrence.activity.name)"
                : occurrence.activity.name,
            timeText: "\(DateText.date(occurrence.occurredAt))\n\(DateText.time(occurrence.occurredAt))",
            typeText: occurrence.type.label,
            icon: occurrence.type.icon,
            tone: occurrence.type.tone
        )
    }

    static func activity(_ activity: Activity) -> ActivityRowViewModel {
        let membership = activity.myMembership.flatMap { $0.status == .approved ? nil : $0.status }
        return ActivityRowViewModel(
            id: activity.id,
            title: activity.name,
            dateText: DateText.range(activity.startsAt, activity.endsAt),
            location: activity.location,
            statusText: activity.status.label,
            statusTone: activity.status.tone,
            membershipText: membership?.label,
            membershipTone: membership?.tone ?? .neutral
        )
    }

    static func participant(_ participant: Participant) -> ParticipantRowViewModel {
        ParticipantRowViewModel(
            id: participant.registrationNumber,
            name: participant.name,
            initials: participant.name.initials,
            subtitle: "Registro \(participant.registrationNumber) • \(participant.branch)",
            detail: participant.scoutGroup,
            hasAlert: participant.hasMedicalAlerts
        )
    }
}

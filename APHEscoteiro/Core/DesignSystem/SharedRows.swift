import SwiftUI

// Linhas de lista reutilizadas em várias telas. Os ViewModels são montados pelo RowMapper.

struct OccurrenceRowViewModel: Identifiable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String
    let timeText: String
    let typeText: String
    let icon: String
    let tone: BadgeTone
}

struct ActivityRowViewModel: Identifiable, Hashable {
    let id: UUID
    let title: String
    let dateText: String
    let location: String
    let statusText: String
    let statusTone: BadgeTone
    let membershipText: String?
    let membershipTone: BadgeTone
}

struct ParticipantRowViewModel: Identifiable, Hashable {
    let id: String
    let name: String
    let initials: String
    let subtitle: String
    let detail: String
    let hasAlert: Bool
}

struct OccurrenceRow: View {
    let viewModel: OccurrenceRowViewModel

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: viewModel.icon)
                .font(.headline)
                .foregroundStyle(viewModel.tone.foreground)
                .frame(width: 42, height: 42)
                .background(viewModel.tone.background, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(viewModel.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColor.textPrimary)
                    .lineLimit(1)
                Text(viewModel.subtitle)
                    .font(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .lineLimit(2)
                Text(viewModel.typeText)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(viewModel.tone.foreground)
            }
            Spacer(minLength: Spacing.sm)
            Text(viewModel.timeText)
                .font(.caption)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(AppColor.textSecondary)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColor.separator)
        }
        .cardStyle(padding: Spacing.md)
        .accessibilityElement(children: .combine)
    }
}

struct ActivityRow: View {
    let viewModel: ActivityRowViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top) {
                Text(viewModel.title)
                    .font(.headline)
                    .foregroundStyle(AppColor.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Spacing.sm)
                StatusBadge(text: viewModel.statusText, tone: viewModel.statusTone)
            }
            Label(viewModel.dateText, systemImage: "calendar")
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
            Label(viewModel.location, systemImage: "mappin.and.ellipse")
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
                .lineLimit(1)
            if let membershipText = viewModel.membershipText {
                StatusBadge(text: membershipText, tone: viewModel.membershipTone, icon: "person.badge.clock")
            }
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
    }
}

struct ParticipantRow: View {
    let viewModel: ParticipantRowViewModel

    var body: some View {
        HStack(spacing: Spacing.md) {
            AvatarView(initials: viewModel.initials)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(viewModel.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColor.textPrimary)
                    if viewModel.hasAlert {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(AppColor.alert)
                            .accessibilityLabel("Possui alertas médicos")
                    }
                }
                Text(viewModel.subtitle).font(.caption).foregroundStyle(AppColor.textSecondary)
                Text(viewModel.detail).font(.caption).foregroundStyle(AppColor.textSecondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColor.separator)
        }
        .cardStyle(padding: Spacing.md)
        .accessibilityElement(children: .combine)
    }
}

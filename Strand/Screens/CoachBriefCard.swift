import SwiftUI
import StrandDesign

/// The latest scheduled Coach brief on Today; a tap opens Coach with the full text. Renders nothing
/// while the daily briefs are off or the last one is stale (see `CoachBriefScheduler.latestBrief`).
struct CoachBriefCard: View {
    @EnvironmentObject var router: NavRouter
    // Observed only so the card redraws when a brief is stored or the feature is switched.
    @AppStorage(CoachBriefScheduler.storedAtKey) private var storedAt = 0.0
    @AppStorage(CoachBriefScheduler.enabledKey) private var enabled = false

    var body: some View {
        if enabled, storedAt > 0, let brief = CoachBriefScheduler.latestBrief() {
            Button { router.openCoach() } label: {
                NoopCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(StrandPalette.accent)
                                .accessibilityHidden(true)
                            Text(brief.slot.title)
                                .font(StrandFont.subhead).foregroundStyle(StrandPalette.textPrimary)
                            Spacer(minLength: 8)
                            Text(brief.date, style: .time)
                                .font(StrandFont.caption).foregroundStyle(StrandPalette.textTertiary)
                        }
                        Text(CoachBriefScheduler.plainText(brief.text))
                            .font(StrandFont.footnote).foregroundStyle(StrandPalette.textSecondary)
                            .lineLimit(4)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens Coach")
        }
    }
}

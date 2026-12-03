import Foundation
import StrandAnalytics

extension Repository {
    /// Effort scored live over `from...to` with the parameters the stored day is scored with: the manual
    /// HR-max override then Tanaka, the day's resting HR, the chosen method and sex. Nil below
    /// `StrainScorer.minReadings`. Today and the Coach both call this, so they quote one number.
    func liveEffort(from: Int, to: Int, restingHr: Int?, profile: ProfileStore) async -> Double? {
        // An explicit limit: the 8000 default is chart-sized and `hrSamples` drops the NEWEST rows past it.
        let hr = await hrSamples(from: from, to: to, limit: 200_000)
        let maxHR = profile.effortHRmax
        let restHR = restingHr.map(Double.init) ?? StrainScorer.defaultRestingHR
        let method = PuffinExperiment.effortMethod
        let sex = profile.sex
        // Scoring a full day's samples is pure work; keep it off the main actor.
        return await Task.detached(priority: .utility) {
            StrainScorer.strain(hr, maxHR: maxHR, restingHR: restHR, method: method, sex: sex)
        }.value
    }

    /// The live score for today's own window: from the day-cycle onset when the day starts at sleep onset,
    /// else the logical day's midnight, up to now. The same window `LiquidTodayView.load()` resolves for
    /// today, so a caller with no Today screen on hand (the Coach) scores what Today displays.
    func liveTodayEffort(profile: ProfileStore? = nil, now: Date = Date()) async -> Double? {
        let profile = profile ?? ProfileStore()   // reads the saved profile; built here, on the main actor
        let dayStart = Calendar.current.startOfDay(for: Repository.logicalDay(now))
        let dayKey = today?.day ?? Repository.localDayKey(dayStart)
        var from = Int(dayStart.timeIntervalSince1970)
        if DayCycleMode.persisted(UserDefaults.standard.string(forKey: DayCycleMode.storageKey)) == .sleepOnset,
           let onset = await exploreSeries(key: DayCycleIntelligenceIntegration.onsetKey, source: "my-whoop")
               .last(where: { $0.day == dayKey }) {
            from = Int(onset.value)
        }
        let to = max(from, Int(now.timeIntervalSince1970) - 1)
        return await liveEffort(from: from, to: to, restingHr: today?.restingHr, profile: profile)
    }
}

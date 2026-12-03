import SwiftUI
import HealthKit
import StrandDesign

// MARK: - Blood pressure (from Apple Health)
//
// A WHOOP strap has no blood-pressure sensor and sends no blood-pressure value, so NOOP cannot read one
// from it. This screen shows cuff measurements that are already in Apple Health instead. They are read
// on demand, never stored in NOOP's database, never written back, and never judged: there is no
// "high" or "normal" label, because NOOP is not a medical device.

struct BloodPressureReading: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let systolic: Int
    let diastolic: Int
    /// The app or device that wrote the measurement to Apple Health.
    let source: String
}

@MainActor
final class BloodPressureModel: ObservableObject {
    enum State: Equatable {
        case loading
        /// Health data does not exist on this device.
        case unavailable
        case failed(String)
        case loaded([BloodPressureReading])
    }

    @Published private(set) var state: State = .loading
    private let store = HKHealthStore()
    /// Enough for the latest reading and a few weeks of twice-daily history.
    private static let limit = 60

    func load() async {
        guard HKHealthStore.isHealthDataAvailable(),
              let systolic = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic),
              let diastolic = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic),
              let pair = HKObjectType.correlationType(forIdentifier: .bloodPressure)
        else { state = .unavailable; return }
        do {
            // Its own narrow read request, asked when this screen is first opened, so the main Apple
            // Health consent does not grow for people who never come here.
            try await store.requestAuthorization(toShare: [], read: [systolic, diastolic])
            let samples: [HKSample] = try await withCheckedThrowingContinuation { continuation in
                let newestFirst = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
                let query = HKSampleQuery(sampleType: pair, predicate: nil, limit: Self.limit,
                                          sortDescriptors: [newestFirst]) { _, samples, error in
                    if let error { continuation.resume(throwing: error) }
                    else { continuation.resume(returning: samples ?? []) }
                }
                store.execute(query)
            }
            let mmHg = HKUnit.millimeterOfMercury()
            state = .loaded(samples.compactMap { sample in
                guard let pair = sample as? HKCorrelation,
                      let high = pair.objects(for: systolic).first as? HKQuantitySample,
                      let low = pair.objects(for: diastolic).first as? HKQuantitySample
                else { return nil }
                return BloodPressureReading(id: pair.uuid, date: pair.endDate,
                                            systolic: Int(high.quantity.doubleValue(for: mmHg).rounded()),
                                            diastolic: Int(low.quantity.doubleValue(for: mmHg).rounded()),
                                            source: pair.sourceRevision.source.name)
            })
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

struct BloodPressureView: View {
    @StateObject private var model = BloodPressureModel()

    var body: some View {
        ScreenScaffold(title: "Blood Pressure", subtitle: "Cuff readings from Apple Health",
                       onRefresh: { await model.load() }) {
            switch model.state {
            case .loading:
                message("Reading Apple Health…")
            case .unavailable:
                message("Apple Health is not available on this device.")
            case .failed(let reason):
                message("Could not read Apple Health: \(reason)")
            case .loaded(let readings):
                if let latest = readings.first {
                    latestCard(latest)
                    if readings.count > 1 { historyCard(Array(readings.dropFirst())) }
                } else {
                    // Apple Health does not tell an app whether a read was refused, so both causes
                    // are named rather than one being guessed.
                    message("No blood pressure readings found. Either Apple Health has none yet, or Offband is not allowed to read them: check Settings, Health, Data Access & Devices, Offband.")
                }
            }
            Text("A WHOOP strap has no blood-pressure sensor, so these come from a cuff that writes to Apple Health, or from readings you add in the Health app. Offband shows them as recorded and makes no judgement about them. Not a medical device.")
                .font(StrandFont.caption)
                .foregroundStyle(StrandPalette.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .task { await model.load() }
    }

    private func message(_ text: LocalizedStringKey) -> some View {
        NoopCard {
            Text(text)
                .font(StrandFont.subhead)
                .foregroundStyle(StrandPalette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func latestCard(_ reading: BloodPressureReading) -> some View {
        NoopCard {
            VStack(alignment: .leading, spacing: 4) {
                Text("Latest").font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(verbatim: "\(reading.systolic) / \(reading.diastolic)")
                        .font(StrandFont.rounded(44, weight: .semibold))
                        .foregroundStyle(StrandPalette.textPrimary)
                    Text("mmHg").font(StrandFont.subhead).foregroundStyle(StrandPalette.textSecondary)
                }
                Text(verbatim: "\(Self.stamp(reading.date)) · \(reading.source)")
                    .font(StrandFont.caption)
                    .foregroundStyle(StrandPalette.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func historyCard(_ readings: [BloodPressureReading]) -> some View {
        NoopCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(readings) { reading in
                    HStack {
                        Text(verbatim: Self.stamp(reading.date))
                            .font(StrandFont.subhead)
                            .foregroundStyle(StrandPalette.textSecondary)
                        Spacer(minLength: 8)
                        Text(verbatim: "\(reading.systolic) / \(reading.diastolic)")
                            .font(StrandFont.bodyNumber)
                            .foregroundStyle(StrandPalette.textPrimary)
                    }
                    .padding(.horizontal, NoopMetrics.cardPadding)
                    .frame(minHeight: 44)
                    .overlay(alignment: .bottom) {
                        if reading.id != readings.last?.id {
                            Rectangle().fill(StrandPalette.hairline).frame(height: NoopMetrics.hairlineWidth)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private static func stamp(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }
}

import Foundation
import HealthKit

/// Today's health data. A nil value means no data or no access, and its row shows "--".
@MainActor
final class HealthService: ObservableObject {
    private let healthStore = HKHealthStore()
    
    @Published var stepCount: Int?
    @Published var heartRate: Int?
    @Published var activeEnergyBurned: Int?
    @Published var exerciseMinutes: Int?
    @Published var standHours: Int?
    
    private let stepType = HKQuantityType(.stepCount)
    private let heartRateType = HKQuantityType(.heartRate)
    private let activeEnergyType = HKQuantityType(.activeEnergyBurned)
    private let exerciseTimeType = HKQuantityType(.appleExerciseTime)
    private let standHourType = HKCategoryType(.appleStandHour)
    
    /// Asks for access the first time, then reloads everything.
    func refresh() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("[Health] HealthKit not available on this device")
            return
        }
        
        do {
            let types: Set<HKObjectType> = [stepType, heartRateType, activeEnergyType, exerciseTimeType, standHourType]
            // Returns straight away once the user has answered
            try await healthStore.requestAuthorization(toShare: [], read: types)
        } catch {
            print("[Health] Authorization failed: \(error)")
            return
        }
        
        async let steps = sumForToday(of: stepType, unit: .count())
        async let energy = sumForToday(of: activeEnergyType, unit: .kilocalorie())
        async let exercise = sumForToday(of: exerciseTimeType, unit: .minute())
        async let heart = latestHeartRate()
        async let stood = standHoursToday()
        
        stepCount = await steps.map { Int($0) }
        activeEnergyBurned = await energy.map { Int($0) }
        exerciseMinutes = await exercise.map { Int($0) }
        heartRate = await heart
        standHours = await stood
    }
    
    private var todayPredicate: NSPredicate {
        HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date(), options: .strictStartDate)
    }
    
    private func sumForToday(of type: HKQuantityType, unit: HKUnit) async -> Double? {
        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: todayPredicate, options: .cumulativeSum) { _, result, _ in
                continuation.resume(returning: result?.sumQuantity()?.doubleValue(for: unit))
            }
            healthStore.execute(query)
        }
    }
    
    private func samples(of type: HKSampleType, predicate: NSPredicate?, limit: Int, newestFirst: Bool = false) async -> [HKSample]? {
        await withCheckedContinuation { continuation in
            let sort = newestFirst ? [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)] : nil
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: limit, sortDescriptors: sort) { _, samples, _ in
                continuation.resume(returning: samples)
            }
            healthStore.execute(query)
        }
    }
    
    private func latestHeartRate() async -> Int? {
        guard let sample = await samples(of: heartRateType, predicate: nil, limit: 1, newestFirst: true)?.first as? HKQuantitySample else {
            return nil
        }
        return Int(sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute())))
    }
    
    private func standHoursToday() async -> Int? {
        guard let samples = await samples(of: standHourType, predicate: todayPredicate, limit: HKObjectQueryNoLimit) as? [HKCategorySample],
              !samples.isEmpty else {
            return nil
        }
        // Idle hours are recorded as samples too, so count only stood hours
        return samples.filter { $0.value == HKCategoryValueAppleStandHour.stood.rawValue }.count
    }
}

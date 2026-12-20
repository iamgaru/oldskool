import Foundation
import HealthKit

@MainActor
class HealthService: ObservableObject {
    private let healthStore = HKHealthStore()
    
    @Published var stepCount: Int?
    @Published var heartRate: Int?
    @Published var activeEnergyBurned: Int?
    @Published var exerciseMinutes: Int?
    @Published var standHours: Int?
    
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let activeEnergyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    private let exerciseTimeType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!
    private let standHourType = HKCategoryType.categoryType(forIdentifier: .appleStandHour)!
    
    func requestPermissions() async {
        // Check if HealthKit is available
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit not available on this device")
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            stepType,
            heartRateType,
            activeEnergyType,
            exerciseTimeType,
            standHourType
        ]
        
        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            await fetchAllData()
        } catch {
            print("Failed to request HealthKit permissions: \(error)")
            // Values stay nil, so widgets show a placeholder
        }
    }
    
    func fetchAllData() async {
        async let steps = fetchStepCount()
        async let heart = fetchHeartRate()
        async let energy = fetchActiveEnergy()
        async let exercise = fetchExerciseMinutes()
        async let stand = fetchStandHours()
        
        await (steps, heart, energy, exercise, stand)
    }
    
    private func fetchStepCount() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: stepType,
                                        quantitySamplePredicate: predicate,
                                        options: .cumulativeSum) { _, result, error in
                DispatchQueue.main.async {
                    if let sum = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) {
                        self.stepCount = Int(sum)
                    } else {
                        // No data: widgets show a placeholder
                        self.stepCount = nil
                    }
                    continuation.resume()
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    private func fetchHeartRate() async {
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        
        await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: heartRateType,
                                    predicate: nil,
                                    limit: 1,
                                    sortDescriptors: [sortDescriptor]) { _, samples, error in
                DispatchQueue.main.async {
                    if let sample = samples?.first as? HKQuantitySample {
                        let rate = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
                        self.heartRate = Int(rate)
                    } else {
                        // No data: widgets show a placeholder
                        self.heartRate = nil
                    }
                    continuation.resume()
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    private func fetchActiveEnergy() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: activeEnergyType,
                                    quantitySamplePredicate: predicate,
                                    options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                if let sum = result?.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie()) {
                    self.activeEnergyBurned = Int(sum)
                } else {
                    // No data: widgets show a placeholder
                    self.activeEnergyBurned = nil
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    private func fetchExerciseMinutes() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: exerciseTimeType,
                                    quantitySamplePredicate: predicate,
                                    options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                if let sum = result?.sumQuantity()?.doubleValue(for: HKUnit.minute()) {
                    self.exerciseMinutes = Int(sum)
                } else {
                    // No data: widgets show a placeholder
                    self.exerciseMinutes = nil
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    private func fetchStandHours() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        let query = HKSampleQuery(sampleType: standHourType,
                                predicate: predicate,
                                limit: HKObjectQueryNoLimit,
                                sortDescriptors: nil) { _, samples, _ in
            DispatchQueue.main.async {
                if let samples = samples as? [HKCategorySample], !samples.isEmpty {
                    // Idle hours are recorded as samples too, so count only stood hours
                    self.standHours = samples.filter {
                        $0.value == HKCategoryValueAppleStandHour.stood.rawValue
                    }.count
                } else {
                    // No data: widgets show a placeholder
                    self.standHours = nil
                }
            }
        }
        
        healthStore.execute(query)
    }
}
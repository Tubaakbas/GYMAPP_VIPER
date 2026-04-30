import Foundation
import QuartzCore
import SwiftUI
import Combine

@MainActor
final class LaunchPerformanceManager: ObservableObject {
    
    static let shared = LaunchPerformanceManager()
    
    // UI'ı güncelleyecek çıktılar
    @Published var totalColdStartMs: Double = 0
    @Published var hotStartMs: Double = 0
    
    // Arka plan zamanlayıcıları
    private var startTimeNanos: UInt64?
    private var hotStartWakeTimeNanos: UInt64?
    private var isColdStartReported = false
    
    private init() {}
    
    // MARK: - COLD START (Soğuk Başlangıç)
    
    func appStarted() {
        if startTimeNanos == nil && !isColdStartReported {
            startTimeNanos = DispatchTime.now().uptimeNanoseconds
        }
    }
    
    func markColdStartEnd() {
        guard !isColdStartReported, let start = startTimeNanos else { return }
        
        let now = DispatchTime.now().uptimeNanoseconds
        self.totalColdStartMs = Double(now - start) / 1_000_000.0
        self.isColdStartReported = true
        self.startTimeNanos = nil
    }
    
    // MARK: - HOT START (Sıcak Başlangıç)
    
    func appIsWakingUp() {
        hotStartWakeTimeNanos = DispatchTime.now().uptimeNanoseconds
    }
    
    func hotStartDetected() {
        guard isColdStartReported, let wakeTime = hotStartWakeTimeNanos else { return }
        
        let now = DispatchTime.now().uptimeNanoseconds
        self.hotStartMs = Double(now - wakeTime) / 1_000_000.0
        self.hotStartWakeTimeNanos = nil
    }
    
    // MARK: - Formatlayıcılar (Ekranda güzel görünmesi için)
    var formattedColdStart: String { String(format: "%.1f", totalColdStartMs) }
    var formattedHotStart: String { hotStartMs > 0 ? String(format: "%.1f", hotStartMs) : "--" }
}

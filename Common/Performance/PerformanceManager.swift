// 📁 Yol: Common/Performance/PerformanceManager.swift

import Foundation
import UIKit
import QuartzCore
import Combine
import Darwin

enum BenchmarkType {
    case macro
    case micro
}

/// [THESIS ARCHITECTURE: NATIVE HARDWARE PROFILER (iOS)]
@MainActor
final class PerformanceManager: ObservableObject {
    static let shared = PerformanceManager()

    @Published var isMeasuring = false
    @Published var currentLogs: [PerformanceLog] = []
    @Published var currentFPS: Int = 0
    @Published var thermalStateString: String = "Nominal"

    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private var testStartTime: CFTimeInterval = 0
    private var lastMetricCaptureTime: CFTimeInterval = 0
    private var frameCount: Int = 0
    private var baselineRAM: Double = 0
    
    private var currentTestType: BenchmarkType = .macro
    private let metricsQueue = DispatchQueue(label: "com.gymperf.telemetry", qos: .userInitiated)

    private init() {}

    func startMonitoring(type: BenchmarkType = .macro) {
        stopMonitoring()
        
        UIDevice.current.isBatteryMonitoringEnabled = true
        isMeasuring = true
        currentTestType = type

        currentLogs.removeAll(keepingCapacity: false)
        currentLogs.reserveCapacity(2000)

        currentFPS = 0
        baselineRAM = getSafeRAMUsage()

        displayLink = CADisplayLink(target: self, selector: #selector(onFrameTick))
        displayLink?.add(to: .main, forMode: .common)
    }

    func stopMonitoring() {
        displayLink?.invalidate()
        displayLink = nil
        isMeasuring = false
    }

    @objc private func onFrameTick(sender: CADisplayLink) {
        if lastTimestamp == 0 {
            lastTimestamp = sender.timestamp
            lastMetricCaptureTime = sender.timestamp
            testStartTime = sender.timestamp
            return
        }

        frameCount += 1
        let deltaFromLastCapture = sender.timestamp - lastMetricCaptureTime
        let totalElapsedTestTime = sender.timestamp - testStartTime

        let targetInterval: Double = (currentTestType == .micro) ? 0.25 : 1.0
        let warmupThreshold: Double = (currentTestType == .micro) ? 0.0 : 2.0

        if deltaFromLastCapture >= targetInterval {
            let snapshotFPS = Int(Double(frameCount) / deltaFromLastCapture)
            currentFPS = snapshotFPS
            frameCount = 0
            lastMetricCaptureTime = sender.timestamp
            
            if totalElapsedTestTime >= warmupThreshold {
                metricsQueue.async { [weak self] in
                    guard let self = self else { return }
                    
                    let rawRAM = self.getSafeRAMUsage()
                    let currentCpuUsage = self.getAccurateMachCpuUsage()
                    
                    DispatchQueue.main.async {
                        self.finalizeMetrics(
                            snapshotFPS: snapshotFPS,
                            rawRAM: rawRAM,
                            currentCpuUsage: currentCpuUsage
                        )
                    }
                }
            }
        }
        lastTimestamp = sender.timestamp
    }

    private func finalizeMetrics(snapshotFPS: Int, rawRAM: Double, currentCpuUsage: Double) {
        let batteryLevel = UIDevice.current.batteryLevel
        let battery: Double = batteryLevel >= 0 ? Double(round(batteryLevel * 100) * 1) : 0.0
        
        updateThermalState()

        let log = PerformanceLog(
            timestamp: Date().timeIntervalSince1970,
            cpuUsage: currentCpuUsage,
            rawRAM: rawRAM,
            netRAM: max(0, rawRAM - baselineRAM),
            batteryLevel: battery,
            fps: snapshotFPS,
            thermalState: thermalStateString
        )
        currentLogs.append(log)
    }

    nonisolated private func getAccurateMachCpuUsage() -> Double {
        var thread_list: thread_act_array_t?
        var thread_count: mach_msg_type_number_t = 0
        
        let kr = task_threads(mach_task_self_, &thread_list, &thread_count)
        if kr != KERN_SUCCESS { return 0.0 }
        
        var totalCpuUsage: Double = 0.0
        
        if let thread_list = thread_list {
            for j in 0..<Int(thread_count) {
                var threadInfo = thread_basic_info()
                var threadInfoCount = mach_msg_type_number_t(MemoryLayout<thread_basic_info>.size / MemoryLayout<integer_t>.size)
                
                let infoResult = withUnsafeMutablePointer(to: &threadInfo) {
                    $0.withMemoryRebound(to: integer_t.self, capacity: Int(threadInfoCount)) { ptr in
                        thread_info(thread_list[j], thread_flavor_t(THREAD_BASIC_INFO), ptr, &threadInfoCount)
                    }
                }
                
                if infoResult == KERN_SUCCESS {
                    let isIdle = threadInfo.flags & Int32(TH_FLAGS_IDLE) != 0
                    if !isIdle {
                        totalCpuUsage += (Double(threadInfo.cpu_usage) / Double(TH_USAGE_SCALE)) * 100.0
                    }
                }
            }
            let size = vm_size_t(Int(thread_count) * MemoryLayout<thread_t>.stride)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: thread_list), size)
        }
        
        return round(totalCpuUsage * 10.0) / 10.0
    }

    nonisolated private func getSafeRAMUsage() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { ptr in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), ptr, &count)
            }
        }
        
        if result == KERN_SUCCESS {
            let footprintMb = Double(info.phys_footprint) / (1024.0 * 1024.0)
            return round(footprintMb * 10.0) / 10.0
        }
        return 0.0
    }

    private func updateThermalState() {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal:  thermalStateString = "Nominal"
        case .fair:     thermalStateString = "Fair"
        case .serious:  thermalStateString = "Serious"
        case .critical: thermalStateString = "Critical"
        @unknown default: thermalStateString = "Nominal"
        }
    }
}

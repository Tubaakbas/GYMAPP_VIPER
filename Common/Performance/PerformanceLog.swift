//
//  PerformanceLog.swift
//  GYMAPP_VIPER
//
//  Created by iOS-Lab10 on 21.04.2026.
//


// 📁 Yol: Common/Performance/PerformanceLog.swift

import Foundation

/// [THESIS: TELEMETRY DATA MODEL]
/// Donanım metriklerini güvenli ve asenkron (Sendable) olarak arka plana taşıyan model.
struct PerformanceLog: Identifiable, Sendable {
    
    var id: Double { timestamp }
    
    let timestamp: TimeInterval
    let cpuUsage: Double
    let rawRAM: Double
    let netRAM: Double
    let batteryLevel: Double
    let fps: Int
    let thermalState: String
    
    var formattedTime: String {
        return PerformanceLog.timeFormatter.string(
            from: Date(timeIntervalSince1970: timestamp)
        )
    }
    
    nonisolated private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm:ss"
        return f
    }()
}
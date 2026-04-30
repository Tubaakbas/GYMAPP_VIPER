//
//  ExportManager.swift
//  GYMAPP_VIPER
//
//  Created by iOS-Lab10 on 21.04.2026.
//


// 📁 Yol: Common/Performance/ExportManager.swift

import Foundation

/// [THESIS: CSV EXPORT PIPELINE]
/// Verileri UI thread'ini (MainActor) kilitlemeden arka planda işleyip CSV'ye dönüştüren yönetici.
final class ExportManager: @unchecked Sendable {
    
    static let shared = ExportManager()
    private init() {}
    
    func generateCSV(
        from logs: [PerformanceLog],
        testName: String,
        customSummary: String? = nil
    ) async throws -> URL? {
        
        guard !logs.isEmpty else { return nil }
        
        let rawDataForExport = logs.map { log in
            (
                time: log.formattedTime,
                cpu: log.cpuUsage,
                raw: log.rawRAM,
                net: log.netRAM,
                bat: log.batteryLevel,
                fps: log.fps,
                thermal: log.thermalState
            )
        }
        
        return try await Task.detached(priority: .background) {
            var rows: [String] = []
            rows.reserveCapacity(rawDataForExport.count + 10)
            
            let locale = Locale(identifier: "en_US")
            
            // ===== BAŞLIK =====
            rows.append("Timestamp,CPU(%),Raw_RAM(MB),Net_RAM(MB),Battery(%),FPS,Thermal_State")
            
            // ===== VERİLER =====
            for log in rawDataForExport {
                let rowStr = autoreleasepool { () -> String in
                    return [
                        log.time,
                        String(format: "%.2f", locale: locale, log.cpu),
                        String(format: "%.2f", locale: locale, log.raw),
                        String(format: "%.2f", locale: locale, log.net),
                        String(format: "%.1f", locale: locale, log.bat),
                        "\(log.fps)",
                        log.thermal
                    ].joined(separator: ",")
                }
                rows.append(rowStr)
            }
            
            // ===== İSTATİSTİK ÖZETİ =====
            rows.append("\n--- SUMMARY ---")
            let summaryString = Self.calculateSummary(from: rawDataForExport, locale: locale)
            rows.append(summaryString)
            
            if let customSummary = customSummary {
                rows.append("\n" + customSummary)
            }
            
            let csvContent = rows.joined(separator: "\n")
            let fileName = "\(testName)_\(Int(Date().timeIntervalSince1970)).csv"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            
            try csvContent.write(to: url, atomically: true, encoding: .utf8)
            return url
            
        }.value
    }
    
    nonisolated private static func calculateSummary(
        from data: [(time: String, cpu: Double, raw: Double, net: Double, bat: Double, fps: Int, thermal: String)],
        locale: Locale
    ) -> String {
        let cpu = data.map { $0.cpu }
        let raw = data.map { $0.raw }
        let net = data.map { $0.net }
        let fps = data.map { Double($0.fps) }
        
        func avg(_ v: [Double]) -> Double {
            v.isEmpty ? 0 : v.reduce(0, +) / Double(v.count)
        }
        
        func std(_ v: [Double]) -> Double {
            if v.count <= 1 { return 0 }
            let m = avg(v)
            let sumOfSquaredDifferences = v.map { pow($0 - m, 2) }.reduce(0, +)
            return sqrt(sumOfSquaredDifferences / Double(v.count - 1))
        }
        
        func formatStat(_ name: String, _ v: [Double]) -> String {
            let m = avg(v)
            let s = std(v)
            let minVal = v.min() ?? 0
            let maxVal = v.max() ?? 0
            return "\(name),\(String(format: "%.2f", locale: locale, m)),\(String(format: "%.2f", locale: locale, s)),\(String(format: "%.2f", locale: locale, minVal)),\(String(format: "%.2f", locale: locale, maxVal))"
        }
        
        return [
            "Metric,Average,StdDev,Min,Max",
            formatStat("CPU(%)", cpu),
            formatStat("Raw_RAM(MB)", raw),
            formatStat("Net_RAM(MB)", net),
            formatStat("FPS", fps)
        ].joined(separator: "\n")
    }
}
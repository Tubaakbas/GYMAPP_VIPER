import SwiftUI
import Combine

// 🌟 SWIFT 6 ÇÖZÜMÜ: Tüm UI güncellemelerini MainActor ile güvenceye aldık.
@MainActor
class PoseCameraPresenter: ObservableObject, PoseCameraInteractorDelegate {
    
    // UI Output
    @Published var displayTitle: String
    @Published var displayIcon: String
    @Published var currentReps: Int = 0
    @Published var remainingTime: Int = 60 // 1 Dakikalık Test
    @Published var poseStatusMessage: String = "Hazırlan..."
    @Published var statusColor: Color = .gray
    @Published var isAnalyzing: Bool = false
    @Published var isCompleted: Bool = false
    @Published var exportURL: URL? // CSV dosyasını paylaşmak için
    
    private var timer: Timer?
    var interactor: PoseCameraInteractor?
    
    init(exercise: ExerciseItem) {
        self.displayTitle = exercise.type.rawValue
        self.displayIcon = exercise.type.icon
    }
    
    // MARK: - View Komutları
    func onViewAppear() {
        // TEST BAŞLIYOR: Mikro-seviye (0.25sn aralıkla) takip
        PerformanceManager.shared.startMonitoring(type: .micro)
        interactor?.startSession()
    }
    
    func onViewDisappear() {
        PerformanceManager.shared.stopMonitoring()
        stopTimer()
        interactor?.stopCamera()
        currentReps = 0
        remainingTime = 60
        isCompleted = false
        isAnalyzing = false
        poseStatusMessage = "Hazırlan..."
        statusColor = .gray
    }
    
    func toggleAnalysis() {
        if isCompleted {
            // Yeniden Başla
            currentReps = 0
            remainingTime = 60
            isCompleted = false
            poseStatusMessage = "Hazırlan..."
            statusColor = .gray
            exportURL = nil // Yeni teste başlarken eski CSV linkini temizle
        }
        
        isAnalyzing.toggle()
        interactor?.isAnalyzing = isAnalyzing
        
        if isAnalyzing {
            startTimer()
            if poseStatusMessage == "Hazırlan..." || poseStatusMessage == "Duraklatıldı" {
                poseStatusMessage = "Başladı! Haydi!"
                statusColor = .green
            }
        } else {
            stopTimer()
            if !isCompleted {
                poseStatusMessage = "Duraklatıldı"
                statusColor = .gray
            }
        }
    }
    
    // MARK: - Sayaç (Timer) Mantığı
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            // SWIFT 6 ÇÖZÜMÜ: Timer arka planda kafasına göre çalışmasın diye UI thread'e kilitledik.
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if self.remainingTime > 0 {
                    self.remainingTime -= 1
                } else {
                    self.finishExercise()
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func finishExercise() {
        // 1. Mevcut Mantık ve UI Güncellemeleri
        stopTimer()
        isCompleted = true
        isAnalyzing = false
        interactor?.isAnalyzing = false
        poseStatusMessage = "SÜRE DOLDU! 🏆\nToplam: \(currentReps) Tekrar"
        statusColor = .purple
        
        // Titreşim (UX için önemli, kalıyor)
        HapticManager.shared.notification(type: .success)
        
        // 2. Performans İzlemeyi Durdur
        PerformanceManager.shared.stopMonitoring()
        
        Task {
            do {
                // 🌟 ÇÖZÜM: 'if let' ile URL'i güvenli bir şekilde unwrap ediyoruz (açıyoruz)
                if let url = try await ExportManager.shared.generateCSV(
                    from: PerformanceManager.shared.currentLogs,
                    testName: "PoseTest_VIPER"
                ) {
                    // İşlem başarılıysa MainActor ile UI değişkenini güncelle
                    await MainActor.run {
                        self.exportURL = url
                    }
                    // 'url' artık opsiyonel olmadığı için .absoluteString hatası vermez
                    print("VIPER Pose Testi CSV Hazır: \(url.absoluteString)")
                } else {
                    print("CSV oluşturuldu ancak URL alınamadı.")
                }
                
            } catch {
                print("CSV Hatası: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Interactor'dan Gelen Veriler (Delegate)
    func didUpdateRepetition() {
        currentReps += 1
        HapticManager.shared.notification(type: .success)
    }
    
    // 🌟 SENİN DOĞRU MANTIK: Interactor UI Rengini bilmez, Presenter çevirir!
    func didDetectAction(message: String, colorMessage: String) {
        self.poseStatusMessage = message
        switch colorMessage {
        case "blue": self.statusColor = .blue
        case "green": self.statusColor = .green
        case "yellow": self.statusColor = .yellow
        default: self.statusColor = .gray
        }
    }
}

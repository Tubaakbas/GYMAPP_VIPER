import Foundation
import Vision
@preconcurrency import AVFoundation
// 🌟 DİKKAT: "import SwiftUI" SİLİNDİ! Interactor'ın UI ile işi olmaz.

@MainActor
protocol PoseCameraInteractorDelegate: AnyObject {
    func didUpdateRepetition()
    // 🌟 DİKKAT: Color objesi yerine tekrar String'e döndük. (Presenter bunu Color'a çevirecek)
    func didDetectAction(message: String, colorMessage: String)
}

@MainActor
final class PoseCameraInteractor: NSObject, @unchecked Sendable, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    weak var delegate: PoseCameraInteractorDelegate?
    private let targetExercise: ExerciseItem
    
    var isAnalyzing: Bool = false
    private var isReadyForRep: Bool = false
    
    // MARK: - Donanım Değişkenleri
    nonisolated let captureSession = AVCaptureSession()
    nonisolated private let videoOutput = AVCaptureVideoDataOutput()
    nonisolated private let sessionQueue = DispatchQueue(label: "com.gymapp.sessionQueue")
    nonisolated private let videoQueue = DispatchQueue(label: "com.gymapp.videoQueue")
    
    init(exercise: ExerciseItem) {
        self.targetExercise = exercise
        super.init()
        self.videoOutput.setSampleBufferDelegate(self, queue: self.videoQueue)
    }
    
    // MARK: - Kamera Yönetimi
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, !self.captureSession.isRunning else { return }
            
            self.captureSession.beginConfiguration()
            if self.captureSession.canSetSessionPreset(.high) { self.captureSession.sessionPreset = .high }
            
            self.captureSession.inputs.forEach { self.captureSession.removeInput($0) }
            self.captureSession.outputs.forEach { self.captureSession.removeOutput($0) }
            
            guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let videoInput = try? AVCaptureDeviceInput(device: videoDevice) else { return }
            
            if self.captureSession.canAddInput(videoInput) { self.captureSession.addInput(videoInput) }
            if self.captureSession.canAddOutput(self.videoOutput) { self.captureSession.addOutput(self.videoOutput) }
            
            self.captureSession.commitConfiguration()
            self.captureSession.startRunning()
        }
    }
    
    func stopCamera() {
        sessionQueue.async { [weak self] in
            if self?.captureSession.isRunning == true {
                self?.captureSession.stopRunning()
            }
        }
    }
    
    // MARK: - Vision Analizi
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        autoreleasepool {
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
            let localPoseRequest = VNDetectHumanBodyPoseRequest()
            let requestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
            
            do {
                try requestHandler.perform([localPoseRequest])
                if let observation = localPoseRequest.results?.first {
                    Task { @MainActor in
                        self.processObservation(observation)
                    }
                }
            } catch {
                print("Vision Analiz Hatası: \(error.localizedDescription)")
            }
        }
    }
    
    private func processObservation(_ observation: VNHumanBodyPoseObservation) {
        guard isAnalyzing else { return }
        
        if targetExercise.type == .punch {
            analyzePunch(observation)
        } else if targetExercise.type == .bicepCurl {
            analyzeBicepCurl(observation)
        }
    }
    
    // MARK: - Egzersiz Algoritmaları
    private func analyzePunch(_ observation: VNHumanBodyPoseObservation) {
        do {
            let shoulder = try observation.recognizedPoint(.rightShoulder)
            let elbow = try observation.recognizedPoint(.rightElbow)
            let wrist = try observation.recognizedPoint(.rightWrist)
            guard shoulder.confidence > 0.3, elbow.confidence > 0.3, wrist.confidence > 0.3 else { return }
            
            let angle = PoseCalculator.calculateAngle(joint1: shoulder.location, joint2: elbow.location, joint3: wrist.location)
            
            let isGuard = angle < 100
            let isPunch = angle > 160
            
            // 🌟 DİKKAT: .blue gibi SwiftUI renkleri yerine "blue" String'ini yolluyoruz.
            if isGuard {
                isReadyForRep = true
                delegate?.didDetectAction(message: "Gardını Al", colorMessage: "blue")
            } else if isPunch && isReadyForRep {
                isReadyForRep = false
                delegate?.didUpdateRepetition()
                delegate?.didDetectAction(message: "GÜM!", colorMessage: "green")
            } else if isReadyForRep {
                delegate?.didDetectAction(message: "Devam...", colorMessage: "yellow")
            }
        } catch {}
    }
    
    private func analyzeBicepCurl(_ observation: VNHumanBodyPoseObservation) {
        do {
            let shoulder = try observation.recognizedPoint(.rightShoulder)
            let elbow = try observation.recognizedPoint(.rightElbow)
            let wrist = try observation.recognizedPoint(.rightWrist)
            guard shoulder.confidence > 0.3, elbow.confidence > 0.3, wrist.confidence > 0.3 else { return }
            
            let angle = PoseCalculator.calculateAngle(joint1: shoulder.location, joint2: elbow.location, joint3: wrist.location)
            
            let isStraight = angle > 150
            let isCurled = angle < 90
            
            // 🌟 DİKKAT: .blue gibi SwiftUI renkleri yerine "blue" String'ini yolluyoruz.
            if isStraight {
                isReadyForRep = true
                delegate?.didDetectAction(message: "Kolu Sal", colorMessage: "blue")
            } else if isCurled && isReadyForRep {
                isReadyForRep = false
                delegate?.didUpdateRepetition()
                delegate?.didDetectAction(message: "Süper!", colorMessage: "green")
            } else if isReadyForRep {
                delegate?.didDetectAction(message: "Devam...", colorMessage: "yellow")
            }
        } catch {}
    }
}

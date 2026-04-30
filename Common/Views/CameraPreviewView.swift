import SwiftUI
import AVFoundation

// MARK: - 1. Best Practice: Otomatik Boyutlanan Özel UIView
/// AVCaptureVideoPreviewLayer'ı manuel olarak ekleyip boyutlandırmak yerine,
/// UIView'in temel katmanını (layer) doğrudan bir video katmanı yapıyoruz.
/// Böylece frame hesaplamaya (UIScreen.main vb.) gerek kalmaz, kendi kendini boyutlandırır.
class VideoPreviewView: UIView {
    override class var layerClass: AnyClass {
        return AVCaptureVideoPreviewLayer.self
    }
    
    var videoPreviewLayer: AVCaptureVideoPreviewLayer {
        return layer as! AVCaptureVideoPreviewLayer
    }
}

// MARK: - 2. SwiftUI Köprüsü (UIViewRepresentable)
struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> VideoPreviewView {
        let view = VideoPreviewView()
        // Arka planı siyah yapıyoruz ki kamera açılana kadar şık dursun
        view.backgroundColor = .black
        
        // Otomatik boyutlanan katmana session'ı veriyoruz
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        
        return view
    }
    
    func updateUIView(_ uiView: VideoPreviewView, context: Context) {
        // Otomatik boyutlandırma kullandığımız için frame güncellemesine gerek kalmadı!
    }
}

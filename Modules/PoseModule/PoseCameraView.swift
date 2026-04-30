import SwiftUI
import AVFoundation

struct PoseCameraView: View {
    @ObservedObject var presenter: PoseCameraPresenter
    
    var body: some View {
        ZStack {
            // Kamera Arka Planı
            if let session = presenter.interactor?.captureSession {
                CameraPreviewView(session: session)
                    .edgesIgnoringSafeArea(.all)
            }
            
            VStack {
                // ÜST BAR: İkon, İsim, Tekrar ve Süre
                HStack {
                    Image(systemName: presenter.displayIcon)
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                        .padding()
                        .background(presenter.statusColor)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading) {
                        Text(presenter.displayTitle)
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                        
                        Text("Tekrar: \(presenter.currentReps)")
                            .font(.title)
                            .fontWeight(.heavy)
                            .foregroundColor(.yellow)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("SÜRE")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("\(presenter.remainingTime)")
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundColor(presenter.remainingTime <= 10 ? .red : .green)
                    }
                    .padding(.trailing, 10)
                }
                .padding(.top, 50)
                .padding(.horizontal)
                .background(LinearGradient(colors: [.black.opacity(0.8), .clear], startPoint: .top, endPoint: .bottom))
                
                Spacer()
                
                // ORTA BİLGİ MESAJI
                if presenter.isAnalyzing || presenter.isCompleted {
                    Text(presenter.poseStatusMessage)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding()
                        .background(presenter.statusColor.opacity(0.8))
                        .cornerRadius(20)
                }
                
                Spacer()
                
                // ALT BÖLÜM: Butonlar
                VStack(spacing: 20) {
                    
                    // 1. Oynat / Durdur / Yeniden Başla Butonu
                    Button(action: {
                        withAnimation { presenter.toggleAnalysis() }
                    }) {
                        ZStack {
                            Circle()
                                .fill(presenter.isAnalyzing ? Color.red : (presenter.isCompleted ? Color.purple : Color.green))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: presenter.isCompleted ? "arrow.counterclockwise" : (presenter.isAnalyzing ? "stop.fill" : "play.fill"))
                                .font(.largeTitle)
                                .foregroundColor(.white)
                        }
                    }
                    
                    // 2. 🌟 EKLENEN KISIM: Test bitince ortaya çıkan Paylaş Butonu
                    if presenter.isCompleted, let csvURL = presenter.exportURL {
                        ShareLink(item: csvURL) {
                            HStack {
                                Image(systemName: "square.and.arrow.up.fill")
                                Text("Performans Verilerini Paylaş (CSV)")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 24)
                            .background(Color.blue)
                            .cornerRadius(25)
                            .shadow(color: .blue.opacity(0.5), radius: 10, x: 0, y: 5)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear { presenter.onViewAppear() }
        .onDisappear { presenter.onViewDisappear() }
        .navigationBarTitleDisplayMode(.inline)
    }
}

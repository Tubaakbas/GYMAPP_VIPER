import SwiftUI

struct LoginView<P: AnyAuthPresenter>: View {
    
    @StateObject var presenter: P
    
    var body: some View {
        Group {
            // Yönlendirme Kontrolü
            if let nextView = (presenter as? AuthPresenter)?.currentView {
                nextView
            } else {
                ZStack {
                    // MARK: - Arka Plan
                    GeometryReader { geometry in
                        AsyncImage(url: URL(string: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=1470&auto=format&fit=crop")) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: geometry.size.width, height: geometry.size.height)
                                    .overlay(Color.black.opacity(0.6))
                            } else {
                                Color.black
                            }
                        }
                    }
                    .edgesIgnoringSafeArea(.all)
                    
                    VStack(spacing: 25) {
                        
                        // Logo
                        VStack(spacing: 10) {
                            Image(systemName: "dumbbell.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.orange)
                            
                            Text("GYM")
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .tracking(2)
                        }
                        .padding(.bottom, 40)
                        
                        // E-posta
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.gray)
                                .frame(width: 20)
                            // 🌟 PRESENTER KULLANILIYOR
                            TextField("E-posta Adresi", text: $presenter.email)
                                .foregroundColor(.black)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 30)
                        
                        // Şifre
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.gray)
                                .frame(width: 20)
                            // 🌟 PRESENTER KULLANILIYOR
                            SecureField("Şifre", text: $presenter.password)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 30)
                        
                        if !presenter.errorMessage.isEmpty {
                            Text(presenter.errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .fontWeight(.bold)
                                .padding(.horizontal, 30)
                                .multilineTextAlignment(.center)
                        }
                        
                        // Buton
                        Button(action: {
                            presenter.login()
                        }) {
                            if presenter.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(gradient: Gradient(colors: [Color.orange, Color.red]), startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(12)
                            } else {
                                Text("GİRİŞ YAP")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(gradient: Gradient(colors: [Color.orange, Color.red]), startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: .orange.opacity(0.5), radius: 10, x: 0, y: 5)
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, presenter.errorMessage.isEmpty ? 10 : 0)
                        .disabled(presenter.isLoading)
                        
                        Spacer()
                        
                        Text("Henüz üye değil misiniz? Yönetici ile iletişime geçin.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.bottom, 30)
                    }
                    
                    // =========================================================
                    // 🌟 YENİ EKLENEN KISIM: ROZETİ EKRANIN ALTINA YERLEŞTİRİYORUZ
                    // =========================================================
                    VStack {
                        Spacer()
                        LaunchMetricsBadge()
                            .padding(.bottom, 60) // Metnin altında veya üstünde düzgün durması için hizalandı
                    }
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("UserLoggedOut"))) { _ in
            if let authPresenter = presenter as? AuthPresenter {
                withAnimation(.easeInOut) {
                    authPresenter.currentView = nil
                    authPresenter.email = "@gmail.com"
                    authPresenter.password = "123456"
                    authPresenter.errorMessage = ""
                }
            }
        }
        // =========================================================
        // 🌟 YENİ EKLENEN KISIM: EKRAN GÖRÜNDÜĞÜ AN COLD START SÜRESİNİ DURDUR
        // =========================================================
        .onAppear {
            LaunchPerformanceManager.shared.markColdStartEnd()
        }
    }
}

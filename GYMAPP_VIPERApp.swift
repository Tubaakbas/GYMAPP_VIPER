import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct GYMAPP_VIPERApp: App {
    
    // 🌟 DELEGATE ADAPTÖRÜ EKLENDİ
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // 🌟 1. Arka plan/Ön plan geçişlerini dinlemek için (HOT START İÇİN)
    @Environment(\.scenePhase) private var scenePhase
    
    // MARK: - Global Persistence States
    @State private var isUserLoggedIn: Bool? = nil
    @State private var userRole: String? = nil
    
    // 🌟 2. Uygulama İLK açıldığında (COLD START) zamanlayıcıyı başlatır
    init() {
        LaunchPerformanceManager.shared.appStarted()
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                // 1. Durum: Kullanıcı Oturum Açmışsa
                if isUserLoggedIn == true {
                    switch userRole {
                    case "admin":
                        AdminRouter.createModule()
                        
                    case "trainer":
                        TrainerRouter.createModule()
                        
                    case "student":
                        StudentRouter.createModule()
                        
                    default:
                        // Rol henüz gelmemişse veya hatalıysa bekleme ekranı
                        VStack(spacing: 20) {
                            ProgressView()
                            Text("Yetkiler Doğrulanıyor...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                // 2. Durum: Oturum Açılmamışsa
                } else if isUserLoggedIn == false {
                    AuthRouter.createModule() // <-- LoginView'ın açıldığı yer
                    
                // 3. Durum: Firebase Henüz Cevap Vermemişse (Splash/Loading)
                } else {
                    VStack {
                        Image(systemName: "dumbbell.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        ProgressView()
                    }
                }
            }
            // MARK: - Global Auth State Listener
            .onAppear {
                /// Firebase'in oturum değişikliği sinyalini (Broadcast) dinler.
                _ = Auth.auth().addStateDidChangeListener { _, user in
                    if let user = user {
                        fetchUserRoleAndVerify(uid: user.uid)
                    } else {
                        print("Oturum başarıyla kapatıldı")
                        withAnimation(.easeInOut) {
                            self.isUserLoggedIn = false
                            self.userRole = nil
                        }
                    }
                }
            }
        }
        // 🌟 3. Arka plandan uyanmayı (HOT START) dinleyen blok
        .onChange(of: scenePhase) { oldValue, newValue in
            if oldValue == .background && newValue == .inactive {
                LaunchPerformanceManager.shared.appIsWakingUp()
            } else if newValue == .active {
                LaunchPerformanceManager.shared.hotStartDetected()
            }
        }
    }
    
    // MARK: - Private Business Logic (Authorization)
    
    private func fetchUserRoleAndVerify(uid: String) {
        let db = Firestore.firestore()
        db.collection("users").document(uid).getDocument { snapshot, error in
            
            Task { @MainActor in
                if let user = try? snapshot?.data(as: AppUser.self) {
                    let roleString = user.role.rawValue.lowercased()
                    print("Giriş Başarılı! Rol: \(roleString)")
                    
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        self.userRole = user.role.rawValue.lowercased()
                        self.isUserLoggedIn = true
                    }
                } else {
                    print("Güvenlik Uyarısı: Rol doğrulanamadı.")
                    try? Auth.auth().signOut()
                    
                    withAnimation(.easeInOut) {
                        self.isUserLoggedIn = false
                        self.userRole = nil
                    }
                }
            }
        }
    }
}

import SwiftUI
import FirebaseAuth

/**
 * @FILE: AdminDashboardView.swift
 * @ROLE: View (VIPER Layer)
 */
struct AdminDashboardView<P>: View where P: AnyAdminPresenter, P: ObservableObject {
    
    // MARK: - Dependencies
    @StateObject var presenter: P
    
    // MARK: - State
    @State private var isShowingAddSheet = false
    @Namespace private var animation
    
    // ==========================================
    // TEST İÇİN EKLENEN DURUMLAR (STATE)
    // ==========================================
    @State private var isTesting = false
    @State private var testStatus = "Test Hazır"
    @State private var exportURL: URL?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    customTabBar
                    
                    // EST BUTONU VE PAYLAŞ KONTROL PANELİ
                    testControlPanel
                    
                    contentView
                }
                .searchable(text: $presenter.searchText, prompt: "Ara...")
                .disableAutocorrection(true)
                
                floatingToast
            }
            .navigationTitle("Admin Paneli")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .sheet(isPresented: $isShowingAddSheet) { addSheetContent }
            .onAppear { presenter.loadData() }
        }
    }
    
    // MARK: - View Components
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            TabButton(title: "Öğrenciler",
                      tabIndex: 0,
                      currentTab: $presenter.selectedTab,
                      animation: animation,
                      activeColor: .softOrange)
            TabButton(title: "Eğitmenler",
                      tabIndex: 1, currentTab: $presenter.selectedTab,
                      animation: animation,
                      activeColor: .softOrange)
        }
        .padding(5)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
    
    // ==========================================
    // 🌟 TEST KONTROL PANELİ GÖRÜNÜMÜ
    // ==========================================
    @ViewBuilder
    private var testControlPanel: some View {
        // 🌟 BUNU EKLE: Sadece Eğitmenler sekmesinde (1) göster
        if presenter.selectedTab == 1 {
            VStack {
                if isTesting {
                    Text("🤖 \(testStatus)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                        .padding(.vertical, 8)
                } else {
                    Button(action: startAutomatedTest) {
                        Text("VIPER Performans Testini Başlat")
                            .font(.footnote)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(Color.orange)
                            .cornerRadius(8)
                    }
                    .padding(.vertical, 5)
                    
                    if let url = exportURL {
                        ShareLink(item: url) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("CSV'yi Paylaş")
                            }
                            .font(.footnote)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(Color.green)
                            .cornerRadius(8)
                        }
                        .padding(.bottom, 5)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        if presenter.isLoading {
            ProgressView("Yükleniyor...")
                .frame(maxHeight: .infinity)
        } else if presenter.filteredUsers.isEmpty {
            EmptyStateView(isSearchActive: !presenter.searchText.isEmpty)
        } else {
            userList
        }
    }
    
    private var userList: some View {
        // TEST İÇİN: SCROLLVIEW READER EKLENDİ
        ScrollViewReader { proxy in
            List {
                ForEach(presenter.filteredUsers) { user in
                    ZStack {
                        UserCard(user: user, accentColor: .softOrange)
                        
                        NavigationLink(destination: SharedUserDetailView(
                            user: user,
                            isAdmin: true,
                            onSaveNewDate: { newDate in
                                if let userId = user.id, let adminPresenter = presenter as? AdminPresenter {
                                    adminPresenter.updateSubscriptionDate(userId: userId, newDate: newDate)
                                }
                            }
                        )) {
                            EmptyView()
                        }
                        .opacity(0)
                    }
                    .id(user.id) //  Robot parmağın kartı bulabilmesi için şart!
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }
                .onDelete(perform: deleteAction)
            }
            .listStyle(PlainListStyle())
            // TEST İÇİN: iOS 17 Uyumlu (oldValue, newValue) Dinleyici
            .onChange(of: isTesting) { oldValue, newValue in
                if newValue {
                    runAutoScrollScenario(proxy: proxy)
                }
            }
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: { isShowingAddSheet = true }) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.softOrange)
            }
        }
        
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: { presenter.signOut() }) {
                HStack(spacing: 5) {
                    Image(systemName: "power")
                    Text("Çıkış")
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .foregroundColor(.red)
                .padding(.vertical, 5)
                .padding(.horizontal, 10)
            }
        }
    }
    
    @ViewBuilder
    private var addSheetContent: some View {
        Group {
            if presenter.selectedTab == 0 {
                AddStudentView(presenter: presenter as! AdminPresenter)
            } else {
                AddTrainerView(presenter: presenter as! AdminPresenter)
            }
        }
    }
    
    @ViewBuilder
    private var floatingToast: some View {
        if presenter.showToast {
            VStack {
                Spacer()
                HStack {
                    Image(systemName: "info.circle.fill")
                    Text(presenter.toastMessage)
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(Color.black.opacity(0.8))
                .cornerRadius(25)
                .padding(.bottom, 50)
            }
            .transition(.scale)
            .zIndex(1)
        }
    }
    
    // MARK: - Logic Delegation
    
    private func deleteAction(at offsets: IndexSet) {
        guard let index = offsets.first else { return }
        let userToDelete = presenter.filteredUsers[index]
        
        if let id = userToDelete.id {
            presenter.deleteUser(userId: id, role: userToDelete.role)
        }
    }
    
    // =========================================================================
    // MARK: - STRESS TEST (PERFORMANS TESTİ) FONKSİYONLARI
    // =========================================================================
    
    private func startAutomatedTest() {
        exportURL = nil // Önceki testi temizle ki paylaş butonu baştan gizlensin
        
        // 1. Veriyi hazırla (VIPER Presenter üzerinden Interactor'ı tetikliyor)
        presenter.startStressTest()
        
        // 2. Metrik toplamayı başlat
        PerformanceManager.shared.startMonitoring(type: .macro)
        
        // 3. Robot parmağı tetikle
        isTesting = true
    }
    
    private func runAutoScrollScenario(proxy: ScrollViewProxy) {
        Task {
            let items = presenter.filteredUsers
            let count = items.count
            guard count > 0 else { return }
            
            // FAZ 1: İnsansı Kaydırma (5'er 5'er atlayarak normal hızda)
            let step = 5
            for i in stride(from: 0, to: count, by: step) {
                if !isTesting { break }
                self.testStatus = "Aşağı Kaydırılıyor... (\(i)/1000)"
                
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo(items[i].id, anchor: .bottom)
                }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            
            // FAZ 2: Geri Dönüş (Başa Doğru Kaydırma Stresi)
            if isTesting {
                self.testStatus = "Başa Dönülüyor..."
                
                // Tek bir ışınlanma yerine, geriye doğru 10'ar 10'ar hızlıca kayarak çıkıyoruz
                let stepBack = 20
                for i in stride(from: count - 1, through: 0, by: -stepBack) {
                    if !isTesting { break }
                    
                    withAnimation(.easeOut(duration: 0.1)) {
                        proxy.scrollTo(items[i].id, anchor: .top)
                    }
                    // Geri dönüşü ileri gidişten biraz daha hızlı yapıyoruz (0.15 saniye)
                    try? await Task.sleep(nanoseconds: 150_000_000)
                }
                
                // En son 1. elemana tam oturduğundan emin oluyoruz
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo(items.first?.id, anchor: .top)
                }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            
            // TEST BİTİŞİ
            if isTesting {
                finalizeTest()
            }
        }
    }
    
    private func finalizeTest() {
        PerformanceManager.shared.stopMonitoring()
        isTesting = false
        self.testStatus = "Test Tamamlandı!"
        
        // Sistemi gerçek verilerle eski haline döndür (Presenter -> Interactor)
        presenter.endStressTest()
        
        // Arka planda CSV'yi oluştur ve paylaş butonunu çıkar
        Task {
            do {
                let url = try await ExportManager.shared.generateCSV(
                    from: PerformanceManager.shared.currentLogs,
                    testName: "Admin_VIPER_ScrollTest" // VIPER isimli CSV
                )
                await MainActor.run {
                    self.exportURL = url
                }
                print("CSV Başarıyla Oluşturuldu: \(String(describing: url))")
            } catch {
                print("Export Hatası: \(error)")
            }
        }
    }
}

// MARK: - THEME COLORS
extension Color {
    static let softOrange = Color(red: 1.0, green: 0.7, blue: 0.4)
}

// MARK: - EMPTY STATE VIEW
struct EmptyStateView: View {
    let isSearchActive: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: isSearchActive ? "magnifyingglass" : "trophy.fill")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.3))
            
            Text(isSearchActive ? "Sonuç Yok" : "Kayıt Bulunamadı")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.gray)
        }
        .frame(maxHeight: .infinity)
    }
}

// MARK: - USER CARD
struct UserCard: View {
    let user: AppUser
    let accentColor: Color
    
    var body: some View {
        let isStudent = user.studentDetails != nil
        
        HStack(spacing: 15) {
            ZStack {
                Circle().fill(accentColor.opacity(0.1)).frame(width: 50, height: 50)
                Image(systemName: isStudent ? "person.fill" : "dumbbell.fill")
                    .foregroundColor(accentColor)
                    .font(.system(size: 20))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.fullName).font(.headline).foregroundColor(.primary)
                Text(user.email).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            
            if let studentDetails = user.studentDetails {
                if !studentDetails.paymentStatus {
                    Text("Ödeme\nBekliyor")
                        .font(.caption2).fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 4).padding(.horizontal, 8)
                        .background(Color.yellow.opacity(0.2))
                        .foregroundColor(.red)
                        .cornerRadius(8)
                }
                else if let date = studentDetails.subscriptionEndDate {
                    let isActive = date > Date()
                    Text(isActive ? "Aktif" : "Süresi Bitti")
                        .font(.caption2).fontWeight(.bold)
                        .padding(.vertical, 4).padding(.horizontal, 8)
                        .background(isActive ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                        .foregroundColor(isActive ? .green : .red)
                        .cornerRadius(8)
                }
            }
            else if let branch = user.trainerBranch {
                Text(branch).font(.caption).fontWeight(.semibold)
                    .padding(6).background(Color.gray.opacity(0.1)).cornerRadius(6)
            }
            
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.gray.opacity(0.5))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - TAB BUTTON
struct TabButton: View {
    var title: String
    var tabIndex: Int
    @Binding var currentTab: Int
    var animation: Namespace.ID
    var activeColor: Color
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                currentTab = tabIndex
            }
        }) {
            ZStack {
                if currentTab == tabIndex {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(activeColor)
                        .matchedGeometryEffect(id: "TAB_BACKGROUND", in: animation)
                        .shadow(color: activeColor.opacity(0.3), radius: 5, x: 0, y: 3)
                }
                Text(title)
                    .fontWeight(.bold)
                    .foregroundColor(currentTab == tabIndex ? .white : .gray)
                    .padding(.vertical, 12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
        }
    }
}

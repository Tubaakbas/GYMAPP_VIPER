import SwiftUI

// MARK: - Student Main View
/// Öğrenci modülünün ana yönetim ekranı.
/// Alt menü (TabView) aracılığıyla Dashboard ve Profil arasında geçişi sağlar.
struct StudentMainView<P: AnyStudentPresenter>: View {
    
    // MARK: - VIPER Dependencies
    /// Tüm öğrenci ekranları aynı Presenter instance'ını paylaşabilir
    /// veya Router her birine ayrı sağlayabilir. (Shared Presenter logic)
    @StateObject var presenter: P
    
    var body: some View {
        TabView {
            // MARK: - 1. Sekme: Ders Programı
            StudentDashboardView(presenter: presenter)
                .tabItem {
                    Label("Dersler", systemImage: "calendar")
                }
            
            // MARK: - 2. YENİ SEKME: ANTRENMAN
            // Buraya senin gönderdiğin PoseAnalysis projesindeki liste görünümünü çağırıyoruz.
            ExerciseListView()
                .tabItem {
                    Label("Antrenman", systemImage: "figure.run")
                }
            
            // MARK: - 3. Sekme: Profilim
            StudentProfileView(presenter: presenter)
                .tabItem {
                    Label("Profilim", systemImage: "person.fill")
                }
        }
        // Seçili sekme rengini markana (Örn: Mavi) göre özelleştirebilirsin
        .accentColor(.blue)
        // Ekran her açıldığında temel verileri yükle
        .onAppear {
            presenter.fetchInitialData()
        }
    }
}

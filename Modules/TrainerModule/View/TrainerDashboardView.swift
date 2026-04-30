import SwiftUI

struct TrainerDashboardView<P: AnyTrainerPresenter>: View {
    // MARK: - VIPER Dependencies
    @StateObject var presenter: P
    
    // MARK: - UI States
    @State private var showAddClassSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // MARK: - Arka Plan
                Color(UIColor.systemGroupedBackground)
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    if presenter.isLoading {
                        ProgressView("Program Yükleniyor...")
                            .tint(.purple)
                            .frame(maxHeight: .infinity)
                    } else if presenter.classes.isEmpty {
                        // MARK: - Boş Ekran Tasarımı
                        VStack(spacing: 20) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 70))
                                .foregroundColor(.purple.opacity(0.4))
                            Text("Henüz ders planlamadın.")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        // MARK: - Ders Listesi
                        List {
                            ForEach(presenter.classes) { gymClass in
                                ZStack {
                                    ClassCard(gymClass: gymClass)
                                    
                                    if let router = presenter.router {
                                        NavigationLink(destination: router.navigateToClassDetail(gymClass: gymClass, presenter: presenter)) {
                                            EmptyView()
                                        }
                                        .opacity(0)
                                    }
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                
                                // 🌟 YENİ STANDART: Modern Swipe Actions
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        presenter.deleteClass(gymClass)
                                    } label: {
                                        Label("Sil", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .listStyle(PlainListStyle())
                        .refreshable {
                            presenter.fetchMyClasses()
                        }
                    }
                }
                
                if presenter.showToast {
                    ErrorToastView(message: presenter.toastMessage)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(1)
                }
            }
            .navigationTitle("Ders Programım")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Sol Üst: Çıkış
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { presenter.signOut() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "power")
                            Text("Çıkış").font(.caption).bold()
                        }
                        .foregroundColor(.red)
                    }
                }
                
                // Sağ Üst: Yeni Ders
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddClassSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.purple)
                    }
                }
            }
            .onAppear {
                presenter.fetchMyClasses()
            }
            .sheet(isPresented: $showAddClassSheet) {
                AddClassView(presenter: presenter)
            }
        }
    }
}



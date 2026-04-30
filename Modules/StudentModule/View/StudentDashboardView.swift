import SwiftUI

// MARK: - Student Dashboard View
/// Öğrencilerin açık dersleri gördüğü ve kayıt olduğu ana ekran.
struct StudentDashboardView<P: AnyStudentPresenter>: View {
    
    // MARK: - VIPER Dependencies
    /// İş mantığını yöneten Presenter katmanı
    @StateObject var presenter: P
    
    var body: some View {
        NavigationView {
            ZStack {
                // MARK: - Arka Plan
                Color(UIColor.systemGroupedBackground)
                    .edgesIgnoringSafeArea(.all)
                
                if presenter.isLoading {
                    ProgressView("Dersler Yükleniyor...")
                        .frame(maxHeight: .infinity)
                } else if presenter.availableClasses.isEmpty {
                    // MARK: - Boş Ekran Durumu (Empty State)
                    VStack(spacing: 20) {
                        Image(systemName: "figure.mind.and.body")
                            .font(.system(size: 70))
                            .foregroundColor(.blue.opacity(0.5))
                        Text("Şu An Açık Ders Yok.")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        Text("Kendi Antrenmanını Yapabilirsin!")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    // MARK: - Ders Listesi
                    List {
                        ForEach(presenter.availableClasses) { gymClass in
                            StudentClassRow(
                                gymClass: gymClass,
                                presenter: presenter,
                                currentUserId: presenter.currentUser?.id ?? ""
                            )
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                    }
                    .listStyle(PlainListStyle())
                    .refreshable {
                        presenter.fetchInitialData()
                    }
                }
                
                // MARK: - Toast Mesajı Overlay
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
                    .transition(.move(edge: .bottom))
                    .animation(.spring(), value: presenter.showToast)
                    .zIndex(1) // Toast'un her zaman en üstte kalmasını sağlar
                }
            }
            .navigationTitle("Ders Programı")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // Ekran açıldığında güncel verileri çek
                presenter.fetchInitialData()
            }
        }
    }
}

// MARK: - Ders Satırı (Row) Bileşeni
/// Listenin içindeki her bir dersin özel kart tasarımı.
struct StudentClassRow<P: AnyStudentPresenter>: View {
    let gymClass: GymClass
    @ObservedObject var presenter: P
    let currentUserId: String
    
    var body: some View {
        let isExpired = Date() >= gymClass.date.addingTimeInterval(3600)
        
        HStack(spacing: 15) {
            // MARK: - Tarih Kutusu
            VStack {
                Text(gymClass.date.formatted(.dateTime.hour().minute()))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(isExpired ? .gray : .blue)
                
                Text(gymClass.date.formatted(.dateTime.day().month()))
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .frame(width: 70, height: 70)
            .background(isExpired ? Color.gray.opacity(0.1) : Color.blue.opacity(0.1))
            .cornerRadius(12)
            
            // MARK: - Ders ve Eğitmen Bilgisi
            VStack(alignment: .leading, spacing: 5) {
                // 'title' yerine senin modelindeki 'className' kullanıldı
                Text(gymClass.title)
                    .font(.headline)
                    .foregroundColor(isExpired ? .gray : .primary)
                
                HStack(spacing: 4) {
                    Image(systemName: "person.fill")
                        .font(.caption2)
                    // 'instructorName' yerine senin modelindeki 'trainerName' kullanıldı
                    Text(gymClass.instructorName)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.gray)
                
                Text("\(gymClass.enrolledStudents.count)/\(gymClass.capacity) Kişi")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer(minLength: 10)
            
            // MARK: - Durumlar ve Butonlar
            let isEnrolled = gymClass.enrolledStudents.contains(currentUserId)
            let hasConflict = presenter.hasTimeConflict(with: gymClass, userId: currentUserId)
            let isFull = gymClass.enrolledStudents.count >= gymClass.capacity
            
            if isExpired {
                Text("Süresi Bitti")
                    .font(.caption)
                    .fontWeight(.bold)
                    .frame(width: 85)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.gray)
                    .cornerRadius(8)
            } else {
                if isEnrolled {
                    Button(action: {
                        if let classId = gymClass.id {
                            presenter.leaveClass(classId: classId)
                        }
                    }) {
                        Text("Ayrıl")
                            .font(.caption)
                            .fontWeight(.bold)
                            .frame(width: 85)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                } else {
                    Button(action: {
                        if let classId = gymClass.id {
                            presenter.joinClass(classId: classId)
                        }
                    }) {
                        Text(hasConflict ? "Çakışıyor" : (isFull ? "Dolu" : "Katıl"))
                            .font(.caption)
                            .fontWeight(.bold)
                            .frame(width: 85)
                            .padding(.vertical, 8)
                            .background((isFull || hasConflict) ? Color.gray.opacity(0.2) : Color.blue)
                            .foregroundColor((isFull || hasConflict) ? .gray : .white)
                            .cornerRadius(8)
                    }
                    .disabled(isFull || hasConflict)
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .opacity(isExpired ? 0.5 : 1.0)
    }
}

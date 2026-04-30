import SwiftUI

struct AddClassView<P: AnyTrainerPresenter>: View {
    // Modern kapatma yöntemi
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var presenter: P // 🌟 VIPER Bağımlılığı
    
    // MARK: - Local UI States
    @State private var selectedActivity = "Pilates"
    @State private var classDate = Date()
    @State private var capacity = 15
    
    // Eğitmenin verebileceği dersler
    private let activities = ["Fitness", "Pilates", "Yoga", "Kick Boks", "Zumba", "CrossFit", "Yüzme", "Spinning", "Fonksiyonel Antrenman"]
    
    var body: some View {
        NavigationView {
            Form {
                // MARK: - Ders Bilgileri Section
                Section(header: Text("Ders Bilgileri")) {
                    Picker("Ders Tipi", selection: $selectedActivity) {
                        ForEach(activities, id: \.self) { activity in
                            Text(activity).tag(activity)
                        }
                    }
                    .pickerStyle(.menu)
                    .accentColor(.purple)
                    
                    DatePicker("Tarih ve Saat", selection: $classDate, in: Date()...)
                        .datePickerStyle(.graphical)
                        .accentColor(.purple)
                }
                
                // MARK: - Kontenjan Section
                Section(header: Text("Kontenjan: \(capacity) Kişi")) {
                    Stepper("Kişi Sayısı", value: $capacity, in: 1...50)
                }
                
                // MARK: - Kaydet Butonu
                Section {
                    Button(action: saveAction) {
                        Text("Dersi Planla")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.purple)
                            .cornerRadius(12)
                    }
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Yeni Ders Oluştur")
            .navigationBarTitleDisplayMode(.inline)
            // 🌟 YENİ STANDART: Toolbar kullanımı
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Vazgeç") { dismiss() }
                        .foregroundColor(.purple)
                }
            }
        }
    }
    
    // MARK: - Actions
    private func saveAction() {
        presenter.addNewClass(title: selectedActivity, date: classDate, capacity: capacity)
        dismiss()
    }
}

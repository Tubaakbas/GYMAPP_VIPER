import SwiftUI

struct AddTrainerView<P>: View where P: AnyAdminPresenter, P: ObservableObject {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var presenter: P // TEK FARK BURASI
    
    // Form Değişkenleri
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var selectedGender = "Erkek"
    @State private var birthDate = Date()
    @State private var selectedBranch = "Fitness"
    
    private let branches = ["Fitness", "Pilates", "Yoga", "Kick Boks", "Zumba", "CrossFit", "Yüzme", "Spinning", "Fonksiyonel Antrenman"]
    private let genders = ["Erkek", "Kadın"]
    
    var body: some View {
        NavigationView {
            Form {
                // MARK: - Kimlik Bilgileri
                Section(header: Text("Kimlik Bilgileri")) {
                    TextField("Ad Soyad", text: $name)
                        .textContentType(.name)
                    
                    Picker("Cinsiyet", selection: $selectedGender) {
                        ForEach(genders, id: \.self) { gender in Text(gender) }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    DatePicker("Doğum Tarihi", selection: $birthDate, displayedComponents: .date)
                }
                
                // MARK: - İletişim Bilgileri
                Section(header: Text("İletişim")) {
                    TextField("E-posta", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                    
                    TextField("Telefon: (5XX) XXX XX XX", text: $phone)
                        .keyboardType(.numberPad)
                        .onChange(of: phone) { _, newValue in
                            phone = formatPhoneNumber(newValue)
                        }
                }
                
                // MARK: - Uzmanlık Alanı
                Section(header: Text("Uzmanlık Alanı")) {
                    Picker("Branş Seçin", selection: $selectedBranch) {
                        ForEach(branches, id: \.self) { branch in Text(branch).tag(branch) }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                // MARK: - Aksiyon
                Section {
                    Button(action: saveAction) {
                        Text("Eğitmeni Kaydet")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .fontWeight(.bold)
                            .foregroundColor(isFormInvalid ? .gray : .blue)
                    }
                    .disabled(isFormInvalid)
                }
            }
            .navigationTitle("Yeni Eğitmen Ekle")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") { dismiss() }
                }
            }
        }
    }
    
    // MARK: - Computed Properties & Helpers
    
    private var isFormInvalid: Bool {
        name.trimmingCharacters(in: .whitespaces).isEmpty || email.isEmpty || phone.count < 15
    }
    
    private func saveAction() {
        presenter.addTrainer(
            fullName: name,
            email: email,
            phone: phone,
            gender: selectedGender,
            birthDate: birthDate,
            branch: selectedBranch
        )
        dismiss()
    }
    
    private func formatPhoneNumber(_ number: String) -> String {
        let cleanNumber = number.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let mask = "(XXX) XXX XX XX"
        var result = ""
        var index = cleanNumber.startIndex
        
        for ch in mask {
            if index == cleanNumber.endIndex { break }
            if ch == "X" {
                result.append(cleanNumber[index])
                index = cleanNumber.index(after: index)
            } else {
                result.append(ch)
            }
        }
        return String(result.prefix(15))
    }
}

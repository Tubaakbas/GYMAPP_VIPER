import SwiftUI

struct AddStudentView<P>: View where P: AnyAdminPresenter, P: ObservableObject {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var presenter: P // TEK FARK BURASI
    
    // Form Değişkenleri
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var selectedGender = "Erkek"
    @State private var birthDate = Date()
    
    private let durations = [1, 3, 6, 12]
    @State private var selectedDuration = 1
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
                
                // MARK: - Üyelik Planı
                Section(header: Text("Üyelik Planı")) {
                    Picker("Üyelik Süresi", selection: $selectedDuration) {
                        ForEach(durations, id: \.self) { month in Text("\(month) Ay").tag(month) }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    HStack {
                        Text("Bitiş Tarihi:")
                        Spacer()
                        Text(calculateEndDate(), style: .date)
                            .foregroundColor(.blue)
                            .bold()
                    }
                }
                
                // MARK: - Aksiyon
                Section {
                    Button(action: saveAction) {
                        Text("Öğrenciyi Kaydet")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .fontWeight(.bold)
                            .foregroundColor(isFormInvalid ? .gray : .blue)
                    }
                    .disabled(isFormInvalid)
                }
            }
            .navigationTitle("Yeni Öğrenci Ekle")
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
        let endDate = calculateEndDate()
        presenter.addStudent(
            fullName: name,
            email: email,
            phone: phone,
            gender: selectedGender,
            birthDate: birthDate,
            subscriptionEndDate: endDate
        )
        dismiss()
    }
    
    private func calculateEndDate() -> Date {
        return Calendar.current.date(byAdding: .month, value: selectedDuration, to: Date()) ?? Date()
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

import SwiftUI

struct SharedUserDetailView: View {
    let user: AppUser
    let isAdmin: Bool
    var onSaveNewDate: ((Date) -> Void)?
    
    @State private var selectedDate: Date
    @Environment(\.presentationMode) var presentationMode
    
    init(user: AppUser, isAdmin: Bool = false, onSaveNewDate: ((Date) -> Void)? = nil) {
        self.user = user
        self.isAdmin = isAdmin
        self.onSaveNewDate = onSaveNewDate
        
        let initialDate = user.studentDetails?.subscriptionEndDate ?? Date()
        _selectedDate = State(initialValue: initialDate)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            
            // 🧩 LEGO 1: Profil Başlığı (Artık SharedComponents içinden geliyor)
            let isTrainer = user.trainerDetails != nil
            
            ProfileHeaderView(
                fullName: user.fullName,
                email: user.email,
                roleLabel: isTrainer ? "EĞİTMEN" : "ÖĞRENCİ",
                iconColor: isTrainer ? .purple : .blue
            )
            
            List {
                Section(header: Text("Kişisel Bilgiler")) {
                    // 🧩 LEGO 2: Satırlar (Artık SharedComponents içinden geliyor)
                    SharedInfoRow(icon: "phone.fill", title: "Telefon", value: user.phoneNumber ?? "Belirtilmemiş", iconColor: .blue)
                    SharedInfoRow(icon: "person.fill", title: "Cinsiyet", value: user.gender ?? "Belirtilmemiş", iconColor: .blue)
                    
                    if let birthDate = user.birthDate {
                        SharedInfoRow(icon: "calendar", title: "Doğum Tarihi", value: birthDate.formatted(date: .abbreviated, time: .omitted), iconColor: .blue)
                    }
                    
                    if let branch = user.trainerBranch {
                        SharedInfoRow(icon: "briefcase.fill", title: "Branş", value: branch, iconColor: .blue)
                    }
                }
                
                if let studentDetails = user.studentDetails {
                    Section(header: Text("Abonelik ve Ödeme Durumu")) {
                        let isPaid = studentDetails.paymentStatus
                        
                        // Ödeme Durumu Satırı
                        HStack {
                            Image(systemName: isPaid ? "checkmark.seal.fill" : "xmark.octagon.fill")
                                .foregroundColor(isPaid ? .green : .red)
                            Text("Ödeme Durumu")
                            Spacer()
                            Text(isPaid ? "ÖDENDİ" : "BEKLİYOR")
                                .font(.caption).bold()
                                .padding(6)
                                .background(isPaid ? Color.green : Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }
                        
                        if let endDate = studentDetails.subscriptionEndDate {
                            let isActive = endDate > Date()
                            SharedInfoRow(
                                icon: "clock.fill",
                                title: "Abonelik Bitiş",
                                value: endDate.formatted(date: .abbreviated, time: .omitted),
                                valueColor: isActive ? .green : .red,
                                iconColor: .gray
                            )
                        }
                        
                        if isAdmin {
                            VStack(spacing: 12) {
                                DatePicker("Yeni Tarih", selection: $selectedDate, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                
                                Button(action: {
                                    onSaveNewDate?(selectedDate)
                                    presentationMode.wrappedValue.dismiss()
                                }) {
                                    Text("Güncelle")
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .background(Color.blue)
                                        .cornerRadius(8)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
        }
        .background(Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all))
        .navigationTitle(user.trainerDetails != nil ? "Eğitmen Profili" : "Öğrenci Profili")
        .navigationBarTitleDisplayMode(.inline)
    }
}


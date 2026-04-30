import SwiftUI

struct StudentProfileView<P>: View where P: AnyStudentPresenter, P: ObservableObject {
    @StateObject var presenter: P
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                if let user = presenter.currentUser {
                    VStack(spacing: 0) {
                        
                        ProfileHeaderView(
                            fullName: user.fullName,
                            email: user.email,
                            roleLabel: nil,
                            iconColor: .blue
                        )
                        
                        List {
                            Section(header: Text("Kişisel Bilgiler")) {
                                SharedInfoRow(icon: "phone.fill",
                                              title: "Telefon",
                                              value: user.phoneNumber ?? "Belirtilmemiş",
                                              iconColor: .blue)
                                SharedInfoRow(icon: "person.fill",
                                              title: "Cinsiyet",
                                              value: user.gender ?? "Belirtilmemiş",
                                              iconColor: .blue)
                            }
                            
                            Section(header: Text("Üyelik Yönetimi")) {
                                if let studentDetails = user.studentDetails {
                                    
                                    if let endDate = studentDetails.subscriptionEndDate {
                                        let isActive = endDate > Date()
                                        SharedInfoRow(icon: "star.circle.fill",
                                                      title: "Abonelik Durumu",
                                                      value: isActive ? "Aktif" : "Süresi Doldu",
                                                      valueColor: isActive ? .green : .red,
                                                      iconColor: .blue)
                                        
                                        SharedInfoRow(icon: "calendar",
                                                      title: "Bitiş Tarihi",
                                                      value: endDate.formatted(date: .abbreviated, time: .omitted), iconColor: .blue)
                                    }

                                    let isPaid = studentDetails.paymentStatus
                                    SharedInfoRow(icon: "checkmark.seal.fill",
                                                  title: "Ödeme Onayı",
                                                  value: isPaid ? "Tamamlandı" : "Bekleniyor",
                                                  valueColor: isPaid ? .green : .orange,
                                                  iconColor: .blue)

                                    if !isPaid {
                                        Button(action: {
                                            presenter.makePayment()
                                        }) {
                                            HStack {
                                                Spacer()
                                                Image(systemName: "creditcard.fill")
                                                Text("Şimdi Ödeme Yap").fontWeight(.bold)
                                                Spacer()
                                            }
                                            .padding(.vertical, 12)
                                            .background(Color.green)
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                            .padding(.top, 10)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            
                            Section {
                                Button(action: {
                                    presenter.signOut()
                                }) {
                                    Text("Çıkış Yap")
                                        .fontWeight(.bold)
                                        .frame(maxWidth: .infinity)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                    }
                } else {
                    ProgressView("Profil Yükleniyor...")
                }
                
                if presenter.showToast {
                    VStack {
                        Spacer()
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(presenter.toastMessage)
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.85))
                        .cornerRadius(25)
                        .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
                }
            }
            .navigationTitle("Profilim")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { presenter.fetchInitialData() }
            .animation(.spring(), value: presenter.showToast)
        }
    }
}

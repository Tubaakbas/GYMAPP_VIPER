import SwiftUI

struct TrainerClassDetailView<P: AnyTrainerPresenter>: View {
    
    let gymClass: GymClass
    @ObservedObject var presenter: P // viewModel yerine presenter oldu
    
    var body: some View {
        VStack {
            // üst bilgi kartı: dersin adı ve saati
            VStack(spacing: 15) {
                Text(gymClass.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.purple)
                
                HStack(spacing: 20) {
                    HStack {
                        Image(systemName: "calendar")
                        Text(gymClass.date.formatted(date: .abbreviated, time: .shortened))
                    }
                    
                    HStack {
                        Image(systemName: "clock")
                        Text("\(gymClass.duration) Dk")
                    }
                }
                .foregroundColor(.gray)
                .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
            .padding()
            
            // liste başlığı
            HStack {
                Text("Kayıtlı Öğrenciler")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(gymClass.enrolledStudents.count) / \(gymClass.capacity)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(6)
                    .background(Color.purple.opacity(0.1))
                    .foregroundColor(.purple)
                    .cornerRadius(8)
            }
            .padding(.horizontal)
            
            // öğrenci listesi (Senin istediğin isimle güncellendi)
            if presenter.enrolledStudents.isEmpty {
                VStack(spacing: 15) {
                    Spacer()
                    Image(systemName: "person.3.sequence.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.3))
                    Text("Henüz bu derse kayıtlı öğrenci yok.")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(presenter.enrolledStudents) { student in
                        ZStack {
                            StudentRowCard(student: student)
                            
                            if let destination = presenter.router?.navigateToStudentDetail(student: student) {
                                NavigationLink(destination: destination) {
                                    EmptyView()
                                }
                                .opacity(0)
                            }
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Ders Detayı")
        .navigationBarTitleDisplayMode(.inline)
        // Ekran açılır açılmaz öğrencileri çek (Senin istediğin fonksiyon)
        .onAppear {
            presenter.fetchStudents(for: gymClass.enrolledStudents)
        }
    }
}


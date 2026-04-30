import SwiftUI

struct ExerciseListView: View {
    let exercises = [
        ExerciseItem(type: .punch, targetCount: 5),
        ExerciseItem(type: .bicepCurl, targetCount: 5)
    ]
    
    var body: some View {
        NavigationView {
            List(exercises) { exercise in
                // 🌟 VIPER Yönlendirmesi: Hedef modülün Router'ını çağırır
                NavigationLink(destination: PoseCameraRouter.createModule(for: exercise)) {
                    HStack(spacing: 15) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 50, height: 50)
                            Image(systemName: exercise.type.icon)
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.type.rawValue)
                                .font(.headline)
                            Text("\(exercise.targetCount) Tekrar Hedef")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .listStyle(InsetGroupedListStyle()) // Daha modern bir görünüm için
            .navigationTitle("Antrenman Seç")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

import SwiftUI

// MARK: - SHARED COMPONENT: Class Card
struct ClassCard: View {
    let gymClass: GymClass
    
    var body: some View {
        HStack(spacing: 15) {
            VStack {
                Text(gymClass.date.formatted(.dateTime.hour().minute()))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.purple)
                Text(gymClass.date.formatted(.dateTime.day().month()))
                    .font(.system(size: 12))
                    .foregroundColor(.purple.opacity(0.7))
            }
            .frame(width: 75, height: 70)
            .background(Color.purple.opacity(0.1))
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(gymClass.title)
                    .font(.headline)
                HStack {
                    Image(systemName: "person.2.fill")
                    Text("\(gymClass.enrolledStudents.count) / \(gymClass.capacity) Kişi")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Color(.systemGray4))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}

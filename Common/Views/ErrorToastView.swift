import SwiftUI

// MARK: - SHARED COMPONENT: Error Toast
struct ErrorToastView: View {
    let message: String
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Image(systemName: "info.circle.fill")
                Text(message)
            }
            .font(.headline)
            .padding()
            .background(Color.black.opacity(0.8))
            .foregroundColor(.white)
            .cornerRadius(25)
            .padding(.bottom, 50)
        }
    }
}

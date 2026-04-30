import SwiftUI

struct LaunchMetricsBadge: View {
    @ObservedObject var monitor = LaunchPerformanceManager.shared
    
    var body: some View {
        VStack(spacing: 6) {
            // Cold Start Göstergesi
            if monitor.totalColdStartMs > 0 {
                HStack {
                    Text("Cold Start:")
                    Spacer()
                    Text("\(monitor.formattedColdStart) ms")
                        .bold()
                }
                .foregroundColor(.blue)
            }
            
            // Hot Start Göstergesi
            if monitor.hotStartMs > 0 {
                HStack {
                    Text("Hot Start:")
                    Spacer()
                    Text("\(monitor.formattedHotStart) ms")
                        .bold()
                }
                .foregroundColor(.orange)
            }
        }
        .font(.caption)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(width: 180)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

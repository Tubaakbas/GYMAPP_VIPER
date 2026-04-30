import SwiftUI

// MARK: - 🧩 LEGO PARÇASI 1: Ortak Profil Başlığı
struct ProfileHeaderView: View {
    let fullName: String
    let email: String
    var roleLabel: String? = nil
    var iconColor: Color = .blue
    
    var body: some View {
        VStack(spacing: 15) {
            ZStack {
                Circle().fill(iconColor.opacity(0.15)).frame(width: 100, height: 100)
                Image(systemName: roleLabel == "EĞİTMEN" ? "lanyardcard.fill" : "person.crop.circle.fill")
                    .font(.system(size: 50)).foregroundColor(iconColor)
            }
            .padding(.top, 20)
            
            Text(fullName).font(.title2).fontWeight(.bold)
            Text(email).font(.subheadline).foregroundColor(.secondary)
            
            if let role = roleLabel {
                Text(role).font(.caption).fontWeight(.bold).padding(.horizontal, 12).padding(.vertical, 6)
                    .background(iconColor.opacity(0.1)).foregroundColor(iconColor).cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity).padding(.bottom, 25).background(Color.white)
    }
}

// MARK: - 🧩 LEGO PARÇASI 2: Ortak Liste Satırı
struct SharedInfoRow: View {
    let icon: String
    let title: String
    let value: String
    var valueColor: Color = .secondary
    var iconColor: Color = .blue
    
    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(iconColor).frame(width: 30)
            Text(title).foregroundColor(.primary)
            Spacer()
            Text(value).foregroundColor(valueColor).fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

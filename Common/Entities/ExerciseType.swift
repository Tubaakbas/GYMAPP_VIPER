//
//  ExerciseType.swift
//  GYMAPP_VIPER
//
//  Created by iOS-Lab10 on 25.03.2026.
//


import Foundation

// Hareket Tipleri
enum ExerciseType: String, CaseIterable {
    case punch = "Yumruk Atma"
    case bicepCurl = "Kol Bükme"
    // İleride buraya 'Squat' vs eklersen otomatik menüye gelir.
    
    var icon: String {
        switch self {
        case .punch: return "figure.boxing"
        case .bicepCurl: return "figure.strengthtraining.traditional"
        }
    }
    
    var description: String {
        switch self {
        case .punch: return "Gardını al ve ileriye doğru düz yumruk at."
        case .bicepCurl: return "Kolunu aşağı sal ve yukarı doğru bük."
        }
    }
    
    var defaultTarget: Int {
        switch self {
        case .punch: return 5
        case .bicepCurl: return 5
        }
    }
}

// Menüde listelenecek veri modeli
struct ExerciseItem: Identifiable, Hashable {
    let id = UUID()
    let type: ExerciseType
    let targetCount: Int
}

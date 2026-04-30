//
//  PoseCalculator.swift
//  GYMAPP_VIPER
//
//  Created by iOS-Lab10 on 25.03.2026.
//


import Foundation
import Vision

struct PoseCalculator {
    
    // Üç nokta arasındaki açıyı hesaplayan yardımcı fonksiyon
    static func calculateAngle(joint1: CGPoint, joint2: CGPoint, joint3: CGPoint) -> CGFloat {
        let vector1 = CGVector(dx: joint1.x - joint2.x, dy: joint1.y - joint2.y)
        let vector2 = CGVector(dx: joint3.x - joint2.x, dy: joint3.y - joint2.y)
        
        let dotProduct = vector1.dx * vector2.dx + vector1.dy * vector2.dy
        let length1 = sqrt(vector1.dx * vector1.dx + vector1.dy * vector1.dy)
        let length2 = sqrt(vector2.dx * vector2.dx + vector2.dy * vector2.dy)
        
        guard length1 > 0, length2 > 0 else { return 0 }
        
        let cosine = dotProduct / (length1 * length2)
        let angleInRadians = acos(max(-1.0, min(1.0, cosine)))
        
        return angleInRadians * 180 / .pi
    }
}

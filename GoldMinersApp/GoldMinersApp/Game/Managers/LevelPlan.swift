//
//  LevelPlan.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

/// Seviye planı - stratejik nesne dağılımı
/// Her seviyenin nesne sayılarını ve değerlerini belirler
/// Seviye planı - stratejik nesne dağılımı
/// Her seviyenin nesne sayılarını ve değerlerini belirler
struct LevelPlan {
    
    let goldGiant: Int
    let goldLarge: Int
    let goldMedium: Int
    let goldSmall: Int
    
    let rockLarge: Int
    let rockSmall: Int
    
    let diamondCount: Int
    let mysteryBagCount: Int
    
    /// Planı göre ItemNode'lar oluşturur
    func createItems() -> [ItemNode] {
        var items: [ItemNode] = []
        
        // --- GOLD ---
        for _ in 0..<goldGiant {
            items.append(GoldNode(size: .giant))
        }
        for _ in 0..<goldLarge {
            items.append(GoldNode(size: .large))
        }
        for _ in 0..<goldMedium {
            items.append(GoldNode(size: .medium))
        }
        for _ in 0..<goldSmall {
            items.append(GoldNode(size: .small))
        }
        
        // --- ROCK ---
        for _ in 0..<rockLarge {
            items.append(RockNode(forceSize: .large))
        }
        for _ in 0..<rockSmall {
            items.append(RockNode(forceSize: .small))
        }
        
        // --- DIAMOND ---
        for _ in 0..<diamondCount {
            items.append(DiamondNode())
        }
        
        // --- MYSTERY BAG ---
        for _ in 0..<mysteryBagCount {
            items.append(MysteryBagNode())
        }
        
        return items.shuffled()
    }
}

/// Seviye planları için fabrika
struct LevelPlanFactory {
    
    /// Seviye numarasına göre uygun planı döndürür
    static func createPlan(for level: Int) -> LevelPlan {
        switch level {
        case 1:
            return LevelPlan(
                goldGiant: 0,
                goldLarge: 1,
                goldMedium: 2,
                goldSmall: 5,
                rockLarge: 2,
                rockSmall: 5,
                diamondCount: 0,
                mysteryBagCount: 1
            )
        case 2:
            return LevelPlan(
                goldGiant: 0,
                goldLarge: 2,
                goldMedium: 3,
                goldSmall: 4,
                rockLarge: 3,
                rockSmall: 5,
                diamondCount: 1,
                mysteryBagCount: 2
            )
        case 3:
            return LevelPlan(
                goldGiant: 1, // İlk dev altın
                goldLarge: 2,
                goldMedium: 3,
                goldSmall: 4,
                rockLarge: 4,
                rockSmall: 5,
                diamondCount: 1,
                mysteryBagCount: 2
            )
        default:
            // Seviye 4+ (Daha zor)
            return LevelPlan(
                goldGiant: 1,
                goldLarge: 3,
                goldMedium: 4,
                goldSmall: 3,
                rockLarge: 5,
                rockSmall: 6,
                diamondCount: 2,
                mysteryBagCount: 3
            )
        }
    }
}

//
//  Constants.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

//
//  Constants.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import Foundation

// Bu struct, projemizdeki tüm fizik kategorilerini
// tek bir yerde toplamamızı sağlar.
// UInt32, her bir kategoriye benzersiz bir
// "bit" (0001, 0010, 0100) atamamızı sağlar.
struct PhysicsCategory {
    static let none         : UInt32 = 0
    static let all          : UInt32 = UInt32.max
    
    // Kıskacın kendisi
    static let claw         : UInt32 = 0b1      // 1
    
    // Toplanabilir her şey (Altın, Kaya, Elmas vb.)
    static let collectible  : UInt32 = 0b10     // 2
}

//
//  RockNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SpriteKit

// Bu sınıf, 'ItemNode'dan miras alır ve "Kaya"ya özel
// verileri (değer, ağırlık) ayarlar.
class RockNode: ItemNode {
    
    // Yeni initializer: Belirli bir boyutu zorlamak için
    init(forceSize: RockSize) {
        
        let value: Int
        let weight: CGFloat
        let scale: CGFloat
        let textureName: String
        
        // USER SPEC:
        // Kaya (Küçük), Küçük (1.5x), Çok Ağır (3 * 1.5 = 4.5), Çok Yavaş, 10 - 20
        // Kaya (Büyük), Büyük (4x), Çok Ağır (3 * 4 = 12), Kağnı Gibi, 20 - 50
        
        switch forceSize {
        case .small:
            value = Int.random(in: 10...20)
            weight = 5.5 // User Spec: Small Rock (Trap)
            scale = 0.35 // Little bigger than medium gold
            textureName = "Rock"
        case .large:
            value = Int.random(in: 20...50)
            weight = 10.0 // User Spec: Large Rock
            scale = 0.65 // Large
            textureName = "Rock" // Or Rock_2 if we have it? Let's stick to Rock and scale it.
        }
        
        let data = CollectibleItemData(
            type: .rock(size: forceSize),
            value: value,
            weight: weight
        )
        
        // 3. Ana sınıfın init'ini çağır
        super.init(data: data, textureName: textureName)
        
        // 4. Asset boyutuna göre uygun ölçek ayarla
        self.xScale = scale
        self.yScale = scale
        
        // 5. Fizik gövdesini yeniden oluştur
        setupPhysics()
    }
    
    convenience init() {
        // Rastgele seçim
        let randomSize = [RockSize.small, RockSize.large].randomElement()!
        self.init(forceSize: randomSize)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

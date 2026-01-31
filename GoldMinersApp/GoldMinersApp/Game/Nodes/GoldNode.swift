//
//  GoldNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SpriteKit

// Bu sınıf, 'ItemNode'dan miras alır ve "Altın"a özel
// verileri (değer, ağırlık) ayarlar.
class GoldNode: ItemNode {
    
    // Bu init, sadece 'value' (değer) alarak DEĞİL,
    // Size (Boyut) alarak oluşturmalı. Değer boyuta göre belirlenir.
    init(size: GoldSize? = nil) {
        
        // 1. Rastgele bir boyut seç (eğer verilmemişse)
        let selectedSize = size ?? [GoldSize.small, GoldSize.medium, GoldSize.large, GoldSize.giant].randomElement()!
        
        let value: Int
        let weight: CGFloat
        let scale: CGFloat
        
        // USER SPEC:
        // Küçük Altın, Küçük (1x), Standart (1), Hızlı, 50 - 100
        // Orta Altın, Orta (2x), Standart (1), Orta, 250
        // Büyük Altın, Büyük (4x), Standart (1), Yavaş, 500
        // Dev Altın, Çok Büyük (6x), Standart (1), Çok Yavaş, 1000
        
        switch selectedSize {
        case .small:
            value = Int.random(in: 50...100)
            weight = 2.0 // User Spec: Small Gold
            scale = 0.20 // Base asset assumed large, targeting ~ small size
        case .medium:
            value = 250
            weight = 3.5 // User Spec: Normal Gold
            scale = 0.35 // 2x relative to small (approx)
        case .large:
            value = 500
            weight = 7.0 // User Spec: Large Gold
            scale = 0.55 // 4x relative to small
        case .giant:
            value = 1000
            weight = 11.0 // Extrapolated Heavy
            scale = 0.85 // 6x relative to small
        }
        
        let data = CollectibleItemData(
            type: .gold(size: selectedSize),
            value: value,
            weight: weight
        )
        
        // 3. Görseli (Asset) belirle
        let textureName = "Gold" // Hepsi aynı asset, sadece scale farklı
        
        // 4. Ana sınıfın init'ini çağır
        super.init(data: data, textureName: textureName)
        
        // 5. Scale ayarla
        self.xScale = scale
        self.yScale = scale
        
        // 6. Fizik gövdesini oluştur
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

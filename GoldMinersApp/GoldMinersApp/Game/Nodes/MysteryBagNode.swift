//
//  MysteryBagNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

// Sürpriz Torbası: İçinden rastgele şeyler çıkar!
class MysteryBagNode: ItemNode {
    
    init() {
        // 1. Sürpriz Torbası verisi
        // Değeri rastgele belirlenir (ViewModel'de çözülecek)
        // Şimdilik varsayılan bir değer veriyoruz, ama asıl olay yakalandığında belli olacak.
        let data = CollectibleItemData(
            type: .mysteryBag,
            value: 0,     // Değer yakalanınca belirlenir (örn: +500$ veya -100$ veya Güç)
            weight: 1.5   // Hafif-Orta ağırlık
        )
        
        // 2. Görseli yükle
        super.init(data: data, textureName: "MysteryBag")
        
        // 3. Boyut Ayarı
        self.xScale = 0.6
        self.yScale = 0.6
        
        // 4. Fizik
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

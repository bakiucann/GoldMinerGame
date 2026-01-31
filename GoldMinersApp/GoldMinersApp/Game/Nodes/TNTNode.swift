//
//  TNTNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

class TNTNode: ItemNode {
    
    init() {
        // TNT (Fıçı), Orta (2x), -, Çekilmez, -
        // Değer: 0 (veya eksi?)
        // Ağırlık: Önemsiz çünkü çekilmeyecek.
        
        let data = CollectibleItemData(
            type: .tnt,
            value: 0,
            weight: 1.0 
        )
        
        super.init(data: data, textureName: "TNT")
        
        self.xScale = 1.0 // Asset already large enough? Asset 60x80.
        self.yScale = 1.0
        
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

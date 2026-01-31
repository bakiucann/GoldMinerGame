//
//  MoleNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

class MoleNode: ItemNode {
    
    init() {
        // Köstebek, Küçük (1x), Orta (1.5), Hızlı/Orta, 2 - 100
        let value = Int.random(in: 2...100)
        let data = CollectibleItemData(
            type: .mole,
            value: value,
            weight: 1.5 
        )
        
        super.init(data: data, textureName: "Mole")
        
        self.xScale = 1.0
        self.yScale = 1.0
        
        setupPhysics()
        
        // TODO: Hareket animasyonu ekle (ileride)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

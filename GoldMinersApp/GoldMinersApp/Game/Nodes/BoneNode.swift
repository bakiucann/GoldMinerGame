//
//  BoneNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

class BoneNode: ItemNode {
    
    init() {
        // Kemik, Küçük (1x), Hafif (1), Hızlı, 7
        let data = CollectibleItemData(
            type: .bone,
            value: 7,
            weight: 1.0
        )
        
        super.init(data: data, textureName: "Bone")
        
        // Scale 1x (Assuming asset is sized correctly for 1x ~ 40px height)
        // Asset width 80, height 40.
        self.xScale = 1.0
        self.yScale = 1.0
        
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

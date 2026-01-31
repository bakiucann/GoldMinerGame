//
//  DiamondNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

class DiamondNode: ItemNode {
    
    init() {
        // Elmas, Çok Küçük (0.5x), Hafif (0.5), Çok Hızlı, 600
        let data = CollectibleItemData(
            type: .diamond,
            value: 600,
            weight: 1.5 // User Spec
        )
        
        super.init(data: data, textureName: "Diamond")
        
        // Scale 0.5x
        self.xScale = 0.5
        self.yScale = 0.5
        
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

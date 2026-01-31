//
//  ItemNode.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SpriteKit

// Bu, tüm toplanabilir nesnelerin (altın, kaya, elmas)
// miras alacağı ana (base) sınıftır.
class ItemNode: SKSpriteNode {
    
    // 1. Veri modeli referansı
    // Bu node'un ne kadar değerli ve ağır olduğunu bilmesini sağlar.
    let data: CollectibleItemData
    
    // 2. Yerleşim için kullanılan gerçek boyut
    // Scale uygulanmış boyutu döndürür
    var actualSize: CGSize {
        return CGSize(
            width: size.width * xScale,
            height: size.height * yScale
        )
    }
    
    // 2. Initializer
    // Bir 'ItemNode' oluşturmak için mutlaka bir 'data' (veri)
    // ve bir 'textureName' (görsel adı) verilmesi gerekir.
    init(data: CollectibleItemData, textureName: String) {
        self.data = data
        
        // Görseli (texture) yükle
        let texture = SKTexture(imageNamed: textureName)
        
        // Asset (görsel) bulunamazsa, çökmemesi için
        // geçici olarak 10x10 bir kırmızı kare kullan.
        super.init(texture: texture, color: .red, size: texture.size())
        
        // 3. Asset (görsel) bulunamadıysa, boyutu manuel ayarla
        if textureName.isEmpty {
            self.size = CGSize(width: 40, height: 40)
            switch data.type {
            case .gold:
                self.color = .yellow
            case .rock:
                self.color = .gray
            case .diamond:
                self.color = .blue
            case .mysteryBag:
                self.color = .purple
            case .bone:
                self.color = .white
            case .mole:
                self.color = .brown
            case .tnt:
                self.color = .red
            }
        }
        // Eğer texture var ama çok küçükse, varsayılan boyutu kullan
        else if texture.size().width < 5 || texture.size().height < 5 {
            // Texture var ama çok küçük, varsayılan boyutu kullan
            self.size = CGSize(width: 40, height: 40)
        }
        // Texture var, doğru boyutta 
        // Alt sınıflar scale değerlerini ayarlayacak, bu yüzden burada scale'i değiştirmiyoruz
        else {
            // Texture'ın yönünü ve en-boy oranını koru
            // Scale değerlerini alt sınıflar ayarlayacak, bu yüzden burada hiçbir şey yapmıyoruz
        }
        
        // 4. Fizik gövdesini kuran fonksiyonu çağır
        setupPhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // 5. Fizik Kurulumu
    func setupPhysics() { // Removed 'private' to make it accessible to subclasses
        // Nesnenin şekline uygun bir fizik gövdesi oluştur
        // Scale uygulanmış boyuta göre fizik gövdesi oluştur
        let scaledSize = CGSize(width: self.size.width * self.xScale, height: self.size.height * self.yScale)
        self.physicsBody = SKPhysicsBody(rectangleOf: scaledSize)
        
        // Fizik motoru bu nesneyi hareket ettirebilir mi? Evet (yerçekimi için).
        // Ancak biz onları manuel yerleştireceğimiz için 'false' başlıyoruz.
        // Eğer yerçekiminden etkilenmelerini istersek 'true' yaparız.
        self.physicsBody?.isDynamic = false
        
        // Kategori: Bu bir 'toplanabilir' nesne
        self.physicsBody?.categoryBitMask = PhysicsCategory.collectible
        
        // Temas Testi: Sadece 'kıskaç' ile teması algıla
        self.physicsBody?.contactTestBitMask = PhysicsCategory.claw
        
        // Çarpışma: Hiçbir şeyle çarpışıp sekmesin
        self.physicsBody?.collisionBitMask = PhysicsCategory.none
    }
}

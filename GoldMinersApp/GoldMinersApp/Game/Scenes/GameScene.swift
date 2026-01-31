//
//  GameScene.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SpriteKit

// YENİ: GameScene ARTIK SKPhysicsContactDelegate'i uyguluyor
class GameScene: SKScene, SKPhysicsContactDelegate {
    
    var viewModel: GameViewModel!
    
    private var claw: ClawNode!
    private var hudManager: HUDManager!
    private var itemPlacementManager: ItemPlacementManager!
    
    enum GameState {
        case swinging   // Sallanıyor
        case launching  // Fırlatıldı (boş)
        case retracting // Geri çekiliyor (dolu)
    }
    private var gameState: GameState = .swinging
    
    override func didMove(to view: SKView) {
        // YENİ: Fizik dünyasının temaslarını bu sınıfa yönlendir
        physicsWorld.contactDelegate = self
        
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        
        setupHUD()
        setupBackground()
        setupTopHUD() // YENİ: Üst barı ekle
        setupMinerPlaceholder()
        setupClaw()
        
        // Setup Item Placement Manager
        itemPlacementManager = ItemPlacementManager(sceneSize: size)
        setupCollectibles()
        
        // YENİ: Kilometre Taşı 6 - Zamanlayıcıyı başlat
        viewModel.startLevel()
    }
    
    // MARK: - Kurulum Fonksiyonları
    
    private func setupHUD() {
        print("GameScene: setupHUD çağrıldı - Scene size: \(size)")
        
        // HUD Manager oluştur ve MVVM bağlantısı kur
        hudManager = HUDManager(sceneSize: size, viewModel: viewModel)
        hudManager.addToScene(self)
        
        print("GameScene: HUDManager sahneye eklendi")
    }
    
    private func setupTopHUD() {
        // Sarı Üst Bar (Madencinin arkasında kalacak şekilde)
        let topHUD = SKSpriteNode(imageNamed: "TopHUD")
        // En boy oranını koruyarak genişliği ekranı kaplayacak şekilde ayarla
        // Ekran genişliği 1920, Asset 2600. Sıkıştırmadan olduğu gibi koyabiliriz
        // veya aspectFill mantığı yapabiliriz.
        // En güzeli: Yüksekliği sabitle (120), genişlik otomatik olsun.
        topHUD.size = CGSize(width: size.width * 1.5, height: 120) 
        
        // Tam tepeye yerleştir, ama "Safe Area" payı (100 px aşağı)
        let topY = (size.height / 2) - 60 - 100 // Height/2 = 60
        topHUD.position = CGPoint(x: 0, y: topY)
        topHUD.zPosition = 0 
        addChild(topHUD)
    }
    
    private func setupBackground() {
        let background = SKSpriteNode(imageNamed: "Background")
        background.position = CGPoint(x: 0, y: 0)
        background.size = size 
        background.zPosition = -10
        addChild(background)
    }
    
    private func setupMinerPlaceholder() {
        let miner = SKSpriteNode(imageNamed: "Miner")
        // Asset boyutu: 300x220. 
        // Oranları koruyarak biraz küçültelim.
        miner.size = CGSize(width: 300 * 0.7, height: 220 * 0.7) // 210x154
        
        // Hizalama:
        // TopHUD'un alt kenarı (Cutout center) neresi?
        // TopHUD Center Y: (size.height / 2) - 60 - 100
        // TopHUD Height: 120. Bottom Edge: CenterY - 60.
        // Bottom Edge Y = (size.height / 2) - 120 - 100.
        
        // Miner Arc Center Y (Local): ~42 (220*0.7 * (60/220)) -> 60*0.7 = 42?
        // Asset generation'da MINER_ARC_CENTER_Y = 60.
        // Scale 0.7 ise -> 60 * 0.7 = 42.
        
        // Miner Bottom Edge: CenterY - Height/2.
        // Miner Arc Center World Y: MinerBottomEdge + 42.
        // Miner CenterY - (154/2) + 42 = MinerCenterY - 77 + 42 = MinerCenterY - 35.
        
        // BİZİM İSTEDİĞİMİZ: Miner Arc Center World Y == TopHUD Bottom Edge World Y.
        // MinerCenterY - 35 = TopHUDCenterY - 60.
        // MinerCenterY = TopHUDCenterY - 25.
        let topY = (size.height / 2) - 60 - 100
        miner.position = CGPoint(x: 0, y: topY - 25)
        miner.zPosition = 5
        addChild(miner)
    }
    
    private func setupClaw() {
        // Önceden bir claw varsa temizle
        claw?.removeFromParent()
        
        claw = ClawNode()
        
        // Kıskaç Konumu:
        // Madencinin "vinç" kısmı (Miner Visuals'da belirlediğimiz nokta)
        // Miner Center Y: TopHUDCenterY - 25
        // Miner Arc Center World Y: MinerBottomEdge + 42.
        // Miner görüntü yüksekliği 154 (220*0.7).
        // Miner Bottom: MinerCenterY - 77.
        // Arc Center: MinerCenterY - 77 + 42 = MinerCenterY - 35.
        
        // Yani Kıskaç pivot noktası tam olarak MinerCenterY - 35 olmalı.
        if let miner = children.first(where: { $0.zPosition == 5 }) as? SKSpriteNode {
             claw.position = CGPoint(x: 0, y: miner.position.y - 35)
        } else {
             claw.position = CGPoint(x: 0, y: 300) // Fallback
        }
       
        claw.zPosition = 20
        claw.sceneSize = size // Ekran boyutunu ClawNode'a bildir
        addChild(claw)
    }
    
    private func setupCollectibles() {
        // Mevcut level planına göre nesneleri oluştur
        let level = viewModel.currentLevel
        let plan = LevelPlanFactory.createPlan(for: level)
        let items = plan.createItems()
        
        // ItemPlacementManager kullanarak sahneye yerleştir
        itemPlacementManager.placeItems(items, in: self)
    }
    
    // MARK: - Input Handling
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard gameState == .swinging else { return }
        
        claw.launch()
        gameState = .launching
    }
    
    // MARK: - Game Loop
    
    override func update(_ currentTime: TimeInterval) {
        // Claw update (state machine logic handled inside ClawNode now)
        // We need to pass deltaTime.
        // SpriteKit update gives absolute time, we need delta.
        // Simple delta calculation:
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
        }
        let dt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        
        claw.update(dt: dt)
        
        // Check claw state to sync Scene gameState if needed (Optional, depending on how tightly coupled they are)
        if claw.state == .idle {
            gameState = .swinging
        } else if claw.state == .rewinding {
            gameState = .retracting
        } else if claw.state == .shooting {
            gameState = .launching
        }
    }
    private var lastUpdateTime: TimeInterval = 0
    
    // MARK: - Physics Contacts
    
    func didBegin(_ contact: SKPhysicsContact) {
        // Çarpışan iki node'u belirle
        var firstBody: SKPhysicsBody
        var secondBody: SKPhysicsBody
        
        if contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask {
            firstBody = contact.bodyA
            secondBody = contact.bodyB
        } else {
            firstBody = contact.bodyB
            secondBody = contact.bodyA
        }
        
        // 1. Kıskaç + Toplanabilir Nesne
        if firstBody.categoryBitMask == PhysicsCategory.claw &&
            secondBody.categoryBitMask == PhysicsCategory.collectible {
            
            if let clawNode = firstBody.node?.parent as? ClawNode, // Physics body is on clawSprite (child), so parent is ClawNode
               let itemNode = secondBody.node as? ItemNode {
                
                // State check
                if clawNode.state == .shooting {
                     handleCatch(claw: clawNode, item: itemNode)
                }
            }
        }
    }
    
    private func handleCatch(claw: ClawNode, item: ItemNode) {
        // TNT Kontrolü
        if case .tnt = item.data.type {
            // "Zaten patlar, çekilmez"
            print("BOOM! TNT Patladı!")
            item.removeFromParent()
            // Görsel efekt eklenebilir (Particle vs)
            
            // Kıskaç boş geri dönsün
            claw.retractEmpty()
            gameState = .retracting
            return
        }
        
        // Diğer nesneler için standart yakalama
        claw.grabItem(item)
        gameState = .retracting
        
        // Skor güncelle (Şimdilik hemen ekliyoruz, aslında yukarı çıkınca eklenmeli)
        viewModel.addScore(item.data.value)
    }
}

//
//  HUDManager.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit
import Combine

/// HUD (Head-Up Display) yöneticisi
/// Oyunun üst panelindeki tüm bilgi elemanlarını yönetir
/// MVVM yapısına uygun olarak ViewModel'den veri alır
class HUDManager {
    
    // MARK: - Properties
    private let sceneSize: CGSize
    private var cancellables = Set<AnyCancellable>()
    
    // HUD Elemanları
    private let hudPanel: SKSpriteNode
    private let moneyLabel: SKLabelNode
    private let goalLabel: SKLabelNode
    private let timeLabel: SKLabelNode
    private let levelLabel: SKLabelNode
    
    // MARK: - Initialization
    init(sceneSize: CGSize, viewModel: GameViewModel) {
        self.sceneSize = sceneSize
        
        // HUD Paneli oluştur
        hudPanel = SKSpriteNode(
            color: UIColor(red: 0.95, green: 0.75, blue: 0.2, alpha: 0.9), // Orijinal sarı renk
            size: CGSize(width: sceneSize.width, height: 80)
        )
        
        // Label'ları doğrudan oluştur (method çağırma yerine)
        moneyLabel = SKLabelNode(fontNamed: "Arial-Bold")
        moneyLabel.text = "Money: $0"
        moneyLabel.fontSize = 18
        moneyLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
        moneyLabel.position = CGPoint(x: -sceneSize.width/2 + 120, y: 15)
        moneyLabel.horizontalAlignmentMode = .left
        
        goalLabel = SKLabelNode(fontNamed: "Arial-Bold")
        goalLabel.text = "Goal: $500"
        goalLabel.fontSize = 18
        goalLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
        goalLabel.position = CGPoint(x: -sceneSize.width/2 + 320, y: 15)
        goalLabel.horizontalAlignmentMode = .left
        
        timeLabel = SKLabelNode(fontNamed: "Arial-Bold")
        timeLabel.text = "Time: 60"
        timeLabel.fontSize = 18
        timeLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
        timeLabel.position = CGPoint(x: sceneSize.width/2 - 120, y: 15)
        timeLabel.horizontalAlignmentMode = .left
        
        levelLabel = SKLabelNode(fontNamed: "Arial-Bold")
        levelLabel.text = "Level: 1"
        levelLabel.fontSize = 18
        levelLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
        levelLabel.position = CGPoint(x: sceneSize.width/2 - 120, y: -15)
        levelLabel.horizontalAlignmentMode = .left
        
        setupHUD()
        bindToViewModel(viewModel)
    }
    
    // MARK: - Setup Methods
    
    private func setupHUD() {
        print("HUDManager: setupHUD çağrıldı")
        
        // Paneli konumlandır
        hudPanel.position = CGPoint(x: 0, y: sceneSize.height/2 - 40)
        hudPanel.zPosition = 100
        
        // Label'ları panele ekle
        hudPanel.addChild(moneyLabel)
        hudPanel.addChild(goalLabel)
        hudPanel.addChild(timeLabel)
        hudPanel.addChild(levelLabel)
        
        // Panel kenarlığı
        let borderNode = SKShapeNode(rect: CGRect(
            x: -sceneSize.width/2,
            y: -40,
            width: sceneSize.width,
            height: 80
        ))
        borderNode.strokeColor = UIColor(red: 0.8, green: 0.6, blue: 0.1, alpha: 1.0)
        borderNode.lineWidth = 3
        borderNode.zPosition = 101
        hudPanel.addChild(borderNode)
        
        print("HUDManager: HUD paneli oluşturuldu - Pozisyon: \(hudPanel.position)")
    }
    
    // MARK: - MVVM Binding
    
    private func bindToViewModel(_ viewModel: GameViewModel) {
        // Money binding
        viewModel.$currentMoney
            .sink { [weak self] money in
                self?.moneyLabel.text = "Money: $\(money)"
            }
            .store(in: &cancellables)
        
        // Goal binding
        viewModel.$targetScore
            .sink { [weak self] goal in
                self?.goalLabel.text = "Goal: $\(goal)"
            }
            .store(in: &cancellables)
        
        // Time binding
        viewModel.$timeLeft
            .sink { [weak self] time in
                self?.timeLabel.text = "Time: \(time)"
                // Zaman azaldığında renk değiştir
                if time <= 10 {
                    self?.timeLabel.fontColor = .red
                } else {
                    self?.timeLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
                }
            }
            .store(in: &cancellables)
        
        // Level binding
        viewModel.$currentLevel
            .sink { [weak self] level in
                self?.levelLabel.text = "Level: \(level)"
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// HUD'ı sahneye ekler
    func addToScene(_ scene: SKScene) {
        scene.addChild(hudPanel)
    }
    
    /// HUD'ı sahneden kaldırır
    func removeFromScene() {
        hudPanel.removeFromParent()
        cancellables.removeAll()
    }
    
    /// HUD'ı günceller (manuel güncelleme için)
    func updateHUD(viewModel: GameViewModel) {
        moneyLabel.text = "Money: $\(viewModel.currentMoney)"
        goalLabel.text = "Goal: $\(viewModel.targetScore)"
        timeLabel.text = "Time: \(viewModel.timeLeft)"
        levelLabel.text = "Level: \(viewModel.currentLevel)"
        
        // Zaman uyarısı
        if viewModel.timeLeft <= 10 {
            timeLabel.fontColor = .red
        } else {
            timeLabel.fontColor = UIColor(red: 0.2, green: 0.1, blue: 0.0, alpha: 1.0)
        }
    }
}

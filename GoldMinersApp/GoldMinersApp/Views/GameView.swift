//
//  GameView.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SwiftUI
import SpriteKit // SpriteView ve SKScene için import ediyoruz

// BU DOSYA GÖRÜNMEZ BİR KÖPRÜ VE KONTEYNERDİR
// Görevi:
// 1. GameViewModel'i (oyunun beynini) oluşturmak ve yaşatmak.
// 2. GameScene'i (oyunun dünyasını) oluşturmak ve viewModel'i ona tanıtmak.
// 3. GameScene'i (SpriteView) en alt katman olarak ekrana çizmek.
// 4. viewModel.gameState'i (oyun durumu) dinleyerek,
//    doğru SwiftUI arayüzünü (HUD, ShopView, GameOverView)
//    üst katman olarak göstermek.

struct GameView: View {
    
    // 1. Oyunun "beynini" (ViewModel) oluşturuyoruz.
    // @StateObject, bu View yaşadığı sürece bu viewModel'in de hayatta kalmasını sağlar.
    // (ViewModels/GameViewModel.swift dosyanızın dolu olduğunu varsayıyoruz)
    @StateObject private var viewModel = GameViewModel()
    
    // 2. gameScene'i bir "computed property" olarak hazırlıyoruz.
    private var gameScene: SKScene {
        let scene = GameScene() // Game/Scenes/GameScene.swift'i oluştur
        
        // 3. Sahnenin çözünürlüğünü ayarlıyoruz (Yatay 16:9)
        scene.size = CGSize(width: 1920, height: 1080)
        // .aspectFill, tüm ekranı kaplamasını sağlar
        scene.scaleMode = .aspectFill
        
        // 4. ÇOK ÖNEMLİ: Sahneye (SpriteKit) viewModel'i (SwiftUI) tanıtıyoruz.
        // Artık GameScene, skoru artırmak için viewModel.addScore() diyebilecek.
        scene.viewModel = viewModel
        
        return scene
    }
    
  var body: some View {
        // 5. ZStack, katmanları üst üste bindirir.
        ZStack {
            
            // --- KATMAN 1: Oyun Sahnesi (En altta) ---
            SpriteView(scene: gameScene)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .statusBarHidden(true)
            
            // --- KATMAN 2: Arayüz (Oyun Durumuna Göre Değişir) ---
            
            // ... (Hata notları) ...
            
            switch viewModel.gameState {
                
            case .playing:
                // Durum "oynanıyor" ise, HUD'ı göster
                // GEÇİCİ: SwiftUI HUD'ını kullanıyoruz
                VStack {
                    HUDView(viewModel: viewModel)
                    Spacer() // HUD'ı yukarı iter
                }
                
            case .levelComplete, .levelFailed:
                // Durum "seviye bitti" veya "başarısız" ise, Oyun Bitti ekranını göster
                GameOverView(viewModel: viewModel)
                
            case .shop:
                // Durum "mağaza" ise, Mağaza ekranını göster
                ShopView(viewModel: viewModel)
            }
            
        } // ZStack sonu
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .onAppear {
            // ... (onAppear kısmı aynı) ...
            viewModel.startLevel()
        }
    }
}

// Önizleme ayarları
#Preview {
    GameView()
        .previewInterfaceOrientation(.landscapeLeft)
}
//
//  GameViewModel.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import Foundation
import Combine // ObservableObject ve @Published için gereklidir
import SwiftUI // Color (renk) ve CGFloat kullanmak için

// GameViewModel, oyunumuzun tüm mantığını ve durumunu yöneten ana sınıftır.
// SwiftUI (arayüz) ile SpriteKit (oyun sahnesi) arasında bir "köprü" görevi görür.
// ObservableObject olması, @Published değişkenleri değiştiğinde SwiftUI'ın
// arayüzü otomatik olarak güncellemesini sağlar.

class GameViewModel: ObservableObject {
    
    // MARK: - Oyun Durumu (Game State)
    
    /// Oyunun o anki durumunu belirler (Oynanıyor, Mağazada, Seviye Bitti vb.)
    /// GameView bu durumu izleyerek hangi ekranı (Oyun, Mağaza, Oyun Bitti)
    /// göstereceğine karar verir.
    @Published var gameState: GameState = .playing
    
    enum GameState {
        case playing        // Aktif olarak oyun oynanıyor
        case levelComplete  // Seviye başarıyla tamamlandı
        case levelFailed    // Süre bitti, seviye başarısız
        case shop           // Seviyeler arası mağaza ekranı
    }
    
    // MARK: - Seviye İstatistikleri (HUD için)
    
    /// O anki seviyede toplanan skor
    @Published var currentScore: Int = 0
    
    /// Bu seviyeyi geçmek için gereken minimum skor
    @Published var targetScore: Int = 500 // Varsayılan hedef
    
    /// O anki seviyede toplanan para (HUD için)
    @Published var currentMoney: Int = 0
    
    /// Bu seviye için kalan süre (saniye)
    @Published var timeLeft: Int = 60 // Varsayılan süre
    
    /// Oynanan mevcut seviye numarası (1'den başlar)
    @Published var currentLevel: Int = 1
    
    // MARK: - Kalıcı Veriler (Oyuncu İlerlemesi)
    
    /// Oyuncunun tüm seviyeler boyunca biriktirdiği toplam para (mağaza için)
    /// @AppStorage, bu veriyi otomatik olarak cihaz hafızasına (UserDefaults) kaydeder.
    @AppStorage("totalMoney") var totalMoney: Int = 0
    
    // MARK: - Mağaza Eşyaları (GameScene tarafından okunacak)
    
    /// Satın alınan dinamit sayısı
    @AppStorage("dynamiteCount") var dynamiteCount: Int = 0
    
    /// Satın alınan güç seviyesi (daha hızlı çekme)
    @AppStorage("strengthLevel") var strengthLevel: Int = 1
    
    
    // MARK: - Dahili Mekanikler
    
    /// Saniyeleri saymak için kullanılacak olan zamanlayıcı
    private var timer: Timer?
    
    /// Seviye verilerini (hedef, süre) tutan basit bir yapı
    /// (Daha büyük projelerde bu, Models/Level.swift dosyasından gelir)
    private struct LevelData {
        let target: Int
        let time: Int
    }
    
    /// Tüm seviyelerin veritabanı (Şimdilik burada hard-coded)
    /// Tüm seviyelerin veritabanı - Kümülatif Hedefler (Classic Gold Miner stili)
    private let allLevels: [LevelData] = [
        LevelData(target: 650, time: 60),   // Seviye 1: Kolay başlangıç
        LevelData(target: 1850, time: 60),  // Seviye 2: +1200 kazanman lazım
        LevelData(target: 3350, time: 60),  // Seviye 3: +1500 kazanman lazım
        LevelData(target: 5000, time: 55),  // Seviye 4: +1650
        LevelData(target: 7000, time: 50)   // Seviye 5: +2000
    ]
    
    // MARK: - Public Fonksiyonlar (Oyun Döngüsü)
    
    /// Oyunu veya yeni bir seviyeyi başlatır.
    /// Genellikle GameView.onAppear veya Mağaza'dan "Devam Et" butonu ile çağrılır.
    func startLevel() {
        // Bir önceki seviyeden kalan zamanlayıcıyı durdur
        timer?.invalidate()
        
        // Seviye verilerini yükle
        loadLevelData()
        
        // Klasik Mod: Para sıfırlanmaz, kümülatif ilerler.
        // currentScore (veya currentMoney) artık toplam bakiyemizdir.
        
        // Zamanlayıcıyı başlat
        startTimer()
        
        // Oyunun "oynanıyor" durumuna geç
        gameState = .playing
    }
    
    /// Bir sonraki seviyeye geçişi hazırlar (Mağaza ekranını tetikler).
    func prepareNextLevel() {
        // Seviye atla
        currentLevel += 1
        
        // Toplam parayı güncelle (Save dosyası için)
        // currentScore zaten kümülatif ilerliyor
        totalMoney = currentScore
        
        // Mağaza ekranını göster
        gameState = .shop
    }
    
    /// Mevcut seviyeyi tekrar denemek için hazırlanır (Mağaza ekranını tetikler).
    func prepareToRetryLevel() {
        // Seviye atlama, para ekleme yok.
        // Sadece mağazaya git (belki bir şey almak ister)
        gameState = .shop
    }
    
    // MARK: - Public Fonksiyonlar (GameScene ile Etkileşim)
    
    /// GameScene'den çağrılır: Kıskaç bir nesne topladığında skoru ve parayı günceller.
    /// - Parameter value: Toplanan nesnenin (altın, elmas vb.) parasal değeri.
    func addScore(_ value: Int) {
        currentScore += value
        currentMoney = currentScore // İkisi her zaman senkronize olmalı
    }
    
    /// GameScene'den çağrılır: Kıskaç bir dinamit kullandığında sayacı azaltır.
    func useDynamite() {
        if dynamiteCount > 0 {
            dynamiteCount -= 1
        }
    }
    
    /// GameScene'den çağrılır: Kıskaç, çekme hızını hesaplarken bu değeri kullanır.
    /// - Returns: 1.0 (normal hız), 1.2, 1.4 vb. (daha hızlı)
    func getStrengthMultiplier() -> CGFloat {
        // Her seviye için hızı %20 artır (basit bir formül)
        return 1.0 + (CGFloat(strengthLevel - 1) * 0.2)
    }
    
    // MARK: - Mağaza Fonksiyonları (ShopView tarafından çağrılır)
    
    func buyItem(name: String) {
        // TODO: Mağaza mantığı buraya gelecek
        // Örnek:
        // if name == "dynamite" && totalMoney >= 100 {
        //     totalMoney -= 100
        //     dynamiteCount += 1
        // }
    }
    
    // MARK: - Özel (Private) Yardımcı Fonksiyonlar
    
    private func startTimer() {
        // Zamanlayıcıyı 1 saniyelik aralıklarla çalışacak şekilde ayarla
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeLeft > 0 {
                // Süre varken 1 azalt
                self.timeLeft -= 1
            } else {
                // Süre bittiğinde
                self.endLevel()
            }
        }
    }
    
    /// Seviyeyi bitirir (süre dolduğunda).
    private func endLevel() {
        timer?.invalidate() // Zamanlayıcıyı durdur
        
        // Hedefe ulaşıldı mı?
        if currentScore >= targetScore {
            gameState = .levelComplete
        } else {
            gameState = .levelFailed
        }
    }
    
    /// `allLevels` dizisinden mevcut seviyenin verilerini yükler.
    private func loadLevelData() {
        // Seviye dizisinin sınırlarını aşmamak için kontrol et
        // Eğer 5. seviyedeysek, index 4'ü (5-1) alırız
        let levelIndex = currentLevel - 1
        
        if allLevels.indices.contains(levelIndex) {
            let data = allLevels[levelIndex]
            self.targetScore = data.target
            self.timeLeft = data.time
        } else {
            // Eğer tanımlı seviyeler bittiyse, son seviyeyi zorlaştırarak tekrarla
            let lastData = allLevels.last ?? LevelData(target: 3000, time: 40)
            self.targetScore = Int(Double(lastData.target) * 1.5)
            self.timeLeft = max(30, lastData.time - 5) // Minimum 30 saniye
        }
    }
}

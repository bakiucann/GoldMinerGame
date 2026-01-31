//
//  ItemPlacementManager.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 31.01.2026.
//

import SpriteKit

/// Profesyonel nesne yerleşim yöneticisi
/// Ekran sınırları, çakışma kontrolü ve stratejik dağılım sağlar
class ItemPlacementManager {
    
    private let sceneSize: CGSize
    private let skylineY: CGFloat
    private let groundBottomY: CGFloat
    private let safeMargin: CGFloat = 60.0        // Increased from 15.0 to 60.0 to prevent off-screen items
    private let minItemDistance: CGFloat = 50.0  // Azaltıldı
    
    init(sceneSize: CGSize) {
        self.sceneSize = sceneSize
        self.skylineY = (sceneSize.height / 2) - (sceneSize.height * 0.30)
        self.groundBottomY = -sceneSize.height / 2
    }
    
    /// Belirtilen boyutta bir nesne için geçerli bir pozisyon bulur
    func findValidPosition(for itemSize: CGSize, existingItems: [CGRect]) -> CGPoint {
        let maxAttempts = 100  // Artırıldı
        
        for attempt in 0..<maxAttempts {
            let position = generateRandomPosition(for: itemSize, itemIndex: existingItems.count)
            let itemRect = CGRect(
                x: position.x - itemSize.width / 2,
                y: position.y - itemSize.height / 2,
                width: itemSize.width,
                height: itemSize.height
            )
            
            if isValidPosition(itemRect, existingItems: existingItems) {
                return position
            }
        }
        
        // Eğer geçerli pozisyon bulunamazsa, son denemeyi kullan
        return generateRandomPosition(for: itemSize, itemIndex: existingItems.count)
    }
    
    /// Rastgele ama sınırlar içinde pozisyon üretir
    private func generateRandomPosition(for itemSize: CGSize, itemIndex: Int) -> CGPoint {
        let maxX = (sceneSize.width / 2) - safeMargin - (itemSize.width / 2)
        let minX = -maxX
        
        let maxY = skylineY - safeMargin - (itemSize.height / 2)
        let minY = groundBottomY + safeMargin + (itemSize.height / 2)
        
        // YENİ: Sıralı bölge dağılımı - garantili yayılım
        let zoneWidth = sceneSize.width / 3.0 // 3 bölge: Sol, Orta, Sağ
        let zoneIndex = itemIndex % 3 // Sırayla bölgeleri kullan
        
        let zoneMinX = minX + (CGFloat(zoneIndex) * zoneWidth)
        let zoneMaxX = zoneMinX + zoneWidth
        
        // Seçilen bölge içinde rastgele pozisyon
        let randomX = CGFloat.random(in: zoneMinX...zoneMaxX)
        let randomY = CGFloat.random(in: minY...maxY)
        
        return CGPoint(x: randomX, y: randomY)
    }
    
    /// Pozisyonun geçerli olup olmadığını kontrol eder
    private func isValidPosition(_ itemRect: CGRect, existingItems: [CGRect]) -> Bool {
        // Ekran sınırları içinde mi?
        guard itemRect.minX >= -sceneSize.width / 2 + safeMargin,
              itemRect.maxX <= sceneSize.width / 2 - safeMargin,
              itemRect.minY >= groundBottomY + safeMargin,
              itemRect.maxY <= skylineY - safeMargin else {
            return false
        }
        
        // Diğer nesnelerle çakışıyor mu?
        for existingRect in existingItems {
            if itemRect.intersects(existingRect) {
                return false
            }
        }
        
        // Minimum mesafeyi koruyor mu?
        for existingRect in existingItems {
            let distance = distanceBetween(itemRect.center, existingRect.center)
            if distance < minItemDistance {
                return false
            }
        }
        
        return true
    }
    
    /// İki nokta arasındaki mesafeyi hesaplar
    private func distanceBetween(_ point1: CGPoint, _ point2: CGPoint) -> CGFloat {
        let dx = point1.x - point2.x
        let dy = point1.y - point2.y
        return sqrt(dx * dx + dy * dy)
    }
    /// Verilen nesneleri sahneye yerleştirir
    func placeItems(_ items: [ItemNode], in scene: SKScene) {
        var placedRects: [CGRect] = []
        
        for item in items {
            // Nesnenin boyutunu al (Scale hesaba katılmış)
            let itemSize = item.actualSize
            
            // Geçerli bir pozisyon bul
            let position = findValidPosition(for: itemSize, existingItems: placedRects)
            
            // Pozisyonu ayarla
            item.position = position
            item.zPosition = 5 // Madenci ile aynı, Background'ın önünde
            
            // Sahneye ekle
            scene.addChild(item)
            
            // Konumu kaydet (çakışma kontrolü için)
            let rect = CGRect(
                x: position.x - itemSize.width / 2,
                y: position.y - itemSize.height / 2,
                width: itemSize.width,
                height: itemSize.height
            )
            placedRects.append(rect)
        }
    }
}

/// CGRect extension for center point
extension CGRect {
    var center: CGPoint {
        return CGPoint(x: midX, y: midY)
    }
}

//
//  CollectibleItem.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import Foundation
import CoreGraphics // CGFloat'ı kullanabilmek için

// Bu bir VERİ MODELİDİR. Görünüm (Node) DEĞİLDİR.
// Bir nesnenin "ne olduğunu" (değeri, ağırlığı) tanımlar.
struct CollectibleItemData {
    let type: CollectibleType
    let value: Int
    let weight: CGFloat // 1.0 (normal), 3.0 (ağır) vb.
}

// Olası toplanabilir türleri
// Olası toplanabilir türleri
enum CollectibleType {
    case gold(size: GoldSize)
    case rock(size: RockSize)
    case diamond
    case mysteryBag
    case bone
    case mole
    case tnt
}

enum GoldSize {
    case small
    case medium
    case large
    case giant // YENİ: Dev altın
}

enum RockSize {
    case small
    case large // medium yerine large kullanıyoruz (Daha anlaşılır)
}

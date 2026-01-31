//
//  ShopView.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SwiftUI

// Bu ekran, GameViewModel'in durumu .shop olduğunda
// (yani bir seviyeyi bitirip diğerine başlarken)
// GameView tarafından (ZStack üzerinde) gösterilir.
struct ShopView: View {
    
    // 1. Ana ViewModel
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        // ZStack, arka planı karartmak için kullanılır
        ZStack {
            // 1. Arka Plan (Yarı şeffaf siyah)
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            // 2. Ana İçerik Kutusu
            VStack(spacing: 20) {
                
                // 3. Başlık
                Text("Mağaza")
                    .font(.system(size: 48, weight: .heavy, design: .serif))
                    .foregroundColor(Color(red: 0.95, green: 0.75, blue: 0.2)) // Altın rengi
                    .shadow(color: .black.opacity(0.5), radius: 3, y: 3)
                
                // 4. Para Bilgisi
                Text("Toplam Paran: $\(viewModel.totalMoney)")
                    .font(.system(size: 22, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(10)
                
                // 5. Satın Alınabilir Eşyalar
                HStack(spacing: 30) {
                    
                    // TODO: Bu butonları ShopViewModel kullanarak
                    // gerçek satın alma mantığına bağla
                    
                    ShopItemButton(title: "Dinamit Al ($100)", icon: "🧨") {
                        // viewModel.buyItem(name: "dynamite")
                        print("Dinamit alındı (simülasyon)")
                    }
                    
                    ShopItemButton(title: "Güç İksiri ($200)", icon: "💪") {
                        // viewModel.buyItem(name: "strength")
                        print("Güç iksiri alındı (simülasyon)")
                    }
                    
                    ShopItemButton(title: "Şans Tılsımı ($300)", icon: "🍀") {
                        // viewModel.buyItem(name: "luck")
                        print("Şans tılsımı alındı (simülasyon)")
                    }
                }
                .padding(.vertical)
                
                // 6. Ayırıcı
                Rectangle()
                    .frame(height: 2)
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.vertical)
                
                // 7. Sonraki Seviye Butonu
                Button {
                    // Mağazadan çık ve bir sonraki seviyeyi başlat
                    viewModel.startLevel()
                } label: {
                    Text("Devam Et (Seviye \(viewModel.currentLevel))")
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .foregroundColor(.black)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 40)
                        .background(Color.green)
                        .cornerRadius(20)
                        .shadow(radius: 5)
                }
                
            }
            .padding(40)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.3, green: 0.2, blue: 0.1),
                        Color(red: 0.1, green: 0.1, blue: 0.1)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.black.opacity(0.7), lineWidth: 4)
            )
            .shadow(color: .black.opacity(0.4), radius: 20)
            .padding(100)
            
        } // ZStack sonu
    }
}

// Mağaza Eşyası Butonu için yardımcı View
struct ShopItemButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Text(icon)
                    .font(.largeTitle)
                Text(title)
                    .font(.headline)
            }
            .padding()
            .frame(minWidth: 150)
            .background(Color.white.opacity(0.1))
            .foregroundColor(.white)
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.3)))
        }
    }
}

#Preview {
    let previewVM = GameViewModel()
    previewVM.totalMoney = 1350
    previewVM.currentLevel = 3 // Mağazaya 2. seviyeyi bitirip gelmiş
    
    return ShopView(viewModel: previewVM)
        .previewInterfaceOrientation(.landscapeLeft)
}

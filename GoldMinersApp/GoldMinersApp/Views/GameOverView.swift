//
//  GameOverView.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SwiftUI

// Bu ekran, GameViewModel'in durumu .levelComplete veya .levelFailed
// olduğunda GameView tarafından (ZStack üzerinde) gösterilir.
struct GameOverView: View {
    
    // 1. Bu, GameView'dan bize "paslanacak" olan ana ViewModel'dir.
    // Hangi mesajı (Kazandın/Kaybettin) göstereceğimizi ve
    // butonların ne yapacağını (Seviye atla / Tekrar dene) bilir.
    @ObservedObject var viewModel: GameViewModel
    
    // Ekranın durumunu (Kazandı/Kaybetti) belirleyen yardımcı değişken
    private var didWin: Bool {
        viewModel.gameState == .levelComplete
    }
    
    var body: some View {
        // ZStack, arka planı karartmak için kullanılır
        ZStack {
            // 1. Arka Plan (Yarı şeffaf siyah)
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            // 2. Ana İçerik Kutusu
            VStack(spacing: 20) {
                
                // 3. Ana Mesaj (Kazandın / Kaybettin)
                Text(didWin ? "Seviye Geçildi!" : "Süre Doldu!")
                    .font(.system(size: 48, weight: .heavy, design: .serif))
                    .foregroundColor(didWin ? .green : .red)
                    .shadow(color: .black.opacity(0.5), radius: 3, y: 3)
                
                // 4. Skor Bilgisi
                VStack {
                    Text("Toplanan Skor")
                        .font(.headline)
                    Text("$\(viewModel.currentScore)")
                        .font(.system(size: 36, weight: .bold, design: .serif))
                }
                .foregroundColor(.white.opacity(0.9))
                
                // 5. Hedef Bilgisi
                VStack {
                    Text("Hedef Skor")
                        .font(.headline)
                    Text("$\(viewModel.targetScore)")
                        .font(.system(size: 24, weight: .medium, design: .serif))
                }
                .foregroundColor(.white.opacity(0.7))
                
                // 6. Ayırıcı
                Rectangle()
                    .frame(height: 2)
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.vertical)
                
                // 7. Eylem Butonu
                Button {
                    // Butona basıldığında viewModel'deki ilgili fonksiyonu çağır
                    if didWin {
                        // Kazandıysak, sonraki seviyeyi hazırla (Mağazayı tetikler)
                        viewModel.prepareNextLevel()
                    } else {
                        // Kaybettiysek, tekrar denemeyi hazırla (Mağazayı tetikler)
                        viewModel.prepareToRetryLevel()
                    }
                } label: {
                    Text(didWin ? "Mağazaya Git" : "Tekrar Dene")
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .foregroundColor(.black)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 40)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.white, Color.gray.opacity(0.8)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(20)
                        .shadow(radius: 5)
                }
                
            }
            .padding(40)
            .background(
                // Koyu, rustik bir arka plan
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.3, green: 0.2, blue: 0.1), // Koyu Kahve
                        Color(red: 0.1, green: 0.1, blue: 0.1)  // Neredeyse Siyah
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
            .padding(100) // Ekranın kenarlarından boşluk
            
        } // ZStack sonu
    }
}

#Preview {
    // Kazandın durumunu önizle
    let winVM = GameViewModel()
    winVM.gameState = .levelComplete
    winVM.currentScore = 1250
    winVM.targetScore = 1000
    
    // Kaybettin durumunu önizle
    let loseVM = GameViewModel()
    loseVM.gameState = .levelFailed
    loseVM.currentScore = 350
    loseVM.targetScore = 1000
    
    return Group {
        GameOverView(viewModel: winVM)
            .previewDisplayName("Kazandı")
        GameOverView(viewModel: loseVM)
            .previewDisplayName("Kaybetti")
    }
    .previewInterfaceOrientation(.landscapeLeft)
}

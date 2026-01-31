//
//  HUDView.swift
//  GoldMinerApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SwiftUI

// Bu, oyunun içindeyken Skor, Hedef ve Zamanı gösteren
// SwiftUI arayüzüdür (Head-Up Display).
struct HUDView: View {
    
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        // Orijinal Gold Miner sarı paneli
        HStack(spacing: 0) {
            // Sol Taraf: Money ve Goal
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Money")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
                    Text("$\(viewModel.currentMoney)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Goal")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
                    Text("$\(viewModel.targetScore)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
                }
            }
            
            Spacer()
            
            // Sağ Taraf: Time ve Level
            VStack(alignment: .trailing, spacing: 2) {
                Text("Time: \(viewModel.timeLeft)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(viewModel.timeLeft <= 10 ? .red : Color(red: 0.2, green: 0.1, blue: 0.0))
                Text("Level: \(viewModel.currentLevel)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .frame(maxWidth: .infinity)
        // Arkaplan rengini ve kenarlığı kaldırdık (SpriteKit asset'i görünebilsin diye)
        .background(Color.clear) 
        // .overlay(...) kaldırıldı
        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
    }
}

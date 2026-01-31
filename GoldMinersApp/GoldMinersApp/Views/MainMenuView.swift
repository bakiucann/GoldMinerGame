//
//  ContentView.swift
//  GoldMinersApp
//
//  Created by Baki Uçan on 9.11.2025.
//

import SwiftUI

struct MainMenuView: View {
    var body: some View {
        // 1. Sayfalar arası geçiş için NavigationStack
        NavigationStack {
            ZStack {
                // 2. Arka Plan (Asset gerektirmeyen, koyu ve rustik bir gradient)
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.3, green: 0.2, blue: 0.1), // Koyu Kahve
                        Color(red: 0.1, green: 0.1, blue: 0.1)  // Neredeyse Siyah
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // 3. Ana İçerik
                VStack(spacing: 30) {
                    
                    Spacer() // İçeriği dikeyde ortalamak için
                    
                    // 4. Oyun Başlığı (Klasik ve "Gold" görünümlü)
                    Text("Gold Miner")
                    // Serif (tırnaklı) font, klasik bir his verir
                        .font(.system(size: 72, weight: .heavy, design: .serif))
                    // Altın rengi
                        .foregroundColor(Color(red: 0.95, green: 0.75, blue: 0.2))
                    // Öne çıkması için siyah gölge
                        .shadow(color: .black.opacity(0.7), radius: 5, x: 0, y: 5)
                        .padding(.bottom, 40) // Butonla arasına boşluk
                    
                    // 5. "Oyunu Başlat" Butonu (NavigationLink)
                    // Planımızdaki gibi GameView'a yönlendirir
                    NavigationLink(destination:
                                    // GameView'a giderken "Geri" butonunu gizle
                                   GameView().navigationBarBackButtonHidden(true)
                    ) {
                        // Butonun "etiket" (Label) kısmını burada tasarlıyoruz
                        Text("Oyunu Başlat")
                            .font(.system(size: 24, weight: .bold, design: .serif))
                            .foregroundColor(.black) // Altın rengi üstüne siyah yazı
                        // .padding(.symmetric(vertical: 15, horizontal: 50)) // <-- BU HATALI SATIRI SİLİN
                            .padding(.vertical, 15)   // <-- BU SATIRI EKLEYİN
                            .padding(.horizontal, 50) // <-- BU SATIRI EKLEYİN
                            .background(
                                // Parlak bir altın gradienti
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 1.0, green: 0.9, blue: 0.5),  // Açık Altın
                                        Color(red: 0.8, green: 0.6, blue: 0.1) // Koyu Altın
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Capsule()) // Kenarları yuvarlat
                            .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                            .overlay(
                                // Dışına siyah bir çerçeve
                                Capsule()
                                    .stroke(Color.black.opacity(0.7), lineWidth: 3)
                            )
                    }
                    
                    // 6. Diğer Butonlar (Gelecekte eklenebilir)
                    Button("Yüksek Skorlar") {
                        // TODO: Yüksek skorlar ekranı burada açılacak
                    }
                    .font(.system(size: 20, weight: .medium, design: .serif))
                    .foregroundColor(.white.opacity(0.7)) // Daha az öne çıkan renk
                    // .padding(.symmetric(vertical: 10, horizontal: 30)) // <-- BU HATALI SATIRI SİLİN
                    .padding(.vertical, 10)   // <-- BU SATIRI EKLEYİN
                    .padding(.horizontal, 30) // <-- BU SATIRI EKLEYİN
                    .background(Color.black.opacity(0.3)) // Sönük arka plan
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.black.opacity(0.5), lineWidth: 1))
                    
                    Spacer() // İçeriği dikeyde ortalamak için
                    Spacer()
                    
                } // End of VStack
            } // End of ZStack
            .navigationBarHidden(true) // Üstteki navigasyon çubuğunu gizle
        } // End of NavigationStack
        // Tam ekran, sürükleyici bir oyun deneyimi için saat/batarya çubuğunu gizle
        .statusBarHidden(true)
    }
}

// Önizleme ayarları
#Preview {
    MainMenuView()
    // Önizlemeyi YATAY (landscape) modda göster
        .previewInterfaceOrientation(.landscapeLeft)
}

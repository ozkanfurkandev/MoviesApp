//
//  AppColors.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation
import SwiftUI

struct AppColors {
    // Yeni renk paleti
    static let primary = Color(hex: "#E3072A")      // Kırmızı - Ana renk
    static let secondary = Color(hex: "#098A74")    // Yeşil - İkincil renk
    static let accent = Color(hex: "#E29E23")       // Sarı - Vurgu rengi
    static let orange = Color(hex: "#E47823")       // Turuncu - Uyarı/Buton
    static let blue = Color(hex: "#5FACC7")         // Mavi - Bilgi/Link
    
    // Eski renkler (geriye uyumluluk için)
    static let mainColor = primary
    static let textColor = Color.primary
    static let white = Color.white
    static let red = primary
    
    // Ek renkler
    static let background = Color(.systemBackground)
    static let cardBackground = Color(.secondarySystemBackground)
    static let lightGray = Color(.systemGray5)
}

// Color extension for hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

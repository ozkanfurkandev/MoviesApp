//
//  MovieListItem.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct MovieListItem: View {
    let movie: Movie
    let onFavoriteToggle: () -> Void
    let isFavorite: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Film Resmi
            AsyncImage(url: URL(string: "http://kasimadalan.pe.hu/movies/images/\(movie.image ?? "")")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 80, height: 120)
            .cornerRadius(8)
            .clipped()
            
            // Film Bilgileri
            VStack(alignment: .leading, spacing: 4) {
                Text(movie.name ?? "")
                    .font(.headline)
                    .foregroundColor(AppColors.textColor)
                    .lineLimit(2)
                
                Text("Yönetmen: \(movie.director ?? "")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Kategori: \(movie.category ?? "")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Yıl: \(String(movie.year ?? 0))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    // Rating Stars
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= Int(movie.rating ?? 0) ? "star.fill" : "star")
                                .foregroundColor(AppColors.accent)
                                .font(.caption)
                        }
                    }
                    
                    Text(String(format: "%.1f", movie.rating ?? 0.0))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(movie.price ?? 0) ₺")
                        .font(.headline)
                        .foregroundColor(AppColors.secondary)
                        .fontWeight(.bold)
                }
            }
            
            Spacer()
            
            // Favori Butonu
            Button(action: onFavoriteToggle) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(isFavorite ? AppColors.primary : .gray)
                    .font(.title2)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
    }
}


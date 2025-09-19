//
//  FavoritesScreen.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct FavoritesScreen: View {
    @ObservedObject var movieViewModel: MovieViewModel
    @ObservedObject var cartViewModel: CartViewModel
    @Environment(\.dismiss) private var dismiss
    
    var favoriteMovies: [Movie] {
        movieViewModel.moviesList.filter { movie in
            movieViewModel.isFavorite(movieId: movie.id ?? 0)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if favoriteMovies.isEmpty {
                    // Boş Favoriler
                    VStack(spacing: 20) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 80))
                            .foregroundColor(AppColors.secondary)
                        
                        Text("Henüz Favori Film Yok")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.textColor)
                        
                        Text("Film listesinden kalp ikonuna tıklayarak\nfavori film ekleyebilirsiniz")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        // Ana sayfaya git butonu
                        Button(action: {
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "film")
                                Text("Filmlere Göz At")
                            }
                            .foregroundColor(AppColors.white)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Favori Filmler Listesi
                    List(favoriteMovies) { movie in
                        NavigationLink(destination: MovieDetailScreen(movie: movie, cartViewModel: cartViewModel)) {
                            FavoriteMovieItem(
                                movie: movie,
                                onFavoriteToggle: {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        movieViewModel.toggleFavorite(movieId: movie.id ?? 0)
                                    }
                                }
                            )
                        }
                        .listRowBackground(AppColors.cardBackground)
                    }
                    .listStyle(PlainListStyle())
                    .scrollContentBackground(.hidden)
                    .background(AppColors.background)
                }
            }
            .navigationTitle("Favorilerim")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tamam") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.secondary)
                }
            }
        }
    }
}

struct FavoriteMovieItem: View {
    let movie: Movie
    let onFavoriteToggle: () -> Void
    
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
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondary)
                        .fontWeight(.semibold)
                }
            }
            
            Spacer()
            
            // Favoriden Çıkar Butonu
            Button(action: onFavoriteToggle) {
                Image(systemName: "heart.fill")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
    }
}

//
//  MovieDetailScreen.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct MovieDetailScreen: View {
    let movie: Movie
    @ObservedObject var cartViewModel: CartViewModel
    @State private var selectedAmount = 1
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Film Resmi
                AsyncImage(url: URL(string: "http://kasimadalan.pe.hu/movies/images/\(movie.image ?? "")")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                                .font(.system(size: 50))
                        )
                }
                .frame(height: 400)
                .cornerRadius(15)
                .clipped()
                
                VStack(alignment: .leading, spacing: 12) {
                    // Film Adı
                    Text(movie.name ?? "")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textColor)
                    
                    // Yönetmen ve Yıl
                    HStack {
                        Text("Yönetmen:")
                            .foregroundColor(.secondary)
                        Text(movie.director ?? "")
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.textColor)
                        
                        Spacer()
                        
                        Text("Yıl:")
                            .foregroundColor(.secondary)
                        Text("\(String(movie.year ?? 0))")
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.textColor)
                    }
                    
                    // Kategori
                    HStack {
                        Text("Kategori:")
                            .foregroundColor(.secondary)
                        Text(movie.category ?? "")
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(AppColors.blue.opacity(0.2))
                            .foregroundColor(AppColors.blue)
                            .cornerRadius(15)
                    }
                    
                    // Rating
                    HStack {
                        Text("Puan:")
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= Int(movie.rating ?? 0) ? "star.fill" : "star")
                                    .foregroundColor(AppColors.accent)
                            }
                        }
                        
                        Text(String(format: "%.1f", movie.rating ?? 0.0))
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.textColor)
                        
                        Spacer()
                    }
                    
                    // Açıklama
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Açıklama")
                            .font(.headline)
                            .foregroundColor(AppColors.textColor)
                        
                        Text(movie.description ?? "")
                            .foregroundColor(.secondary)
                            .lineLimit(nil)
                    }
                    
                    Divider()
                    
                    // Fiyat ve Adet Seçimi
                    VStack(spacing: 16) {
                        HStack {
                            Text("Fiyat:")
                                .font(.headline)
                                .foregroundColor(AppColors.textColor)
                            
                            Spacer()
                            
                            Text("\(movie.price ?? 0) ₺")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.secondary)
                        }
                        
                        // Adet Seçimi
                        HStack {
                            Text("Adet:")
                                .font(.headline)
                                .foregroundColor(AppColors.textColor)
                            
                            Spacer()
                            
                            HStack(spacing: 15) {
                                Button(action: {
                                    if selectedAmount > 1 {
                                        selectedAmount -= 1
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(selectedAmount > 1 ? AppColors.orange : .gray)
                                        .font(.title2)
                                }
                                .disabled(selectedAmount <= 1)
                                
                                Text("\(selectedAmount)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(AppColors.textColor)
                                    .frame(minWidth: 30)
                                
                                Button(action: {
                                    if selectedAmount < 10 {
                                        selectedAmount += 1
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(selectedAmount < 10 ? AppColors.secondary : .gray)
                                        .font(.title2)
                                }
                                .disabled(selectedAmount >= 10)
                            }
                        }
                        
                        // Toplam Fiyat
                        HStack {
                            Text("Toplam:")
                                .font(.headline)
                                .foregroundColor(AppColors.textColor)
                            
                            Spacer()
                            
                            Text("\((movie.price ?? 0) * selectedAmount) ₺")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.primary)
                        }
                        .padding(.top, 8)
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [AppColors.blue.opacity(0.05), AppColors.secondary.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    
                    // Sepete Ekle Butonu
                    Button(action: {
                        addToCart()
                    }) {
                        HStack {
                            Image(systemName: "cart.badge.plus")
                            Text("Sepete Ekle")
                        }
                        .foregroundColor(AppColors.white)
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .disabled(cartViewModel.isLoading)
                    
                    if cartViewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Text("Sepete ekleniyor...")
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding()
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle("Film Detayı")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Bilgi", isPresented: $showingAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func addToCart() {
        Task {
            await cartViewModel.addToCart(movie: movie, orderAmount: selectedAmount)
            
            DispatchQueue.main.async {
                alertMessage = "\(movie.name ?? "") filmi \(selectedAmount) adet sepete eklendi!"
                showingAlert = true
            }
        }
    }
}


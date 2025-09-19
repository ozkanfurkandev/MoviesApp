//
//  CartScreen.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct CartScreen: View {
    @ObservedObject var cartViewModel: CartViewModel
    @State private var showingDeleteAlert = false
    @State private var movieToDelete: CartMovie?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if cartViewModel.isLoading {
                    ProgressView("Sepet yükleniyor...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .foregroundStyle(AppColors.textColor)
                } else if cartViewModel.cartMovies.isEmpty {
                    // Boş Sepet
                    VStack(spacing: 20) {
                        Image(systemName: "cart.badge.questionmark")
                            .font(.system(size: 80))
                            .foregroundColor(AppColors.secondary)
                        
                        Text("Sepetiniz Boş")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.textColor)
                        
                        Text("Film eklemek için ana sayfaya gidin")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        // Ana sayfaya git butonu
                        Button(action: {
                            dismiss() // Sepet ekranından çık ve ana sayfaya dön
                        }) {
                            HStack {
                                Image(systemName: "film")
                                Text("Filmlere Göz At")
                            }
                            .foregroundColor(AppColors.white)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [AppColors.secondary, AppColors.blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Sepet İçeriği
                    VStack(spacing: 0) {
                        // Sepet Listesi
                        List {
                            ForEach(cartViewModel.cartMovies, id: \.cartId) { cartMovie in
                                CartItemView(
                                    cartMovie: cartMovie,
                                    onDelete: {
                                        movieToDelete = cartMovie
                                        showingDeleteAlert = true
                                    },
                                    onAmountUpdate: { newAmount in
                                        cartViewModel.updateCartItemAmount(cartMovie: cartMovie, newAmount: newAmount)
                                    }
                                )
                            }
                        }
                        .listStyle(PlainListStyle())
                        
                        // Toplam ve Checkout Bölümü
                        VStack(spacing: 16) {
                            Divider()
                            
                            // Toplam Bilgiler
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Toplam Ürün:")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(cartViewModel.getCartItemCount()) adet")
                                        .fontWeight(.semibold)
                                        .foregroundColor(AppColors.textColor)
                                }
                                
                                HStack {
                                    Text("Toplam Tutar:")
                                        .font(.headline)
                                        .foregroundColor(AppColors.textColor)
                                    Spacer()
                                    Text("\(cartViewModel.totalPrice) ₺")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(AppColors.primary)
                                }
                            }
                            
                            // Checkout Butonu (Şimdilik sadece görsel)
                            Button(action: {
                                // Checkout işlemi burada yapılabilir
                            }) {
                                HStack {
                                    Image(systemName: "creditcard")
                                    Text("Satın Al")
                                }
                                .foregroundColor(AppColors.white)
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(
                                    LinearGradient(
                                        colors: [AppColors.secondary, AppColors.blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                            }
                            .disabled(cartViewModel.cartMovies.isEmpty)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                    }
                }
            }
            .navigationTitle("Sepetim")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                Task {
                    await cartViewModel.loadCartMovies()
                }
            }
            .onDisappear {
                // Sepet ekranından çıkarken değişiklikleri backend'e senkronize et
                Task {
                    await cartViewModel.syncCartToBackend()
                }
            }
            .alert("Film Silinsin mi?", isPresented: $showingDeleteAlert, presenting: movieToDelete) { movie in
                Button("İptal", role: .cancel) { }
                Button("Sil", role: .destructive) {
                    if let cartId = movie.cartId {
                        Task {
                            await cartViewModel.deleteFromCart(cartId: cartId)
                        }
                    }
                }
            } message: { movie in
                Text("\(movie.name ?? "") filmini sepetinizden kaldırmak istediğinizden emin misiniz?")
            }
        }
    }
}

struct CartItemView: View {
    let cartMovie: CartMovie
    let onDelete: () -> Void
    let onAmountUpdate: (Int) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Film Resmi
            AsyncImage(url: URL(string: "http://kasimadalan.pe.hu/movies/images/\(cartMovie.image ?? "")")) { image in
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
            .frame(width: 60, height: 90)
            .cornerRadius(8)
            .clipped()
            
            // Film Bilgileri
            VStack(alignment: .leading, spacing: 4) {
                Text(cartMovie.name ?? "")
                    .font(.headline)
                    .foregroundColor(AppColors.textColor)
                    .lineLimit(2)
                
                // Adet Kontrol Butonları
                HStack {
                    Text("Adet:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        Button(action: {
                            let currentAmount = cartMovie.orderAmount ?? 1
                            print("Eksi butonuna basıldı. Mevcut miktar: \(currentAmount)")
                            if currentAmount > 1 {
                                onAmountUpdate(currentAmount - 1)
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor((cartMovie.orderAmount ?? 1) > 1 ? AppColors.orange : .gray)
                                .font(.title2)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled((cartMovie.orderAmount ?? 1) <= 1)
                        
                        Text("\(cartMovie.orderAmount ?? 1)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.textColor)
                            .frame(minWidth: 30)
                        
                        Button(action: {
                            let currentAmount = cartMovie.orderAmount ?? 1
                            print("Artı butonuna basıldı. Mevcut miktar: \(currentAmount)")
                            if currentAmount < 10 {
                                onAmountUpdate(currentAmount + 1)
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor((cartMovie.orderAmount ?? 1) < 10 ? AppColors.secondary : .gray)
                                .font(.title2)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled((cartMovie.orderAmount ?? 1) >= 10)
                    }
                }
                
                Text("Birim Fiyat: \(cartMovie.price ?? 0) ₺")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Toplam: \((cartMovie.price ?? 0) * (cartMovie.orderAmount ?? 1)) ₺")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.secondary)
            }
            
            Spacer()
            
            // Silme Butonu
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
            }
        }
        .padding(.vertical, 8)
    }
}


//
//  CartViewModel.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation

@MainActor
class CartViewModel : ObservableObject {
    @Published var cartMovies: [CartMovie] = []
    @Published var isLoading: Bool = false
    @Published var totalPrice: Int = 0
    
    private let movieRepository = MovieRepository()
    
    func addToCart(movie: Movie, orderAmount: Int) async {
        isLoading = true
        print("🎬 Film sepete ekleniyor: \(movie.name ?? ""), Miktar: \(orderAmount)")
        
        do {
            // Basitleştirilmiş yaklaşım: Önce API'ye ekle, sonra sepeti yenile
            try await movieRepository.addToCart(movie: movie, orderAmount: orderAmount)
            print("✅ API'ye başarıyla eklendi")
            
            // Sepeti yenile
            await loadCartMovies()
            print("✅ Sepet yenilendi. Toplam film sayısı: \(cartMovies.count)")
            
        } catch {
            print("❌ Sepete ekleme hatası: \(error)")
        }
        isLoading = false
    }
    
    func loadCartMovies() async {
        isLoading = true
        do {
            cartMovies = try await movieRepository.getCartMovies()
            calculateTotalPrice()
        } catch {
            print("Sepet yükleme hatası: \(error)")
        }
        isLoading = false
    }
    
    func deleteFromCart(cartId: Int) async {
        isLoading = true
        do {
            // Önce local'den sil
            let movieToDelete = cartMovies.first { $0.cartId == cartId }
            cartMovies.removeAll { $0.cartId == cartId }
            print("Film local'den silindi: \(movieToDelete?.name ?? "")")
            
            // API'den de sil
            try await movieRepository.deleteFromCart(cartId: cartId)
            print("Film API'den silindi. Sepet durumu: \(cartMovies.count) film")
            
            // Toplam fiyatı güncelle
            calculateTotalPrice()
        } catch {
            print("Sepetten silme hatası: \(error)")
            // Hata durumunda sepeti yeniden yükle
            await loadCartMovies()
        }
        isLoading = false
    }
    
    // HATA DÜZELTİLDİ: Toplam fiyat hesaplaması doğru şekilde yapılıyor
    private func calculateTotalPrice() {
        totalPrice = cartMovies.reduce(0) { total, cartMovie in
            let moviePrice = cartMovie.price ?? 0
            let amount = cartMovie.orderAmount ?? 1
            let itemTotal = moviePrice * amount
            print("Film: \(cartMovie.name ?? ""), Fiyat: \(moviePrice), Adet: \(amount), Toplam: \(itemTotal)")
            return total + itemTotal
        }
        print("Genel toplam: \(totalPrice) ₺")
    }
    
    func getCartItemCount() -> Int {
        return cartMovies.reduce(0) { total, cartMovie in
            return total + (cartMovie.orderAmount ?? 1)
        }
    }
    
    // Sepetteki filmin miktarını güncelle (sadece local olarak)
    func updateCartItemAmount(cartMovie: CartMovie, newAmount: Int) {
        print("updateCartItemAmount çağrıldı - Film: \(cartMovie.name ?? ""), Eski miktar: \(cartMovie.orderAmount ?? 0), Yeni miktar: \(newAmount)")
        
        if newAmount <= 0 {
            // Miktar 0 ise filmi sepetten kaldır
            cartMovies.removeAll { $0.cartId == cartMovie.cartId }
            print("Film sepetten kaldırıldı")
        } else {
            // Mevcut filmin miktarını güncelle
            if let index = cartMovies.firstIndex(where: { $0.cartId == cartMovie.cartId }) {
                cartMovies[index].orderAmount = newAmount
                print("Film miktarı güncellendi - Index: \(index), Yeni miktar: \(newAmount)")
            } else {
                print("Film bulunamadı!")
            }
        }
        calculateTotalPrice()
        print("Toplam fiyat: \(totalPrice) ₺")
    }
    
    // Sepetteki değişiklikleri backend'e senkronize et
    func syncCartToBackend() async {
        isLoading = true
        do {
            // Önce tüm sepeti temizle
            let currentCart = try await movieRepository.getCartMovies()
            for cartMovie in currentCart {
                try await movieRepository.deleteFromCart(cartId: cartMovie.cartId ?? 0)
            }
            
            // Güncel sepeti tekrar ekle
            for cartMovie in cartMovies {
                let movie = Movie()
                movie.id = cartMovie.cartId
                movie.name = cartMovie.name
                movie.image = cartMovie.image
                movie.price = cartMovie.price
                movie.category = cartMovie.category
                movie.rating = cartMovie.rating
                movie.year = cartMovie.year
                movie.director = cartMovie.director
                movie.description = cartMovie.description
                
                try await movieRepository.addToCart(movie: movie, orderAmount: cartMovie.orderAmount ?? 1)
            }
        } catch {
            print("Sepet senkronizasyon hatası: \(error)")
        }
        isLoading = false
    }
}

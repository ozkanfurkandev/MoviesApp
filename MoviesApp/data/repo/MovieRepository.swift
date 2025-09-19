//
//  MovieRepository.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation

class MovieRepository {
    private let baseUrl = "http://kasimadalan.pe.hu/movies/"
    private let userName = "furkan_ozkan" // Sabit kullanıcı adı
    
    // Tüm filmleri getir
    func getAllMovies() async throws -> [Movie] {
        let apiUrl = "\(baseUrl)getAllMovies.php"
        
        guard let url = URL(string: apiUrl) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let movieResponse = try JSONDecoder().decode(MovieResponse.self, from: data)
        
        return movieResponse.movies ?? []
    }
    
    // Sepete film ekleme - Duplicate önleme ile
    func addToCart(movie: Movie, orderAmount: Int) async throws {
        print("🌐 API'ye film ekleniyor: \(movie.name ?? ""), Miktar: \(orderAmount)")
        
        do {
            // Önce mevcut sepeti kontrol et
            let currentCartMovies = try await getCartMovies()
            print("📋 Mevcut sepet filmleri: \(currentCartMovies.count) adet")
            
            // Aynı film var mı kontrol et
            if let existingMovie = currentCartMovies.first(where: { $0.name == movie.name }) {
                print("🔄 Mevcut film bulundu. CartId: \(existingMovie.cartId ?? -1), Mevcut miktar: \(existingMovie.orderAmount ?? 0)")
                
                do {
                    // Mevcut filmi sil
                    try await deleteFromCart(cartId: existingMovie.cartId ?? 0)
                    print("🗑️ Eski kayıt silindi")
                    
                    // Yeni toplam miktarla tekrar ekle
                    let newTotalAmount = (existingMovie.orderAmount ?? 0) + orderAmount
                    try await insertNewMovie(movie: movie, orderAmount: newTotalAmount)
                    print("➕ Yeni toplam miktarla eklendi: \(newTotalAmount)")
                } catch {
                    print("❌ Eski kayıt silme/yeniden ekleme hatası: \(error)")
                    throw error
                }
                
            } else {
                // Yeni film ise direkt ekle
                print("🆕 Yeni film ekleniyor")
                do {
                    try await insertNewMovie(movie: movie, orderAmount: orderAmount)
                    print("✅ Yeni film başarıyla eklendi")
                } catch {
                    print("❌ Yeni film ekleme hatası: \(error)")
                    throw error
                }
            }
        } catch {
            print("❌ addToCart genel hatası: \(error)")
            throw error
        }
    }
    
    // Yeni film ekleme helper fonksiyonu
    private func insertNewMovie(movie: Movie, orderAmount: Int) async throws {
        let apiUrl = "\(baseUrl)insertMovie.php"
        
        guard let url = URL(string: apiUrl) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        // URL encoding ile özel karakterleri güvenli hale getir
        let name = movie.name?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let image = movie.image?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let category = movie.category?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let director = movie.director?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let description = movie.description?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        // API'ye gönderilecek parametreler
        let postString = "name=\(name)&image=\(image)&price=\(movie.price ?? 0)&category=\(category)&rating=\(movie.rating ?? 0.0)&year=\(movie.year ?? 0)&director=\(director)&description=\(description)&orderAmount=\(orderAmount)&userName=\(userName)"
        
        print("📤 Gönderilen parametreler: \(postString)")
        
        request.httpBody = postString.data(using: .utf8)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let crudResponse = try JSONDecoder().decode(CRUDResponse.self, from: data)
        print("📥 API Response: success=\(crudResponse.success ?? -1), message=\(crudResponse.message ?? "boş")")
        
        if crudResponse.success != 1 {
            print("❌ API Hatası: \(crudResponse.message ?? "Bilinmeyen hata")")
            throw NSError(domain: "CartError", code: -1, userInfo: [NSLocalizedDescriptionKey: crudResponse.message ?? "Sepete ekleme başarısız"])
        } else {
            print("✅ API başarılı!")
        }
    }
    
    // Sepetteki filmleri getir
    func getCartMovies() async throws -> [CartMovie] {
        print("📦 Sepet filmleri getiriliyor...")
        
        let apiUrl = "\(baseUrl)getMovieCart.php"
        
        guard let url = URL(string: apiUrl) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let postString = "userName=\(userName)"
        request.httpBody = postString.data(using: .utf8)
        
        print("📤 Sepet parametreleri: \(postString)")
        
        let (data, _) = try await URLSession.shared.data(for: request)
        
        // Raw response'u kontrol et
        if let responseString = String(data: data, encoding: .utf8) {
            print("📥 Ham API Response: \(responseString)")
        }
        
        // Eğer response boş ise veya JSON değilse, boş array döndür
        guard !data.isEmpty else {
            print("⚠️ Boş response alındı, boş sepet döndürülüyor")
            return []
        }
        
        do {
            let cartResponse = try JSONDecoder().decode(CartMovieResponse.self, from: data)
            print("✅ JSON başarıyla decode edildi. Film sayısı: \(cartResponse.movie_cart?.count ?? 0)")
            return cartResponse.movie_cart ?? []
        } catch {
            print("❌ JSON Decode Hatası: \(error)")
            // JSON decode hatası durumunda boş sepet döndür
            print("⚠️ JSON hatası nedeniyle boş sepet döndürülüyor")
            return []
        }
    }
    
    // Sepetten film silme - Hata kontrolü eklendi
    func deleteFromCart(cartId: Int) async throws {
        print("🗑️ Film siliniyor. CartId: \(cartId)")
        
        let apiUrl = "\(baseUrl)deleteMovie.php"
        
        guard let url = URL(string: apiUrl) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let postString = "cartId=\(cartId)&userName=\(userName)"
        
        print("📤 Silme parametreleri: \(postString)")
        
        request.httpBody = postString.data(using: .utf8)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let crudResponse = try JSONDecoder().decode(CRUDResponse.self, from: data)
        print("📥 Silme Response: success=\(crudResponse.success ?? -1), message=\(crudResponse.message ?? "boş")")
        
        // HATA DÜZELTİLDİ: API başarısızlık durumunu kontrol et
        if crudResponse.success != 1 {
            print("❌ Silme API Hatası: \(crudResponse.message ?? "Bilinmeyen hata")")
            throw NSError(domain: "CartError", code: -2, userInfo: [NSLocalizedDescriptionKey: crudResponse.message ?? "Sepetten silme başarısız"])
        } else {
            print("✅ Silme başarılı!")
        }
    }
    
    // Film resmi URL'ini oluştur
    func getImageUrl(imageName: String) -> String {
        return "\(baseUrl)images/\(imageName)"
    }
    
    // Filmleri arama
    func searchMovies(searchText: String, movies: [Movie]) -> [Movie] {
        if searchText.isEmpty {
            return movies
        }
        return movies.filter { movie in
            movie.name?.lowercased().contains(searchText.lowercased()) ?? false ||
            movie.director?.lowercased().contains(searchText.lowercased()) ?? false ||
            movie.category?.lowercased().contains(searchText.lowercased()) ?? false
        }
    }
    
    // Filmleri kategoriye göre filtrele
    func filterMoviesByCategory(movies: [Movie], category: String) -> [Movie] {
        if category == "Tümü" || category.isEmpty {
            return movies
        }
        return movies.filter { $0.category?.lowercased() == category.lowercased() }
    }
    
    // Filmleri sırala
    enum SortOption: String, CaseIterable {
        case name = "İsim"
        case year = "Yıl"
        case rating = "Puan"
        case priceAsc = "Fiyat (Artan)"
        case priceDesc = "Fiyat (Azalan)"
    }
    
    func sortMovies(movies: [Movie], by sortOption: SortOption) -> [Movie] {
        switch sortOption {
        case .name:
            return movies.sorted { ($0.name ?? "") < ($1.name ?? "") }
        case .year:
            return movies.sorted { ($0.year ?? 0) > ($1.year ?? 0) }
        case .rating:
            return movies.sorted { ($0.rating ?? 0.0) > ($1.rating ?? 0.0) }
        case .priceAsc:
            return movies.sorted { ($0.price ?? 0) < ($1.price ?? 0) }
        case .priceDesc:
            return movies.sorted { ($0.price ?? 0) > ($1.price ?? 0) }
        }
    }
}

//
//  MovieViewModel.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation

@MainActor
class MovieViewModel : ObservableObject {
    @Published var moviesList: [Movie] = []
    @Published var filteredMovies: [Movie] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: String = "Tümü"
    @Published var selectedSortOption: MovieRepository.SortOption = .name
    @Published var isLoading: Bool = false
    @Published var favoriteMovies: Set<Int> = []
    
    private let movieRepository = MovieRepository()
    
    init() {
        loadFavorites()
    }
    
    func loadMovies() async {
        isLoading = true
        do {
            moviesList = try await movieRepository.getAllMovies()
            applyFiltersAndSort()
        } catch {
            print("Film yükleme hatası: \(error)")
        }
        isLoading = false
    }
    
    func searchMovies() {
        applyFiltersAndSort()
    }
    
    func filterByCategory() {
        applyFiltersAndSort()
    }
    
    func sortMovies() {
        applyFiltersAndSort()
    }
    
    func applyFiltersAndSort() {
        var result = moviesList
        
        // Arama filtresi uygula
        result = movieRepository.searchMovies(searchText: searchText, movies: result)
        
        // Kategori filtresi uygula
        result = movieRepository.filterMoviesByCategory(movies: result, category: selectedCategory)
        
        // Sıralama uygula
        result = movieRepository.sortMovies(movies: result, by: selectedSortOption)
        
        filteredMovies = result
    }
    
    func getUniqueCategories() -> [String] {
        let categories = Set(moviesList.compactMap { $0.category })
        return ["Tümü"] + Array(categories).sorted()
    }
    
    func toggleFavorite(movieId: Int) {
        if favoriteMovies.contains(movieId) {
            favoriteMovies.remove(movieId)
        } else {
            favoriteMovies.insert(movieId)
        }
        saveFavorites()
    }
    
    func isFavorite(movieId: Int) -> Bool {
        return favoriteMovies.contains(movieId)
    }
    
    private func saveFavorites() {
        let favoritesArray = Array(favoriteMovies)
        UserDefaults.standard.set(favoritesArray, forKey: "FavoriteMovies")
    }
    
    private func loadFavorites() {
        let favoritesArray = UserDefaults.standard.array(forKey: "FavoriteMovies") as? [Int] ?? []
        favoriteMovies = Set(favoritesArray)
    }
}

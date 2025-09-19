//
//  MainScreen.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct MainScreen: View {
    
    init(){
        NavigationBarStyle.setupNavigationBar()
    }
    
    @StateObject private var movieViewModel = MovieViewModel()
    @StateObject private var cartViewModel = CartViewModel()
    @State private var showingFilters = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filtre ve Sıralama Bar
                filterBar
                
                // Film Listesi
                Group {
                    if movieViewModel.isLoading {
                        ProgressView("Filmler yükleniyor...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .foregroundStyle(AppColors.textColor)
                    } else if movieViewModel.filteredMovies.isEmpty {
                        Text("Film bulunamadı")
                            .foregroundStyle(AppColors.textColor)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List(movieViewModel.filteredMovies) { movie in
                            NavigationLink(destination: MovieDetailScreen(movie: movie, cartViewModel: cartViewModel)) {
                                MovieListItem(
                                    movie: movie,
                                    onFavoriteToggle: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            movieViewModel.toggleFavorite(movieId: movie.id ?? 0)
                                        }
                                    },
                                    isFavorite: movieViewModel.isFavorite(movieId: movie.id ?? 0)
                                )
                            }
                            .listRowBackground(AppColors.cardBackground)
                        }
                        .listStyle(PlainListStyle())
                        .scrollContentBackground(.hidden)
                        .background(AppColors.background)
                    }
                }
            }
            .navigationTitle("Filmler")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        // Favoriler Butonu
                        NavigationLink(destination: FavoritesScreen(movieViewModel: movieViewModel, cartViewModel: cartViewModel)) {
                            ZStack {
                                Image(systemName: "heart")
                                    .foregroundColor(AppColors.white)
                                
                                if movieViewModel.favoriteMovies.count > 0 {
                                    Text("\(movieViewModel.favoriteMovies.count)")
                                        .font(.caption2)
                                        .foregroundColor(.white)
                                        .padding(4)
                                        .background(AppColors.primary)
                                        .clipShape(Circle())
                                        .offset(x: 8, y: -8)
                                }
                            }
                        }
                        
                        // Sepet Butonu
                        NavigationLink(destination: CartScreen(cartViewModel: cartViewModel)) {
                            ZStack {
                                Image(systemName: "cart")
                                    .foregroundColor(AppColors.white)
                                
                                if cartViewModel.getCartItemCount() > 0 {
                                    Text("\(cartViewModel.getCartItemCount())")
                                        .font(.caption2)
                                        .foregroundColor(.white)
                                        .padding(4)
                                        .background(AppColors.primary)
                                        .clipShape(Circle())
                                        .offset(x: 8, y: -8)
                                }
                            }
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showingFilters.toggle()
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(AppColors.white)
                    }
                }
            }
            .searchable(text: $movieViewModel.searchText, prompt: "Film ara...")
            .onChange(of: movieViewModel.searchText) { _, _ in
                movieViewModel.searchMovies()
            }
            .sheet(isPresented: $showingFilters) {
                FilterView(movieViewModel: movieViewModel)
            }
            .onAppear {
                Task {
                    await movieViewModel.loadMovies()
                    await cartViewModel.loadCartMovies()
                }
            }
        }
        .tint(AppColors.white)
    }
    
    private var filterBar: some View {
        HStack {
            // Kategori Seçici
            Picker("Kategori", selection: $movieViewModel.selectedCategory) {
                ForEach(movieViewModel.getUniqueCategories(), id: \.self) { category in
                    Text(category).tag(category)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .foregroundColor(AppColors.accent)
            .accentColor(AppColors.accent)
            .onChange(of: movieViewModel.selectedCategory) { _, _ in
                movieViewModel.filterByCategory()
            }
            
            Spacer()
            
            // Sıralama Seçici
            Picker("Sırala", selection: $movieViewModel.selectedSortOption) {
                ForEach(MovieRepository.SortOption.allCases, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .foregroundColor(AppColors.accent)
            .accentColor(AppColors.accent)
            .onChange(of: movieViewModel.selectedSortOption) { _, _ in
                movieViewModel.sortMovies()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(
            LinearGradient(
                colors: [AppColors.secondary.opacity(0.3), AppColors.blue.opacity(0.3)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

#Preview {
    MainScreen()
}


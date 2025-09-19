//
//  FilterView.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

struct FilterView: View {
    @ObservedObject var movieViewModel: MovieViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Kategori Seçimi
                VStack(alignment: .leading, spacing: 10) {
                    Text("Kategori")
                        .font(.headline)
                        .foregroundColor(AppColors.textColor)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                        ForEach(movieViewModel.getUniqueCategories(), id: \.self) { category in
                            Button(action: {
                                movieViewModel.selectedCategory = category
                                movieViewModel.filterByCategory()
                            }) {
                                Text(category)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        movieViewModel.selectedCategory == category ?
                                        AppColors.blue : Color.gray.opacity(0.2)
                                    )
                                    .foregroundColor(
                                        movieViewModel.selectedCategory == category ?
                                        AppColors.white : AppColors.textColor
                                    )
                                    .cornerRadius(20)
                            }
                        }
                    }
                }
                
                // Sıralama Seçimi
                VStack(alignment: .leading, spacing: 10) {
                    Text("Sıralama")
                        .font(.headline)
                        .foregroundColor(AppColors.textColor)
                    
                    ForEach(MovieRepository.SortOption.allCases, id: \.self) { option in
                        Button(action: {
                            movieViewModel.selectedSortOption = option
                            movieViewModel.sortMovies()
                        }) {
                            HStack {
                                Text(option.rawValue)
                                    .foregroundColor(AppColors.textColor)
                                Spacer()
                                if movieViewModel.selectedSortOption == option {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(AppColors.secondary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                movieViewModel.selectedSortOption == option ?
                                AppColors.accent.opacity(0.1) : Color.clear
                            )
                            .cornerRadius(8)
                        }
                    }
                }
                
                Spacer()
                
                // Sıfırla Butonu
                Button(action: {
                    movieViewModel.selectedCategory = "Tümü"
                    movieViewModel.selectedSortOption = .name
                    movieViewModel.searchText = ""
                    movieViewModel.applyFiltersAndSort()
                }) {
                    Text("Filtreleri Sıfırla")
                        .foregroundColor(AppColors.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [AppColors.orange, AppColors.primary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(10)
                }
                .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Filtreler")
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


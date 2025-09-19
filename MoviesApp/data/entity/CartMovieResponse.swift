//
//  CartMovieResponse.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation

class CartMovieResponse : Codable {
    var movie_cart: [CartMovie]?
    var success: Int?
}


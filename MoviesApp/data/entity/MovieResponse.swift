//
//  MovieResponse.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import Foundation

class MovieResponse : Codable {
    var movies: [Movie]?
    var success: Int?
}


//
//  MoviesAppApp.swift
//  MoviesApp
//
//  Created by Furkan Özkan on 19.09.2025.
//

import SwiftUI

@main
struct MoviesApp: App {
    var body: some Scene {
        WindowGroup {
            MainScreen().environment(\.font, .custom("oswald", size: 18))
        }
    }
}

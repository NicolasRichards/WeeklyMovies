//
//  WeeklyMoviesApp.swift
//  WeeklyMovies
//
//  Created by Nicolas Richards on 2/27/26.
//

import SwiftUI

@main
struct WeeklyMoviesApp: App {
    init() {
        _ = WatchlistStore.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

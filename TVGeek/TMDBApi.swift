//
//  TMDBApi.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//


import Foundation

class TMDBApi {
    static let apiKey = "69020a4a92f0878f64c52e3adf0ec7a4"

    static func fetchPosterPath(for tmdbId: String) async -> String? {
        let urlString = "https://api.themoviedb.org/3/movie/\(tmdbId)?api_key=\(apiKey)&language=it-IT"
        guard let url = URL(string: urlString) else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            print("URL:", url)
            print("DATA:", String(data: data, encoding: .utf8) ?? "no data")
            return json?["poster_path"] as? String
        } catch {
            print("Errore TMDB:", error)
            return nil
        }
    }
}

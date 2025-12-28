//
//  Movie.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//
import Foundation

struct Movie: Identifiable, Codable {
    let id: Int64                    // ✅ PRIMARY KEY AUTOINCREMENT
    let tmdbId: String?              // ✅ TMDB original ID
    let title: String
    let overview: String?
    let releaseDate: String?
    let voteAverage: Double
    let genres: String?
    let cast: String?
    let directors: String?
    let keywords: String?

    var textProfile: String {
        [
            overview ?? "",
            genres ?? "",
            keywords ?? "",
            cast ?? "",
            directors ?? ""
        ]
        .joined(separator: " ")
        .lowercased()
    }
}

extension Movie {
    func posterURL(cachedPath: String?) -> URL? {
        if let cachedPath = cachedPath {
            return URL(string: "https://image.tmdb.org/t/p/w500\(cachedPath)")
        }

        if let tmdbId = tmdbId,
           let path = PosterCache.shared.get(tmdbId) {
            return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
        }

        return nil
    }
}

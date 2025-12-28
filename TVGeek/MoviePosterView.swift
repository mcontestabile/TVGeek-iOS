//
//  MoviePosterView.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//

import SwiftUI

struct MoviePosterView: View {
    let movie: Movie
    @State private var posterPath: String?

    private var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            ZStack {
                // Sfondo placeholder uniforme
                Color.gray.opacity(0.25)

                if let url = posterURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()

                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()

                        case .failure:
                            Image(systemName: "film")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.gray)

                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    Image(systemName: "film")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.gray)
                }
            }
            .frame(width: 120, height: 180)
            .clipped()
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)

            // Titolo sotto il poster
            Text(movie.title)
                .font(.caption)
                .lineLimit(2)
        }
        .frame(width: 120)
        .task {
            await loadPoster()
        }
    }

    private func loadPoster() async {
        guard let tmdbId = movie.tmdbId else { return }

        // 1. Cache
        if let cached = PosterCache.shared.get(tmdbId) {
            self.posterPath = cached
            return
        }

        // 2. Fetch da TMDB
        if let path = await TMDBApi.fetchPosterPath(for: tmdbId) {
            PosterCache.shared.set(tmdbId, path: path)
            self.posterPath = path
        }
    }
}

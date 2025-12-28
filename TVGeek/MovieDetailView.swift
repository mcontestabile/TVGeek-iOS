//
//  MovieDetailView.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//

import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @State private var posterPath: String?
    @State private var similar: [Movie] = []

    private var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // POSTER
                if let url = posterURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ZStack {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .aspectRatio(2/3, contentMode: .fit)
                                    .cornerRadius(12)
                                ProgressView()
                            }
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                        case .failure:
                            Image(systemName: "film")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 200)
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                }

                // INFO FILM
                Text(movie.title)
                    .font(.largeTitle)
                    .bold()

                if let releaseDate = movie.releaseDate, !releaseDate.isEmpty {
                    Text("Uscita: \(releaseDate)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                if movie.voteAverage > 0 {
                    Text(String(format: "Voto medio: %.1f", movie.voteAverage))
                        .font(.headline)
                }

                if let genres = movie.genres, !genres.isEmpty {
                    Text("Generi: \(genres)")
                        .font(.subheadline)
                }

                if let overview = movie.overview, !overview.isEmpty {
                    Text(overview)
                        .font(.body)
                        .padding(.top, 8)
                }

                if let cast = movie.cast, !cast.isEmpty {
                    Text("Cast: \(cast)")
                        .font(.subheadline)
                        .padding(.top, 8)
                }

                if let directors = movie.directors, !directors.isEmpty {
                    Text("Regia: \(directors)")
                        .font(.subheadline)
                }

                if let keywords = movie.keywords, !keywords.isEmpty {
                    Text("Parole chiave: \(keywords)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                }

                // SEZIONE SIMILI
                if !similar.isEmpty {
                    MovieSuggestionViewCompact(title: "Simili a questo", movies: similar)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadPoster()
            similar = MovieRepository.similarMoviesAdvanced(to: movie)
        }
    }

    private func loadPoster() async {
        guard let tmdbId = movie.tmdbId else { return }

        if let cached = PosterCache.shared.get(tmdbId) {
            self.posterPath = cached
            return
        }

        if let path = await TMDBApi.fetchPosterPath(for: tmdbId) {
            PosterCache.shared.set(tmdbId, path: path)
            self.posterPath = path
        }
    }
}

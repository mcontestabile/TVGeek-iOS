//
//  MovieSuggestionViewVertical.swift
//  TVGeek
//
//  Created by Martina Contestabile on 28/12/25.
//


import SwiftUI

struct MovieSuggestionViewVertical: View {
    let title: String
    let movies: [Movie]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2)
                .bold()
                .padding(.leading, 4)

            LazyVStack(spacing: 16) {
                ForEach(movies, id: \.id) { movie in
                    NavigationLink(destination: MovieDetailView(movie: movie)) {
                        HStack(spacing: 12) {
                            MoviePosterView(movie: movie)
                                .frame(width: 80, height: 120)
                                .cornerRadius(8)

                            VStack(alignment: .leading, spacing: 6) {
                                Text(movie.title)
                                    .font(.headline)
                                    .lineLimit(2)

                                if let overview = movie.overview {
                                    Text(overview)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(3)
                                }
                            }

                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

//
//  MovieSuggestionViewCompact.swift
//  TVGeek
//
//  Created by Martina Contestabile on 28/12/25.
//


import SwiftUI

struct MovieSuggestionViewCompact: View {
    let title: String
    let movies: [Movie]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !movies.isEmpty {
                Text(title)
                    .font(.title2)
                    .bold()
                    .padding(.leading, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(movies, id: \.id) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                VStack(spacing: 6) {
                                    MoviePosterView(movie: movie)
                                        .frame(width: 120, height: 180)
                                        .cornerRadius(10)

                                    Text(movie.title)
                                        .font(.caption)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                        .frame(width: 120, height: 32, alignment: .top)
                                }
                                .frame(width: 120) // card con dimensione coerente
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

//
//  MovieRecommender.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//
import Foundation

final class MovieRecommender: ObservableObject {
    @Published var recommendations: [Movie] = []
    private let movies: [Movie]
    private var tokensCache: [Int64: Set<String>] = [:]  // ✅ AGGIUNGI PROPERTY MANCANTE
    
    init(movies: [Movie]) {
        self.movies = movies
        precacheTokens()
    }
    
    private func precacheTokens() {
        for movie in movies {
            tokensCache[movie.id] = tokenize(text: movie.textProfile)
        }
    }
    
    func recommendSimilar(to movie: Movie, topN: Int = 10) -> [Movie] {
        guard let baseTokens = tokensCache[movie.id] else { return [] }
        
        var scored: [(Movie, Double)] = []
        
        for other in movies {
            guard other.id != movie.id,
                  let otherTokens = tokensCache[other.id] else { continue }
            
            let score = jaccard(a: baseTokens, b: otherTokens)
            if score > 0 {
                scored.append((other, score))
            }
        }
        
        let sorted = scored.sorted { $0.1 > $1.1 }
        return sorted.prefix(topN).map { $0.0 }
    }
    
    // MARK: - Helpers
    private func tokenize(text: String) -> Set<String> {
        let separators = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
        let rawTokens = text
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        let stopwords: Set<String> = [
            "the","a","an","and","or","of","in","on","for","to",
            "la","il","lo","i","gli","le","un","una","uno","di","da","del","della","dell"
        ]
        
        let tokens = rawTokens.filter { !stopwords.contains($0.lowercased()) }
        return Set(tokens.map { $0.lowercased() })
    }
    
    private func jaccard(a: Set<String>, b: Set<String>) -> Double {
        let intersection = a.intersection(b).count
        let union = a.union(b).count
        guard union > 0 else { return 0 }
        return Double(intersection) / Double(union)
    }
}

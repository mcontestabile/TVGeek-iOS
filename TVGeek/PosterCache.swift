//
//  PosterCache.swift
//  TVGeek
//
//  Created by Martina Contestabile on 27/12/25.
//
import Foundation

class PosterCache {
    static let shared = PosterCache()
    private init() {}

    private var cache: [String: String] = [:]

    func get(_ id: String) -> String? {
        cache[id]
    }

    func set(_ id: String, path: String) {
        cache[id] = path
    }
}

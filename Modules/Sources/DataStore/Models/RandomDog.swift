//
//  Randomdog.swift
//  Modules
//
//  Created by Martin Kock on 26/03/2026.
//
import Foundation
import SQLiteData

@Table
public struct RandomDog: Identifiable, Sendable, Hashable {
    public var isFavorite: Bool
    public var imageURLString: String
    public var hasBeenShown: Bool

    public var id: String { imageURLString }

    public var breed: String? { imageURLString.breedName }

    public var imageUrl: URL? { URL(string: imageURLString) }

    public init(isFavorite: Bool = false, imageURLString: String, hasBeenShown: Bool = false) {
        self.isFavorite = isFavorite
        self.imageURLString = imageURLString
        self.hasBeenShown = hasBeenShown
    }
}

extension String {
    var breedName: String? {
        guard let range = range(of: "/breeds/") else { return nil }

        let path = self[range.upperBound...]
        guard let breedPart = path.split(separator: "/").first else { return nil }

        let components = breedPart.split(separator: "-")

        if components.count == 2 {
            return "\(components[1].capitalized) \(components[0].capitalized)"
        }

        return components.first.map { $0.capitalized }
    }
}

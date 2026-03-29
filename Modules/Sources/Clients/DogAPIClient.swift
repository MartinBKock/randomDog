//
//  DogAPIClient.swift
//  Modules
//
//  Created by Martin Kock on 26/03/2026.
//

import DataStore
import Dependencies
import Foundation

enum DogAPIEndpoint {
    case randomImage
    case randomImages(count: Int)
    case imagesByBreed(breed: String)

    private static let base = URL(string: "https://dog.ceo/api")!

    var url: URL {
        switch self {
        case .randomImage:
            Self.base.appendingPathComponent("breeds/image/random")
        case .randomImages(let count):
            Self.base.appendingPathComponent("breeds/image/random/\(count)")
        case .imagesByBreed(let breed):
            Self.base.appendingPathComponent("breed/\(breed)/images")
        }
    }
}

// MARK: - Client

struct DogAPIClient: Sendable {
    var randomImage: @Sendable () async throws -> DogAPIResponse
    var randomImages: @Sendable (_ count: Int) async throws -> DogAPIResponse
    var imagesByBreed: @Sendable (_ breed: String) async throws -> DogAPIResponse
}

// MARK: - DependencyKey

extension DogAPIClient: DependencyKey {
    static var liveValue: DogAPIClient {
//        .previewValue
        @Dependency(\.apiClient) var api
        let decoder = JSONDecoder()

        @Sendable func get(_ url: URL) async throws -> DogAPIResponse {
            let data = try await api._get(url)
            let response: DogAPIResponse
            do {
                response = try decoder.decode(DogAPIResponse.self, from: data)
            } catch {
                throw APIClientError.decodingFailed(underlying: error)
            }
            guard response.status == "success" else {
                throw DogAPIError.invalidStatus(response.status)
            }
            return response
        }

        return .init(
            randomImage: {
                try await get(DogAPIEndpoint.randomImage.url)
            },
            randomImages: { count in
                try await get(DogAPIEndpoint.randomImages(count: count).url)
            },
            imagesByBreed: { breed in
                try await get(DogAPIEndpoint.imagesByBreed(breed: breed).url)
            }
        )
    }

    static var previewValue: DogAPIClient {
        return .init(
            randomImage: {
                DogAPIResponse(images: ["https://images.dog.ceo/breeds/entlebucher/n02108000_777.jpg"], status: "succeded")
            },
            randomImages: { _ in
                DogAPIResponse(images: ["https://images.dog.ceo/breeds/entlebucher/n02108000_777.jpg", "https://images.dog.ceo/breeds/clumber/n02101556_3690.jpg", "https://images.dog.ceo/breeds/spaniel-brittany/n02101388_6143.jpg"], status: "succeded")
            },
            imagesByBreed: { _ in
                DogAPIResponse(images: ["https://images.dog.ceo/breeds/entlebucher/n02108000_777.jpg", "https://images.dog.ceo/breeds/clumber/n02101556_3690.jpg", "https://images.dog.ceo/breeds/spaniel-brittany/n02101388_6143.jpg"], status: "succeded")
            }
        )
    }

    static var testValue: DogAPIClient {
        .previewValue
    }
}

// MARK: - DependencyValues

extension DependencyValues {
    var dogAPIClient: DogAPIClient {
        get { self[DogAPIClient.self] }
        set { self[DogAPIClient.self] = newValue }
    }
}

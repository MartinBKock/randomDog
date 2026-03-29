//
//  APIClientError.swift
//  Modules
//
//  Created by Martin Kock on 26/03/2026.
//

//
//  APIClient.swift
//  Clients
//
//  Created by Martin Kock on 26/03/2026.
//

import Dependencies
import Foundation

// MARK: - Errors

enum APIClientError: Error {
    case requestFailed(underlying: Error)
    case invalidResponse
    case decodingFailed(underlying: Error)
}

extension APIClientError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .requestFailed(let error):
            return "Request failed: \(error.localizedDescription)"
        case .invalidResponse:
            return "Server returned an invalid response."
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

// MARK: - Client

struct APIClient: Sendable {
    var _get: @Sendable (URL) async throws -> Data

    func get<T: Decodable>(
        _ type: T.Type = T.self,
        from url: URL,
        using decoder: JSONDecoder = .init()
    ) async throws -> [T] {
        let data = try await _get(url)
        do {
            return try decoder.decode([T].self, from: data)
        } catch {
            throw APIClientError.decodingFailed(underlying: error)
        }
    }
}

// MARK: - DependencyKey

extension APIClient: DependencyKey {
    static var liveValue: APIClient {
        .init { url in
            let data: Data
            let response: URLResponse
            do {
                (data, response) = try await URLSession.shared.data(from: url)
            } catch {
                throw APIClientError.requestFailed(underlying: error)
            }

            guard let http = response as? HTTPURLResponse,
                  (200 ... 299).contains(http.statusCode)
            else {
                throw APIClientError.invalidResponse
            }

            return data
        }
    }

    static var testValue: APIClient {
        .init { _ in Data() }
    }
}

// MARK: - DependencyValues

extension DependencyValues {
    var apiClient: APIClient {
        get { self[APIClient.self] }
        set { self[APIClient.self] = newValue }
    }
}

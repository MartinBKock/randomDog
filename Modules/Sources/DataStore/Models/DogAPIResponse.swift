//
//  DogAPIResponse.swift
//  Modules
//
//  Created by Martin Kock on 26/03/2026.
//

import Foundation

public struct DogAPIResponse: Decodable {
    public let images: [String]
    public let status: String

    private enum CodingKeys: String, CodingKey {
        case message, status
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        status = try container.decode(String.self, forKey: .status)

        if let array = try? container.decode([String].self, forKey: .message) {
            images = array
        } else if let string = try? container.decode(
            String.self, forKey: .message
        ) {
            images = [string]
        } else {
            throw DogAPIError.invalidMessageFormat
        }
    }

    public init(images: [String], status: String) {
        self.images = images
        self.status = status
    }
}

public enum DogAPIError: Error {
    case invalidMessageFormat
    case requestFailed
    case invalidStatus(String)
}

extension DogAPIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidMessageFormat:
            return "Unexpected data format from server."
        case .requestFailed:
            return "Network request failed."
        case .invalidStatus(let status):
            return "Server returned status: \(status)"
        }
    }
}

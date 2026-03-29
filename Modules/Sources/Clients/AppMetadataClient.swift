//
//  AppMetadataClient.swift
//  Clients
//
//  Created by Martin Kock Bergmann on 26/03/26.
//

import Dependencies
import Foundation

public struct AppMetadataClient: Sendable {
    public var build: @Sendable () -> String
    public var name: @Sendable () -> String
    public var version: @Sendable () -> String
}

extension AppMetadataClient: DependencyKey {
    public static var liveValue: AppMetadataClient {
        .init(
            build: {
                Bundle.main
                    .infoDictionary?["CFBundleVersion"] as? String
                    ?? "Unknown"
            },
            name: {
                Bundle.main
                    .infoDictionary?["CFBundleDisplayName"] as? String
                    ?? Bundle.main
                    .infoDictionary?["CFBundleName"] as? String
                    ?? "Unknown"
            },
            version: {
                Bundle.main
                    .infoDictionary?["CFBundleShortVersionString"] as? String
                    ?? "Unknown"
            }
        )
    }

    public static var testValue: AppMetadataClient {
        .liveValue
    }
}

extension DependencyValues {
    public var appMetadataClient: AppMetadataClient {
        get { self[AppMetadataClient.self] }
        set { self[AppMetadataClient.self] = newValue }
    }
}

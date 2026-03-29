//
//  ImageCacheService.swift
//  Clients
//
//  Created by Martin Kock on 26/03/2026.
//

import CryptoKit
import Dependencies
import OSLog
import SwiftUI

private let logger = Logger(
    subsystem: "randomdogs.imagecache",
    category: "ImageCache"
)

struct ImageCacheService: Sendable {
    var loadImage: @Sendable (URL) async -> UIImage?
}

// MARK: - Private helpers

private func makeCacheDirectory() -> URL {
    let base = FileManager.default.urls(
        for: .cachesDirectory,
        in: .userDomainMask
    )[0]
    let folder = base.appendingPathComponent("ImageCache", isDirectory: true)
    if !FileManager.default.fileExists(atPath: folder.path) {
        try? FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )
    }
    return folder
}

private func diskURL(for url: URL, in directory: URL) -> URL {
    let hash = SHA256.hash(data: Data(url.absoluteString.utf8))
    let name = hash.map { String(format: "%02x", $0) }.joined()
    return directory.appendingPathComponent(name)
}

// MARK: - DependencyKey

extension ImageCacheService: DependencyKey {
    static var liveValue: ImageCacheService {
        let memoryCache = OSAllocatedUnfairLock<[URL: UIImage]>(initialState: [:])
        let inFlight = OSAllocatedUnfairLock<[URL: Task<UIImage?, Never>]>(
            initialState: [:]
        )
        let directory = makeCacheDirectory()

        return .init { url in
            let diskURL = diskURL(for: url, in: directory)

            if let image = memoryCache.withLock({ $0[url] }) {
                logger.debug(
                    "Memory cache hit for \(url.absoluteString, privacy: .public)"
                )
                return image
            }

            if let data = try? Data(contentsOf: diskURL),
               let image = UIImage(data: data)
            {
                logger.debug(
                    "Disk cache hit for \(url.absoluteString, privacy: .public)"
                )
                memoryCache.withLock { $0[url] = image }
                return image
            }

            if let existing = inFlight.withLock({ $0[url] }) {
                logger.debug(
                    "Joining in-flight request for \(url.absoluteString, privacy: .public)"
                )
                return await existing.value
            }

            let task = Task<UIImage?, Never> {
                defer {
                    inFlight.withLock { $0[url] = nil }
                }
                do {
                    logger.debug(
                        "Downloading \(url.absoluteString, privacy: .public)"
                    )
                    let (data, _) = try await URLSession.shared.data(from: url)

                    guard let image = UIImage(data: data) else {
                        logger.error(
                            "Failed to decode \(url.absoluteString, privacy: .public)"
                        )
                        return nil
                    }

                    memoryCache.withLock { $0[url] = image }

                    do {
                        try data.write(to: diskURL, options: .atomic)
                        logger.debug(
                            "Cached to disk for \(url.absoluteString, privacy: .public)"
                        )
                    } catch {
                        logger.error(
                            "Disk write failed for \(url.absoluteString, privacy: .public): \(error, privacy: .public)"
                        )
                    }

                    return image
                } catch {
                    logger.error(
                        "Download failed for \(url.absoluteString, privacy: .public): \(error, privacy: .public)"
                    )
                    return nil
                }
            }

            inFlight.withLock { $0[url] = task }
            return await task.value
        }
    }

    static var testValue: ImageCacheService {
        .init { _ in nil }
    }
}

// MARK: - DependencyValues

extension DependencyValues {
    var imageCacheService: ImageCacheService {
        get { self[ImageCacheService.self] }
        set { self[ImageCacheService.self] = newValue }
    }
}

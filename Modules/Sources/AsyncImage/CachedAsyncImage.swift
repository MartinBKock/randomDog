//
//  CachedAsyncImage.swift
//  Modules
//
//  Created by Martin Kock on 26/03/2026.
//

import Dependencies
import SwiftUI

public struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL
    let content: (Image) -> Content
    let placeholder: () -> Placeholder

    @State
    private var uiImage: UIImage?

    @Dependency(\.imageCacheService)
    private var cache

    public init(
        url: URL,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder = { ProgressView() }
    ) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }

    public var body: some View {
        Group {
            if let uiImage {
                content(Image(uiImage: uiImage))
            } else {
                placeholder()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task(id: url) {
            uiImage = await cache.loadImage(url)
        }
    }
}

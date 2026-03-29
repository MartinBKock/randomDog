// swift-tools-version:6.2

// swiftlint:disable explicit_acl explicit_top_level_acl

import PackageDescription

// MARK: - Package

let package: Package = .init(
    name: "Modules",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v26),
    ]
)

// MARK: - Dependencies

package.dependencies
    .append(
        contentsOf: [
            .package(
                url: "git@github.com:pointfreeco/sqlite-data.git",
                from: "1.6.1"
            ),
            .package(
                url: "git@github.com:pointfreeco/swift-clocks",
                from: "1.0.6"
            ),
            .package(
                url: "git@github.com:pointfreeco/swift-dependencies",
                from: "1.11.0"
            ),
        ]
    )

// MARK: - Targets

package.targets
    .append(
        contentsOf: [
            .target(
                name: "AppFeature",
                dependencies: [
                    "DogsFeature",
                    "AsyncImage",
                    "Clients",
                    "DataStore",
                    .product(
                        name: "Dependencies",
                        package: "swift-dependencies"
                    ),
                ],
                resources: [
                    .process("Resources"),
                ]
            ),
            .target(
                name: "Clients",
                dependencies: [
                    .product(
                        name: "Clocks",
                        package: "swift-clocks"
                    ),
                    "DataStore",
                    .product(
                        name: "Dependencies",
                        package: "swift-dependencies"
                    ),
                    .product(
                        name: "SQLiteData",
                        package: "sqlite-data"
                    ),
                ]
            ),
            .target(
                name: "DataStore",
                dependencies: [
                    .product(
                        name: "Dependencies",
                        package: "swift-dependencies"
                    ),
                    .product(
                        name: "SQLiteData",
                        package: "sqlite-data"
                    ),
                ]
            ),
            .target(
                name: "AsyncImage",
                dependencies: [
                    .product(
                        name: "Dependencies",
                        package: "swift-dependencies"
                    ),
                ]
            ),
            .target(
                name: "DogsFeature",
                dependencies: [
                    "AsyncImage",
                    "Clients",
                ],
                resources: [
                    .process("Resources"),
                ]
            ),
        ]
    )

// MARK: - Test targets

package.targets
    .append(
        contentsOf: [
        ]
    )

// MARK: - Products

package.products
    .append(
        contentsOf: [
            .library(
                name: "AppFeature",
                targets: [
                    "AppFeature",
                ]
            ),
            .library(
                name: "Clients",
                targets: [
                    "Clients",
                ]
            ),
            .library(
                name: "DataStore",
                targets: [
                    "DataStore",
                ]
            ),
            .library(
                name: "DogsFeature",
                targets: [
                    "DogsFeature",
                ]
            ),
            .library(
                name: "AsyncImage",
                targets: [
                    "AsyncImage",
                ]
            ),
        ]
    )

// swiftlint:enable explicit_acl explicit_top_level_acl

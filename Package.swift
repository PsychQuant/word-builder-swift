// swift-tools-version: 5.9
import PackageDescription

// word-builder-swift v1.0.0 — lens-model migration.
// See CHANGELOG.md for the BREAKING-change summary and openspec
// archive entry once this Spectra change is archived.
let package = Package(
    name: "WordBuilderSwift",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "WordBuilderSwift", targets: ["WordBuilderSwift"])
    ],
    dependencies: [
        // Branch-track main so word-builder-swift always picks up the
        // latest Edit-algebra runtime + Phase 2c reducer work shipped to
        // ooxml-swift. Branch dependency preserves deploy-via-download
        // semantics (no local path) per the spectra-apply session 2026-06-01.
        .package(url: "https://github.com/PsychQuant/ooxml-swift.git", branch: "main"),
    ],
    targets: [
        .target(
            name: "WordBuilderSwift",
            dependencies: [
                .product(name: "OOXMLSwift", package: "ooxml-swift"),
            ]
        ),
        .testTarget(
            name: "WordBuilderSwiftTests",
            dependencies: ["WordBuilderSwift"]
        )
    ]
)

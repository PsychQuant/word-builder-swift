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
        // A released package must not branch-track. `branch:` records a
        // revision that `swift build` never advances, and being unversioned it
        // overrides every version range in the graph — so it freezes the
        // consumer instead of tracking anything. Measured (macdoc#184): this
        // one declaration resolved to TWO different stale revisions at once —
        // macdoc pinned 3307d431 (v3.2.0) while this package's own resolve sat
        // at 6d6a2384 (v3.0.0), both while claiming to track main. It was also
        // baked into the published v1.0.0 tag, making every external consumer's
        // build non-reproducible. A version range keeps the download semantics
        // and picks up 3.7.0 without another declaration change.
        .package(url: "https://github.com/PsychQuant/ooxml-swift.git", from: "3.7.0"),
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

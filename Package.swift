// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WordBuilderSwift",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "WordBuilderSwift", targets: ["WordBuilderSwift"])
    ],
    dependencies: [
        .package(url: "https://github.com/PsychQuant/ooxml-swift.git", from: "0.7.0"),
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

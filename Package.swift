// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BookCatalog",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "BookCatalogCore", targets: ["BookCatalogCore"]),
        .executable(name: "BookCatalogCLI", targets: ["BookCatalogCLI"])
    ],
    targets: [
        .target(name: "BookCatalogCore"),
        .executableTarget(
            name: "BookCatalogCLI",
            dependencies: ["BookCatalogCore"]
        )
    ]
)

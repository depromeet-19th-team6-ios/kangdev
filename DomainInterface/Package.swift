// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "DomainInterface",
    platforms: [.iOS("18.0"), .macOS(.v14)],
    products: [
        .library(name: "DomainInterface", targets: ["DomainInterface"]),
        .library(name: "DomainBudgetInterface", targets: ["DomainBudgetInterface"]),
        .library(name: "DomainExpenseInterface", targets: ["DomainExpenseInterface"])
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-dependencies", exact: "1.17.2")
    ],
    targets: [
        .target(
            name: "DomainInterface",
            dependencies: ["DomainBudgetInterface", "DomainExpenseInterface"]
        ),
        .target(
            name: "DomainBudgetInterface",
            dependencies: [
                "DomainExpenseInterface",
                .product(name: "Dependencies", package: "swift-dependencies")
            ]
        ),
        .target(
            name: "DomainExpenseInterface",
            dependencies: [.product(name: "Dependencies", package: "swift-dependencies")]
        )
    ]
)

// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Domain",
    platforms: [.iOS("18.0"), .macOS(.v14)],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "DomainBudget", targets: ["DomainBudget"]),
        .library(name: "DomainExpense", targets: ["DomainExpense"])
    ],
    dependencies: [.package(path: "../DomainInterface")],
    targets: [
        .target(
            name: "Domain",
            dependencies: ["DomainBudget", "DomainExpense"]
        ),
        .target(
            name: "DomainBudget",
            dependencies: [
                .product(name: "DomainBudgetInterface", package: "DomainInterface"),
                .product(name: "DomainExpenseInterface", package: "DomainInterface")
            ]
        ),
        .target(
            name: "DomainExpense",
            dependencies: [.product(name: "DomainExpenseInterface", package: "DomainInterface")]
        )
    ]
)

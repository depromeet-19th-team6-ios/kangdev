// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Features",
    platforms: [.iOS("18.0")],
    products: [
        .library(name: "Feature", targets: ["Feature"]),
        .library(name: "FeatureBudget", targets: ["FeatureBudget"]),
        .library(name: "FeatureExpense", targets: ["FeatureExpense"]),
        .library(name: "FeatureOnboarding", targets: ["FeatureOnboarding"])
    ],
    dependencies: [
        .package(path: "../DomainInterface"),
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", exact: "1.26.2")
    ],
    targets: [
        .target(
            name: "Feature",
            dependencies: [
                "FeatureBudget",
                "FeatureExpense",
                "FeatureOnboarding",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ]
        ),
        .target(
            name: "FeatureBudget",
            dependencies: [
                .product(name: "DomainBudgetInterface", package: "DomainInterface"),
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ]
        ),
        .target(
            name: "FeatureExpense",
            dependencies: [
                "FeatureBudget",
                .product(name: "DomainBudgetInterface", package: "DomainInterface"),
                .product(name: "DomainExpenseInterface", package: "DomainInterface"),
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ]
        ),
        .target(
            name: "FeatureOnboarding",
            dependencies: [
                .product(name: "DomainBudgetInterface", package: "DomainInterface"),
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ]
        )
    ]
)

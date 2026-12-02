// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Data",
    platforms: [.iOS("18.0"), .macOS(.v14)],
    products: [
        .library(name: "Data", targets: ["Data"]),
        .library(name: "DataBudget", targets: ["DataBudget"]),
        .library(name: "DataExpense", targets: ["DataExpense"])
    ],
    dependencies: [.package(path: "../DomainInterface")],
    targets: [
        .target(
            name: "Data",
            dependencies: ["DataBudget", "DataExpense"]
        ),
        .target(
            name: "DataBudget",
            dependencies: [.product(name: "DomainBudgetInterface", package: "DomainInterface")]
        ),
        .target(
            name: "DataExpense",
            dependencies: [.product(name: "DomainExpenseInterface", package: "DomainInterface")]
        )
    ]
)

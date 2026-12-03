import ProjectDescription

let project = Project(
    name: "DomainInterface",
    targets: [
        .target(
            name: "DomainInterface",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domaininterface",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DomainInterface/**"],
            dependencies: [
                .target(name: "DomainBudgetInterface"),
                .target(name: "DomainExpenseInterface")
            ]
        ),
        .target(
            name: "DomainBudgetInterface",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domaininterface.budget",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DomainBudgetInterface/**"],
            dependencies: [
                .target(name: "DomainExpenseInterface"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "DomainExpenseInterface",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domaininterface.expense",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DomainExpenseInterface/**"],
            dependencies: [
                .external(name: "ComposableArchitecture")
            ]
        )
    ]
)

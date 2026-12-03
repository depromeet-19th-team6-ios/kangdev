import ProjectDescription

let project = Project(
    name: "Domain",
    targets: [
        .target(
            name: "Domain",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domain",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/Domain/**"],
            dependencies: [
                .target(name: "DomainBudget"),
                .target(name: "DomainExpense")
            ]
        ),
        .target(
            name: "DomainBudget",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domain.budget",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DomainBudget/**"],
            dependencies: [
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .project(target: "DomainExpenseInterface", path: "../DomainInterface")
            ]
        ),
        .target(
            name: "DomainExpense",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.domain.expense",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DomainExpense/**"],
            dependencies: [
                .project(target: "DomainExpenseInterface", path: "../DomainInterface")
            ]
        )
    ]
)

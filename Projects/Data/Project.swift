import ProjectDescription

let project = Project(
    name: "Data",
    targets: [
        .target(
            name: "Data",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.data",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/Data/**"],
            dependencies: [
                .target(name: "DataBudget"),
                .target(name: "DataExpense")
            ]
        ),
        .target(
            name: "DataBudget",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.data.budget",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DataBudget/**"],
            dependencies: [
                .project(target: "DomainBudgetInterface", path: "../DomainInterface")
            ]
        ),
        .target(
            name: "DataExpense",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.data.expense",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/DataExpense/**"],
            dependencies: [
                .project(target: "DomainExpenseInterface", path: "../DomainInterface")
            ]
        )
    ]
)

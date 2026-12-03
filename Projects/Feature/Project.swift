import ProjectDescription

let project = Project(
    name: "Feature",
    targets: [
        .target(
            name: "Feature",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.feature",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/Feature/**"],
            dependencies: [
                .target(name: "FeatureBudget"),
                .target(name: "FeatureExpense"),
                .target(name: "FeatureOnboarding"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "FeatureBudget",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.budget",
            deploymentTargets: .iOS("18.0"),
            sources: ["Sources/FeatureBudget/**"],
            dependencies: [
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "FeatureExpense",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.expense",
            deploymentTargets: .iOS("18.0"),
            sources: [
                .glob("Sources/FeatureExpense/**", excluding: ["Sources/FeatureExpense/DemoApp/**"])
            ],
            dependencies: [
                .target(name: "FeatureBudget"),
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .project(target: "DomainExpenseInterface", path: "../DomainInterface"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "FeatureOnboarding",
            destinations: [.iPhone],
            product: .staticLibrary,
            bundleId: "com.example.expensetracker.onboarding",
            deploymentTargets: .iOS("18.0"),
            sources: [
                .glob("Sources/FeatureOnboarding/**", excluding: ["Sources/FeatureOnboarding/DemoApp/**"])
            ],
            dependencies: [
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "FeatureExpenseDemoApp",
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.example.expensetracker.expense.demo",
            deploymentTargets: .iOS("18.0"),
            infoPlist: .extendingDefault(with: [
                "CFBundleDisplayName": "지출 데모"
            ]),
            sources: ["Sources/FeatureExpense/DemoApp/**"],
            dependencies: [
                .target(name: "FeatureExpense"),
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .project(target: "DomainExpenseInterface", path: "../DomainInterface"),
                .external(name: "ComposableArchitecture")
            ]
        ),
        .target(
            name: "FeatureOnboardingDemoApp",
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.example.expensetracker.onboarding.demo",
            deploymentTargets: .iOS("18.0"),
            infoPlist: .extendingDefault(with: [
                "CFBundleDisplayName": "온보딩 데모"
            ]),
            sources: ["Sources/FeatureOnboarding/DemoApp/**"],
            dependencies: [
                .target(name: "FeatureOnboarding"),
                .project(target: "DomainBudgetInterface", path: "../DomainInterface"),
                .external(name: "ComposableArchitecture")
            ]
        )
    ]
)

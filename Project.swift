import ProjectDescription

let project = Project(
    name: "ExpenseTracker",
    packages: [
        .local(path: "Data"),
        .local(path: "Domain"),
        .local(path: "DomainInterface"),
        .local(path: "Features")
    ],
    targets: [
        .target(
            name: "ExpenseTracker",
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.example.expensetracker",
            deploymentTargets: .iOS("18.0"),
            infoPlist: .extendingDefault(with: [
                "CFBundleDisplayName": "지출 관리",
                "CFBundleShortVersionString": "1.0",
                "CFBundleVersion": "1",
                "UILaunchStoryboardName": "LaunchScreen"
            ]),
            sources: ["ExpenseTracker/**.swift"],
            resources: ["ExpenseTracker/**.storyboard"],
            dependencies: [
                .package(product: "Feature"),
                .package(product: "Domain"),
                .package(product: "DomainInterface"),
                .package(product: "Data")
            ]
        ),
        .target(
            name: "FeatureExpenseDemoApp",
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.example.expensetracker.expense.demo",
            deploymentTargets: .iOS("18.0"),
            infoPlist: .extendingDefault(with: ["CFBundleDisplayName": "지출 데모"]),
            sources: ["Demos/FeatureExpenseDemoApp/**"],
            dependencies: [
                .package(product: "ComposableArchitecture"),
                .package(product: "DomainBudgetInterface"),
                .package(product: "DomainExpenseInterface"),
                .package(product: "FeatureExpense")
            ]
        ),
        .target(
            name: "FeatureOnboardingDemoApp",
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.example.expensetracker.onboarding.demo",
            deploymentTargets: .iOS("18.0"),
            infoPlist: .extendingDefault(with: ["CFBundleDisplayName": "온보딩 데모"]),
            sources: ["Demos/FeatureOnboardingDemoApp/**"],
            dependencies: [
                .package(product: "ComposableArchitecture"),
                .package(product: "DomainBudgetInterface"),
                .package(product: "FeatureOnboarding")
            ]
        )
    ]
)

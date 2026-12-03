import DomainExpenseInterface

@MainActor
public struct SaveExpenseUseCaseImpl: SaveExpenseUseCase {
    private let repository: any ExpenseRepository

    public init(repository: any ExpenseRepository) {
        self.repository = repository
    }

    public func execute(_ expense: Expense) throws {
        try repository.save(expense)
    }
}

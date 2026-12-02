import DomainBudgetInterface
import DomainExpenseInterface

@MainActor
public struct ExceedsBudgetUseCaseImpl: ExceedsBudgetUseCase {
    private let loadBudgetUseCase: any LoadBudgetUseCase
    private let loadExpensesUseCase: any LoadExpensesUseCase

    public init(
        loadBudgetUseCase: any LoadBudgetUseCase,
        loadExpensesUseCase: any LoadExpensesUseCase
    ) {
        self.loadBudgetUseCase = loadBudgetUseCase
        self.loadExpensesUseCase = loadExpensesUseCase
    }

    // 이번 지출이 지정한 예산을 초과했는지에 대한 여부
    public func execute(_ expense: Expense) throws -> Bool {
        guard let budget = try loadBudgetUseCase.execute() else { return false }
        let spentAmount = try loadExpensesUseCase.execute().reduce(0) { $0 + $1.amount }
        return spentAmount <= budget.limitAmount && expense.amount > budget.limitAmount - spentAmount
    }
}

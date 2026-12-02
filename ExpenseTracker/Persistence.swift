import Data
import SwiftData

@MainActor
enum Persistence {
    private static let containerResult: Result<ModelContainer, Error> = Result {
        let schema = Schema(ExpenseDatabase.modelTypes + BudgetDatabase.modelTypes)
        return try ModelContainer(for: schema)
    }

    static func context() throws -> ModelContext {
        try containerResult.get().mainContext
    }
}

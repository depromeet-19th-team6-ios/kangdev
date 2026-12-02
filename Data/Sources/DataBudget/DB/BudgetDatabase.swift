import SwiftData

public enum BudgetDatabase {
    public static var modelTypes: [any PersistentModel.Type] {
        [BudgetEntity.self]
    }
}

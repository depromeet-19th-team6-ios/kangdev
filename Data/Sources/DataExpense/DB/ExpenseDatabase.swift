import SwiftData

public enum ExpenseDatabase {
    public static var modelTypes: [any PersistentModel.Type] {
        [ExpenseEntity.self]
    }
}

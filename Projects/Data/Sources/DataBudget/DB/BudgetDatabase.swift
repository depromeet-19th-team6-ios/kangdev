import SwiftData

// 앱에서 ModelContainer 스키마를 구성할 때 사용하는 모델 목록
public enum BudgetDatabase {
    public static var modelTypes: [any PersistentModel.Type] {
        [BudgetEntity.self]
    }
}

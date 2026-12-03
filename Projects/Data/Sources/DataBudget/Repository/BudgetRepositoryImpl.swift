import DomainBudgetInterface
import SwiftData

public enum BudgetRepositoryError: Error {
    case notFound
}

@MainActor
public struct BudgetRepositoryImpl: BudgetRepository {
    private let contextProvider: @MainActor () throws -> ModelContext

    public init(contextProvider: @escaping @MainActor () throws -> ModelContext) {
        self.contextProvider = contextProvider
    }

    public func load() throws -> Budget? {
        let context = try contextProvider()
        return try context.fetch(FetchDescriptor<BudgetEntity>()).first.map(BudgetMapper.toDomain)
    }

    public func save(_ budget: Budget) throws {
        let context = try contextProvider()
        context.insert(BudgetMapper.toEntity(budget))
        try context.save()
    }

    public func update(_ budget: Budget) throws {
        let context = try contextProvider()
        guard let entity = try context.fetch(FetchDescriptor<BudgetEntity>()).first else {
            throw BudgetRepositoryError.notFound
        }

        entity.limitAmount = budget.limitAmount
        try context.save()
    }
}

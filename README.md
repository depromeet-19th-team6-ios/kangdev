# ExpenseTracker

TCA 기반 예산·지출 관리 데모 앱입니다. 기능 코드는 로컬 Swift Package로 관리하고, 앱과 데모 앱 타깃 및 워크스페이스는 Tuist로 생성합니다.

## 폴더와 패키지

| 경로 | 역할 | 타깃 / 제품 |
| --- | --- | --- |
| `ExpenseTracker` | 앱 진입, 화면 조합, 실제 의존성 주입, 공용 SwiftData 컨테이너 | `ExpenseTracker` |
| `ExpenseTracker/LaunchScreen.storyboard` | 앱 리소스 | — |
| `Data/Sources/Data` | Data 하위 모듈 집계 및 재공개 | `Data` |
| `Data/Sources/DataBudget/{DB,Repository}` | 예산 저장 모델·매퍼·저장소 구현 | `DataBudget` |
| `Data/Sources/DataExpense/{DB,Repository}` | 지출 저장 모델·매퍼·저장소 구현 | `DataExpense` |
| `Domain/Sources/Domain` | Domain 하위 모듈 집계 및 재공개 | `Domain` |
| `Domain/Sources/DomainBudget/UseCase` | 예산 유스케이스 구현 | `DomainBudget` |
| `Domain/Sources/DomainExpense/UseCase` | 지출 유스케이스 구현 | `DomainExpense` |
| `DomainInterface/Sources/DomainInterface` | 인터페이스 하위 모듈 집계 및 재공개 | `DomainInterface` |
| `DomainInterface/Sources/DomainBudgetInterface/{Model,Repository,UseCase}` | 예산 모델, 저장소·유스케이스 프로토콜, DI 키 | `DomainBudgetInterface` |
| `DomainInterface/Sources/DomainExpenseInterface/{Model,Repository,UseCase}` | 지출 모델, 저장소·유스케이스 프로토콜, DI 키 | `DomainExpenseInterface` |
| `Features/Sources/Feature` | Feature 하위 모듈과 TCA 집계 및 재공개 | `Feature` |
| `Features/Sources/FeatureBudget` | 예산 편집 화면과 Reducer | `FeatureBudget` |
| `Features/Sources/FeatureExpense` | 지출 목록·추가·상세·수정 및 통계 | `FeatureExpense` |
| `Features/Sources/FeatureOnboarding` | 초기 예산 설정 | `FeatureOnboarding` |
| `Demos/FeatureExpenseDemoApp` | 가짜 유스케이스를 주입하는 지출 데모 | `FeatureExpenseDemoApp` |
| `Demos/FeatureOnboardingDemoApp` | 가짜 유스케이스를 주입하는 온보딩 데모 | `FeatureOnboardingDemoApp` |

`Data`, `Domain`, `DomainInterface`, `Features`는 각각 독립된 `Package.swift`를 가진 패키지입니다. [felix](https://github.com/depromeet-19th-team6-ios/felix)의 디렉터리 규칙에 맞춰 패키지 소스를 `Sources/<타깃명>/`에 배치합니다. 별도의 `path` 지정 없이 SwiftPM의 기본 소스 경로를 사용합니다. 앱 소스와 리소스는 앱 이름 폴더 `ExpenseTracker/`에, 데모 앱은 `Demos/<데모 타깃명>/`에 둡니다. 기존 패키지·제품·타깃 이름과 의존성은 유지합니다.

네 로컬 패키지는 `Project.swift`의 `.local(path:)`로 실제 Swift Package 참조를 등록합니다. 패키지의 `Package.swift`와 소스는 저장소 안에서 직접 편집합니다. `.package(product:)`는 패키지가 제공하는 제품을 앱·데모 앱에 연결합니다. 패키지끼리는 `.package(path: "../DomainInterface")`처럼 상대 경로로 참조합니다.

도메인에서 공유하는 모델과 프로토콜은 `DomainInterface`에, 실제 유스케이스 구현은 `Domain`에 둡니다. 따라서 `Domain` 패키지에 모델·프로토콜을 중복 선언하지 않습니다.

## 앱의 import

최종 앱은 각 패키지의 집계 라이브러리 제품 4개에만 의존합니다. `Features` 패키지의 집계 타깃·제품 이름은 `Feature`입니다.

```swift
import Feature
import Domain
import DomainInterface
import Data
```

각 집계 타깃의 `Exports.swift`에서 `@_exported import`로 하위 모듈의 public API를 재공개합니다. `Feature`는 앱의 `Store`, `@Reducer`, `@Dependency` 사용을 위해 `ComposableArchitecture`도 재공개합니다. `SwiftUI`, `SwiftData` 같은 Apple 프레임워크는 사용하는 파일에서 별도로 import합니다. `@_exported`는 Swift의 underscored 속성이므로 툴체인 변경 시 재공개 동작을 빌드로 확인합니다.

기존 개별 타깃과 라이브러리 제품은 유지합니다. 패키지 내부와 데모 앱은 필요한 개별 제품에 계속 의존하며, 집계 타깃에 의존하도록 넓히지 않습니다. 새 하위 타깃을 추가할 때는 해당 집계 타깃의 `dependencies`와 `Exports.swift`에도 명시합니다.

## 의존성

- `Features` → `DomainInterface`, TCA
- `Domain` → `DomainInterface`
- `Data` → `DomainInterface`, SwiftData
- `App` → `Feature`, `Domain`, `DomainInterface`, `Data` 집계 제품을 연결하고 구현체 주입
- 데모 앱 → 해당 Feature와 인터페이스만 사용하며 실제 DB 구현에는 의존하지 않음

예산 초과 판단은 지출 모델·조회 계약도 사용하므로 `DomainBudgetInterface`와 `DomainBudget`은 `DomainExpenseInterface`에도 의존합니다. 기존 예산 편집 화면 이동을 유지하기 위해 `FeatureExpense`는 `FeatureBudget`을 사용합니다. `DataBudget`과 `DataExpense` 사이에는 의존성이 없습니다.

예산·지출 DB 스키마는 각 Data 타깃이 제공하고, `ExpenseTracker/Persistence.swift`가 두 스키마를 합쳐 **하나의 ModelContainer**를 생성합니다. 같은 컨텍스트 공급자를 두 저장소에 주입하여 기존 저장소 구성을 유지합니다. 저장 엔티티의 이름·속성과 앱 번들 ID는 유지합니다.

## 실행

Xcode 26.3 / Swift 6.2, Tuist 4.202.2에서 작업합니다. iOS 최소 버전은 기존과 같은 18.0이며, 패키지의 Swift 언어 모드는 기존 동작을 유지하도록 Swift 5입니다.

```bash
tuist generate
```

열린 워크스페이스에서 다음 스킴 중 하나를 선택합니다.

- `ExpenseTracker`
- `FeatureExpenseDemoApp`
- `FeatureOnboardingDemoApp`

기능 모듈·의존성은 각 패키지의 `Package.swift`에서 수정합니다. 앱·데모 앱 타깃은 루트 `Project.swift`에서 수정합니다.

```bash
tuist edit
```

Swift Package는 Xcode 네이티브 통합으로 연결합니다. 기존 `Tuist/Package.swift`와 `tuist install` 기반의 외부 의존성 통합은 사용하지 않습니다. TCA는 1.26.2, Dependencies는 1.17.2를 유지하며, 앱의 전이 의존성 버전은 `ExpenseTracker.xcworkspace/xcshareddata/swiftpm/Package.resolved`로 관리합니다.

Tuist는 프로젝트 생성만 담당하고, 패키지 해석·버전 잠금은 Xcode가 담당하도록 `Tuist.swift`에서 `disablePackageVersionLocking`을 설정합니다. 각 패키지의 `.swiftpm/`은 Xcode·SwiftPM이 자동 생성하는 IDE 작업 정보이며 소스가 아닙니다. `.build/`와 함께 Git에서 제외합니다.

## 그래프

![모듈 의존 관계](module-dependencies.svg)

```bash
python3 Scripts/generate-module-graph.py
```

Graphviz(`dot`), Tuist, Swift, Python 3가 필요합니다. 이 스크립트는 `tuist graph --format json`의 앱·데모 의존성과 각 로컬 패키지의 `swift package dump-package` 결과를 합칩니다. 의존 관계를 수동으로 지정하지 않고 실제 제품이 노출하는 타깃까지 연결합니다. 화살표는 사용하는 타깃에서 의존하는 타깃 방향이며, 점선은 외부 패키지 제품에 대한 직접 의존성입니다. 외부 패키지 내부의 전이 의존성은 펼치지 않습니다.

- `module-dependencies.svg` / `.png`: 앱·데모와 패키지 내부 타깃을 포함한 전체 그래프
- `package-target-dependencies.svg` / `.png`: 로컬 패키지 내부 타깃 중심 그래프
- `module-dependencies.json`: 추출한 노드와 직접 의존성 목록

기본 `tuist graph`만 실행하면 이 Tuist 버전에서는 네이티브 Swift Package 내부 타깃 간 관계가 생략됩니다.

![패키지 내부 타깃 의존 관계](package-target-dependencies.svg)

## 검증

앱 통합은 iOS 스킴을 빌드해 확인합니다.

```bash
xcodebuild -workspace ExpenseTracker.xcworkspace \
    -scheme ExpenseTracker \
    -destination 'generic/platform=iOS Simulator' \
    CODE_SIGNING_ALLOWED=NO build
```

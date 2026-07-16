# mvvm_swiftui

SwiftUI + **Observation (`@Observable`)** 로 만든 MVVM 학습용 예제입니다.
"사용자 목록 → 상세" 라는 작은 앱으로 MVVM 각 계층의 역할을 보여줍니다.

> 같은 앱을 Flutter / Jetpack Compose 로도 구현해 비교합니다.
> 세 프로젝트의 관계와 차이는 [상위 README.md](../README.md) 를 참고하세요.

## 무엇을 하는 앱인가

- 1초 로딩 후 사용자 목록을 보여줍니다. (로딩 / 에러 / 데이터 상태 처리)
- 항목을 탭하면 상세 화면으로 이동합니다. (id 별로 데이터를 불러옴)
- 새로고침 버튼으로 목록을 다시 불러옵니다.

## MVVM 계층 구조

```
mvvm_swiftui/
├─ Model/User.swift                    Model      순수 데이터 (SwiftUI 의존 X)
├─ Repository/UserRepository.swift     Repository async throws 로 데이터 제공
├─ ViewModel/
│  ├─ LoadState.swift                  상태 타입  로딩/성공/실패 enum (AsyncValue 대역)
│  ├─ UserListViewModel.swift          ViewModel  목록 상태 + 로직
│  └─ UserDetailViewModel.swift        ViewModel  상세 상태 (id를 init으로 받음)
├─ View/
│  ├─ UserListView.swift               View       UI만. 상태 관찰 + 명령 호출
│  └─ UserDetailView.swift             View       상세 UI
├─ ContentView.swift                   NavigationStack + 화면 라우팅
└─ mvvm_swiftuiApp.swift               앱 진입점
```

의존성은 항상 한 방향입니다: **View → ViewModel → Repository → Model** (역방향 금지).
ViewModel 파일에 `import SwiftUI` 가 없다는 점이 MVVM이 지켜지고 있다는 증거입니다.

## 핵심 개념 (SwiftUI / Observation)

| 개념 | 코드 | 역할 |
|---|---|---|
| 상태 타입 | `enum LoadState<Value>` | 로딩/성공/실패를 한 타입으로 (직접 정의) |
| ViewModel | `@Observable class` | 상태 보관 + 로직 |
| 관찰 가능화 | `@Observable` | 프로퍼티가 바뀌면 읽던 View가 다시 그려짐 |
| 소유 | `@State private var viewModel` | View가 ViewModel 인스턴스를 직접 소유 |
| 그리기(구독) | `viewModel.state` 읽기 | 읽은 프로퍼티가 바뀌면 body 재실행 |
| 분기 | `switch state { ... }` | 로딩/에러/데이터 분기 |
| 명령 | `viewModel.load()` | ViewModel 메서드 호출 |
| 일회성 반응 | `.onChange(of:)` | 스낵바/알럿 등 |
| id별 상태 | `init(userId:)` | id를 받는 인스턴스 |
| 스레드 | `@MainActor` | UI 상태는 메인 스레드에서만 |

핵심: **ViewModel은 `state = ...` 로 상태만 바꾸고, View는 그 프로퍼티를 읽어 스스로 다시 그린다.**
ViewModel은 View를 참조하지 않습니다(= MVVM, not MVP).

### 참고 — `@Observable` 은 iOS 17+ 방식

예전에는 `ObservableObject` + `@Published` + `@StateObject` 를 썼습니다.
지금은 클래스에 `@Observable` 하나만 붙이면 모든 프로퍼티가 자동 관찰되고,
View가 **실제로 읽은** 프로퍼티만 다시 그리도록 자동 최적화됩니다.

## 실행

Xcode 로 `mvvm_swiftui.xcodeproj` 를 열고 시뮬레이터에서 Run.

명령줄 빌드(컴파일 검증):

```bash
xcodebuild -scheme mvvm_swiftui -destination 'generic/platform=iOS Simulator' build
```

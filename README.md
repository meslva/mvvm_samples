# MVVM, 세 프레임워크로 비교하기

이 문서는 **동일한 앱을 Flutter · SwiftUI · Jetpack Compose 세 가지로 구현한** 세 프로젝트를
한자리에서 비교합니다. 목적은 하나입니다:

> **"MVVM은 프레임워크가 달라도 본질이 같다"** 를 코드로 확인하고,
> 프레임워크마다 그 본질을 **어떤 문법/도구로** 표현하는지 익힌다.

## 세 프로젝트는 무엇인가

셋 다 기능이 완전히 똑같은 **"사용자 목록 → 상세" 앱**입니다.

- 1초 로딩 후 사용자 3명의 목록 표시 (로딩 / 에러 / 데이터 상태 처리)
- 항목을 탭하면 id별 상세 화면으로 이동
- 새로고침으로 목록 다시 불러오기

| 프로젝트 | 폴더 | 언어 | UI | 상태관리 |
|---|---|---|---|---|
| **mvvm_flutter** | [`mvvm_flutter/`](mvvm_flutter/README.md) | Dart | Flutter | flutter_riverpod |
| **mvvm_swiftui** | [`mvvm_swiftui/`](mvvm_swiftui/README.md) | Swift | SwiftUI | Observation (`@Observable`) |
| **mvvm_compose** | [`mvvm_compose/`](mvvm_compose/README.md) | Kotlin | Jetpack Compose | AndroidX ViewModel + StateFlow |

각 프로젝트의 개별 설명은 해당 폴더의 `README.md` 를 보세요.

## MVVM 이란 (이 예제 기준)

네 개의 계층으로 나누고, 의존성을 **한 방향으로만** 흐르게 합니다.

```mermaid
flowchart LR
    View["View · UI"] -->|명령 호출| ViewModel["ViewModel · 상태 + 로직"]
    ViewModel -->|데이터 요청| Repository["Repository · 데이터 출처"]
    Repository -->|반환| Model["Model · 순수 데이터"]
    ViewModel -. 상태 변경 → View가 관찰 .-> View

    classDef view fill:#dcfce7,stroke:#22c55e,color:#14532d;
    classDef vm fill:#dbeafe,stroke:#3b82f6,color:#1e3a8a;
    classDef repo fill:#fef9c3,stroke:#eab308,color:#713f12;
    classDef model fill:#fae8ff,stroke:#a855f7,color:#581c87;
    class View view;
    class ViewModel vm;
    class Repository repo;
    class Model model;
```

- 실선(→)은 **의존/호출 방향**: `View → ViewModel → Repository → Model` (한 방향).
- 점선(⇢)은 **관찰**: ViewModel이 상태를 바꾸면 View가 관찰해 스스로 다시 그린다.
- **ViewModel은 View를 절대 참조하지 않는다.** (← MVVM, not MVP)

- **Model** — 순수 데이터. UI를 모른다.
- **Repository** — 데이터를 "어디서" 가져오는지. (네트워크/DB 자리)
- **ViewModel** — 화면이 보여줄 **상태**와 **로직**. UI 라이브러리를 import 하지 않는다.
- **View** — UI만. 상태를 관찰해 그리고, 입력이 오면 ViewModel에 명령한다.

## 셋이 똑같은 것 (MVVM의 본질)

프레임워크가 달라도 아래는 동일합니다.

### 1. ViewModel은 "상태만 바꾸고", View는 "관찰해서 스스로 그린다"

ViewModel 어디에도 `view.showX()` 같은 호출이 없습니다. 상태 대입이 전부입니다.

```dart
// Flutter
state = const AsyncValue.loading();
state = AsyncValue.data(users);
```
```swift
// SwiftUI
state = .loading
state = .loaded(users)
```
```kotlin
// Compose
_uiState.value = UiState.Loading
_uiState.value = UiState.Success(users)
```

새로고침을 눌렀을 때 벌어지는 일 (세 프레임워크 공통 흐름):

```mermaid
sequenceDiagram
    actor U as 사용자
    participant V as View
    participant VM as ViewModel
    participant R as Repository

    U->>V: 새로고침 탭
    V->>VM: load() 호출
    VM->>VM: state = 로딩
    VM-->>V: 관찰 → 다시 그림 (스피너)
    VM->>R: 데이터 요청
    R-->>VM: 사용자 목록
    VM->>VM: state = 데이터
    VM-->>V: 관찰 → 다시 그림 (목록)
```

`VM-->>V` 점선은 "ViewModel이 View를 호출"하는 게 아니라, **상태가 바뀌어 View가 관찰로
감지해 스스로 다시 그리는 것**입니다. ViewModel은 여전히 View를 모릅니다.

### 2. ViewModel은 View를 모른다 (리트머스: UI import 없음)

세 ViewModel 파일 모두 UI 라이브러리 import가 **없습니다**.

| | 있으면 안 되는 import |
|---|---|
| Flutter | `package:flutter/material.dart` |
| SwiftUI | `import SwiftUI` |
| Compose | `androidx.compose.*` |

이게 MVVM이 MVP/MVC 와 구분되는 결정적 지점입니다. ViewModel이 View 참조(포인터)를
가지지 않기 때문에, View 없이도 ViewModel을 테스트/재사용할 수 있습니다.

### 3. 로딩/에러/데이터를 "한 타입"으로 표현 (sum type)

이름만 다를 뿐 완전히 같은 발상입니다.

| Flutter | SwiftUI | Compose |
|---|---|---|
| `AsyncValue<T>` (내장) | `enum LoadState<T>` | `sealed interface UiState<T>` |

## 셋이 다른 것 (프레임워크의 성격)

### 개념 대응표

| 개념 | Flutter + Riverpod | SwiftUI | Compose |
|---|---|---|---|
| 상태 타입 | `AsyncValue<T>` **(내장)** | `enum LoadState<T>` | `sealed interface UiState<T>` |
| ViewModel 정체 | `AsyncNotifier` | `@Observable class` | `ViewModel` (androidx) |
| 상태 변경 | `state = ...` | `state = ...` | `_uiState.value = ...` |
| View가 VM 얻기 | `ref.watch(provider)` (열쇠) | `@State` 직접 소유 | `viewModel()` |
| 그리기(구독) | `ref.watch` | `viewModel.state` 읽기 | `collectAsStateWithLifecycle()` |
| 분기 | `.when(...)` | `switch` | `when` |
| 명령 | `.notifier.refresh()` | `viewModel.load()` | `viewModel.load()` |
| 비동기 영역 | (Riverpod 관리) | `Task` / `async` | `viewModelScope.launch` |
| 일회성 반응 | `ref.listen` | `.onChange(of:)` | `LaunchedEffect` |
| id별 상태 | `.family(id)` | `init(userId:)` | `viewModel(key=, factory=)` |
| 부분 구독 | `.select(...)` (수동) | `@Observable` 자동 | recomposition 자동 |
| 화면 전환 | `Navigator.push` | `NavigationStack` | `NavHost` |

### 성격 차이 요약

| 축 | Flutter | SwiftUI | Compose |
|---|---|---|---|
| 상태 타입 제공 | **내장**(`AsyncValue`) | 직접 만듦 | 직접 만듦 |
| View↔VM 연결 | provider(열쇠) 경유 | 인스턴스 **직접 소유** | `viewModel()` 팩토리 |
| 스레드/동시성 | 거의 신경 안 씀(단일 스레드) | **명시적**(`@MainActor`) | **명시적**(코루틴/`viewModelScope`) |
| VM 생명주기 | provider가 관리 | `@State`가 View에 묶음 | **화면 회전에도 생존** |

주목할 차이 두 가지:

1. **동시성** — Dart는 단일 스레드라 "어느 스레드?"를 거의 신경 쓰지 않지만,
   Swift/Kotlin은 진짜 멀티스레드라 UI 상태 갱신을 **명시적으로** 메인 스레드에 묶습니다
   (`@MainActor` / 코루틴 디스패처). 그래서 SwiftUI/Compose에는 Flutter에 없는
   "스레드 격리" 개념이 등장합니다.

2. **ViewModel 생명주기** — 안드로이드의 `ViewModel`은 화면 회전(configuration change)에도
   살아남아 상태를 유지합니다. 이것이 안드로이드가 `ViewModel` 이라는 별도 클래스를 둔
   역사적 이유이며, Flutter/SwiftUI에는 없는 특징입니다.

## "관찰(observe)"의 구현이 어떻게 다른가

MVVM의 심장인 "상태가 바뀌면 화면이 갱신된다"를 각자 이렇게 구현합니다.

- **Flutter** — `ref.watch(provider)` 로 구독. 상태가 바뀌면 위젯 `build()` 재실행.
- **SwiftUI** — `@Observable` 이 프로퍼티 접근을 추적. View가 **읽은** 프로퍼티가 바뀌면
  `body` 재실행. (읽은 것만 → 자동 부분 구독)
- **Compose** — `StateFlow` 를 `collectAsStateWithLifecycle()` 로 구독. 값이 바뀌면
  해당 Composable recomposition.

셋 다 "구독 → 상태 변경 → 화면 재구성" 이라는 흐름은 같고, **구독의 문법과 최적화 방식만**
다릅니다.

## 어떻게 활용하나

1. 한 프로젝트(예: `mvvm_flutter`)로 앱을 실행해 동작을 익힌다.
2. 같은 기능의 다른 프로젝트를 열어 **파일 대 파일**로 비교한다. (구조가 1:1 대응)
3. 위 대응표를 기준으로 "이 개념이 저 프레임워크에선 뭐지?" 를 오간다.

MVVM은 특정 프레임워크의 기능이 아니라 **설계 방식**입니다. 세 코드를 나란히 보면
"프레임워크가 주는 도구는 달라도, 계층을 나누고 의존성을 한 방향으로 두는 원칙은 같다" 는
점이 분명해집니다.

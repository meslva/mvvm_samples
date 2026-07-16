# mvvm_compose

Jetpack Compose + **AndroidX `ViewModel` + `StateFlow`** 로 만든 MVVM 학습용 예제입니다.
"사용자 목록 → 상세" 라는 작은 앱으로 MVVM 각 계층의 역할을 보여줍니다.

> 같은 앱을 Flutter / SwiftUI 로도 구현해 비교합니다.
> 세 프로젝트의 관계와 차이는 [상위 README.md](../README.md) 를 참고하세요.

## 무엇을 하는 앱인가

- 1초 로딩 후 사용자 목록을 보여줍니다. (로딩 / 에러 / 데이터 상태 처리)
- 항목을 탭하면 상세 화면으로 이동합니다. (id 별로 데이터를 불러옴)
- 새로고침 버튼으로 목록을 다시 불러옵니다.

## MVVM 계층 구조

```
app/src/main/java/com/example/mvvm_compose/
├─ model/User.kt                       Model      순수 데이터 (Compose 의존 X)
├─ repository/UserRepository.kt        Repository suspend 함수로 데이터 제공
├─ viewmodel/
│  ├─ UiState.kt                       상태 타입  sealed interface (AsyncValue 대역)
│  ├─ UserListViewModel.kt             ViewModel  목록 상태 + 로직
│  └─ UserDetailViewModel.kt           ViewModel  상세 상태 (id를 생성자로 받음)
├─ ui/
│  ├─ UserListScreen.kt                View       Composable. 상태 구독 + 명령 호출
│  └─ UserDetailScreen.kt              View       상세 Composable
└─ MainActivity.kt                     NavHost + 화면 라우팅
```

의존성은 항상 한 방향입니다: **View → ViewModel → Repository → Model** (역방향 금지).
ViewModel 파일에 `androidx.compose.*` import 가 없다는 점이 MVVM이 지켜지고 있다는 증거입니다.

## 핵심 개념 (Compose / AndroidX)

| 개념 | 코드 | 역할 |
|---|---|---|
| 상태 타입 | `sealed interface UiState<T>` | 로딩/성공/실패를 한 타입으로 (직접 정의) |
| ViewModel | `class … : ViewModel()` | 상태 보관 + 로직 (화면 회전에도 생존) |
| 상태 보관 | `StateFlow` (`_uiState` / `uiState`) | 관찰 가능한 상태. 내부 변경 / 외부 읽기 분리 |
| 얻기 | `viewModel()` | 화면에 붙은 ViewModel 가져오기(없으면 생성) |
| 그리기(구독) | `collectAsStateWithLifecycle()` | 값 바뀌면 recomposition |
| 분기 | `when (state) { ... }` | 로딩/에러/데이터 분기 |
| 명령 | `viewModel.load()` | ViewModel 함수 호출 |
| 비동기 영역 | `viewModelScope.launch` | VM 생존 동안만 도는 코루틴 |
| 일회성 반응 | `LaunchedEffect(key)` | 스낵바 등 |
| id별 상태 | `viewModel(key=…, factory=…)` | id로 키잉된 인스턴스 |
| 화면 전환 | `NavHost` / `composable` | 목록 → 상세 |

핵심: **ViewModel은 `_uiState.value = ...` 로 상태만 바꾸고, View는 `collectAsStateWithLifecycle` 로 구독해 스스로 다시 그린다.**
ViewModel은 View를 참조하지 않습니다(= MVVM, not MVP).

## 실행

Android Studio 로 열고 실행하거나:

```bash
./gradlew installDebug          # 기기/에뮬레이터에 설치
./gradlew :app:compileDebugKotlin   # 컴파일만 검증
```

## 주요 의존성

- `androidx.lifecycle:lifecycle-viewmodel-compose` — `viewModel()`
- `androidx.lifecycle:lifecycle-runtime-compose` — `collectAsStateWithLifecycle()`
- `androidx.navigation:navigation-compose` — `NavHost`

# mvvm_flutter

Flutter + **flutter_riverpod** 로 만든 MVVM 학습용 예제입니다.
"사용자 목록 → 상세" 라는 아주 작은 앱을 통해 MVVM의 각 계층이 어떤 역할을 하는지 보여줍니다.

> 같은 앱을 SwiftUI / Jetpack Compose 로도 구현해 비교합니다. 세 프로젝트의 관계와
> 프레임워크별 차이는 [상위 README.md](../README.md) 를 참고하세요.

## 무엇을 하는 앱인가

- 1초 로딩 후 사용자 목록을 보여줍니다. (로딩 / 에러 / 데이터 상태 처리)
- 항목을 탭하면 상세 화면으로 이동합니다. (id 별로 데이터를 불러옴)
- 새로고침 버튼으로 목록을 다시 불러옵니다.

## MVVM 계층 구조

```
lib/
├─ model/user.dart                    Model      순수 데이터 (Flutter 의존 X)
├─ repository/user_repository.dart    Repository 데이터를 "어디서" 가져올지
├─ viewmodel/
│  ├─ user_list_viewmodel.dart        ViewModel  목록 상태 + 로직
│  └─ user_detail_viewmodel.dart      ViewModel  상세 상태 (id별, .family)
├─ view/
│  ├─ user_list_view.dart             View       UI만. 상태 watch + 명령 호출
│  └─ user_detail_view.dart           View       상세 UI
└─ main.dart                          ProviderScope 로 앱을 감쌈
```

의존성은 항상 한 방향입니다: **View → ViewModel → Repository → Model** (역방향 금지).
ViewModel 파일에 `package:flutter/material.dart` import 가 없다는 점이 MVVM이 지켜지고 있다는 증거입니다.

## 핵심 개념 (Riverpod)

| 개념 | 코드 | 역할 |
|---|---|---|
| 상태 타입 | `AsyncValue<T>` | 로딩/에러/데이터를 한 타입으로 (프레임워크 내장) |
| ViewModel | `AsyncNotifier` | 상태 보관 + 로직 |
| provider | `AsyncNotifierProvider` | View가 ViewModel에 접근하는 "열쇠" |
| 그리기(구독) | `ref.watch(provider)` | 상태 바뀌면 build 재실행 |
| 명령 | `ref.read(provider.notifier).refresh()` | ViewModel 메서드 호출 |
| 일회성 반응 | `ref.listen` | 스낵바 등 (그리기 아님) |
| id별 상태 | `.family(id)` | 파라미터별 인스턴스 |
| 부분 구독 | `.select(...)` | 특정 값만 구독해 재빌드 최소화 |

핵심: **ViewModel은 `state = ...` 로 상태만 바꾸고, View는 `ref.watch` 로 관찰해 스스로 다시 그린다.**
ViewModel은 View를 참조하지 않습니다(= MVVM, not MVP).

## 실행

```bash
flutter pub get
flutter run
```

## 테스트

```bash
flutter test
```

`test/widget_test.dart` 는 `overrideWithValue` 로 진짜 Repository 대신 가짜(Fake) Repository를
끼워 넣어, ViewModel/View 코드를 한 줄도 바꾸지 않고 화면을 검증합니다.

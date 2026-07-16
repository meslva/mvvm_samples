import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/user.dart';
import '../repository/user_repository.dart';

/// ViewModel 계층.
///
/// - 화면이 보여줄 "상태"를 가집니다: `AsyncValue<List<User>>`
///   (로딩 / 에러 / 데이터 세 경우를 한 타입으로 표현)
/// - Repository에서 데이터를 가져오는 "로직"을 가집니다.
/// - View(위젯)에는 전혀 의존하지 않습니다. 색, 버튼, 텍스트 같은 UI는 몰라요.
///
/// [의존성 방향 리트머스] 이 파일에 `import 'package:flutter/material.dart';`가
/// 없다는 점을 보세요. ViewModel이 Widget/BuildContext/Color를 알기 시작하면
/// 그 순간 View와 얽혀 MVVM이 깨집니다. 의존은 항상 한 방향입니다:
///   View ──▶ ViewModel ──▶ Repository ──▶ Model   (역방향 금지)
///
/// View는 이 ViewModel의 상태를 watch 하고, 명령(refresh)을 호출할 뿐입니다.
class UserListViewModel extends AsyncNotifier<List<User>> {
  /// AsyncNotifier가 처음 만들어질 때 자동으로 호출됩니다.
  /// 여기서 반환한 Future가 곧 초기 상태(로딩 → 데이터/에러)가 됩니다.
  @override
  Future<List<User>> build() async {
    return _fetch();
  }

  /// View에서 호출하는 "명령". 목록을 다시 불러옵니다.
  Future<void> refresh() async {
    // 상태를 로딩으로 바꾼 뒤, 결과를 다시 상태에 담습니다.
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetch);
  }

  /// 실제 데이터 요청은 Repository에 위임합니다.
  Future<List<User>> _fetch() {
    final repository = ref.read(userRepositoryProvider);
    return repository.fetchUsers();
  }
}

/// ViewModel을 View에 연결해 주는 provider.
/// View는 `ref.watch(userListViewModelProvider)`로 상태를 구독합니다.
final userListViewModelProvider =
    AsyncNotifierProvider<UserListViewModel, List<User>>(
  UserListViewModel.new,
);

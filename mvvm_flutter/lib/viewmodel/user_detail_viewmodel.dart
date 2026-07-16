import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/user.dart';
import '../repository/user_repository.dart';

/// 상세 화면용 ViewModel.
///
/// 앞의 UserListViewModel과 다른 점은 딱 하나: **인자(id)를 받는다**는 것.
/// "사용자 1번", "사용자 2번"처럼 파라미터마다 다른 상태가 필요할 때
/// family를 씁니다. Riverpod이 id별로 인스턴스를 따로 만들어 캐시합니다.
///
/// `FamilyAsyncNotifier<상태타입, 인자타입>` → 여기선 `<User, int>`.
class UserDetailViewModel extends FamilyAsyncNotifier<User, int> {
  /// family에서는 build가 인자(id)를 받습니다.
  /// 넘어온 인자는 `arg`로도 접근할 수 있습니다.
  @override
  Future<User> build(int id) async {
    return ref.read(userRepositoryProvider).fetchUser(id);
  }
}

/// family provider. 사용할 때 인자를 함께 넘깁니다:
///   ref.watch(userDetailViewModelProvider(1))   // 1번 사용자
final userDetailViewModelProvider =
    AsyncNotifierProvider.family<UserDetailViewModel, User, int>(
  UserDetailViewModel.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/user.dart';

/// Repository 계층.
///
/// "데이터를 어디서 가져오는가"만 책임집니다.
/// 지금은 네트워크 대신 딜레이 + 하드코딩으로 흉내 냈지만,
/// 실제 앱에서는 이 안에서 HTTP 호출이나 DB 조회를 합니다.
/// ViewModel은 이 인터페이스만 알면 되고, 내부 구현은 몰라도 됩니다.
// 두 메서드(fetchUsers / fetchUser)가 함께 쓰는 가짜 데이터.
const _users = [
  User(id: 1, name: '김민준', email: 'minjun@example.com'),
  User(id: 2, name: '이서연', email: 'seoyeon@example.com'),
  User(id: 3, name: '박도윤', email: 'doyun@example.com'),
];

class UserRepository {
  /// 전체 목록을 가져옵니다.
  Future<List<User>> fetchUsers() async {
    // 네트워크 지연을 흉내 냅니다.
    await Future.delayed(const Duration(seconds: 1));
    return _users;
  }

  /// id로 사용자 한 명을 가져옵니다. (상세 화면에서 사용)
  Future<User> fetchUser(int id) async {
    await Future.delayed(const Duration(seconds: 1));
    return _users.firstWhere((user) => user.id == id);
  }
}

/// Repository를 앱 전역에 제공하는 provider.
/// ViewModel이 `ref.read(userRepositoryProvider)`로 꺼내 씁니다.
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

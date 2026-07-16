// MVVM 구조 덕분에 View를 테스트할 때 진짜 Repository 대신
// 가짜(Fake) Repository를 provider override로 끼워 넣을 수 있습니다.
// ViewModel/View 코드는 한 줄도 바꾸지 않습니다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mvvm_flutter/model/user.dart';
import 'package:mvvm_flutter/repository/user_repository.dart';
import 'package:mvvm_flutter/view/user_list_view.dart';

class FakeUserRepository extends UserRepository {
  @override
  Future<List<User>> fetchUsers() async {
    return const [
      User(id: 1, name: '테스트', email: 'test@example.com'),
    ];
  }
}

void main() {
  testWidgets('로딩 후 사용자 목록을 보여준다', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(FakeUserRepository()),
        ],
        child: const MaterialApp(home: UserListView()),
      ),
    );

    // 처음에는 로딩 인디케이터가 보입니다.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // 데이터가 도착할 때까지 기다립니다.
    await tester.pumpAndSettle();

    // 이제 사용자 이름이 화면에 나타납니다.
    expect(find.text('테스트'), findsOneWidget);
  });
}

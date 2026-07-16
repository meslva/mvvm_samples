import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodel/user_list_viewmodel.dart';
import 'user_detail_view.dart';

/// View 계층.
///
/// 하는 일은 딱 두 가지입니다:
/// 1. ViewModel의 상태를 watch 해서 화면에 그린다.
/// 2. 사용자 입력이 오면 ViewModel의 명령을 호출한다.
///
/// 데이터를 어떻게 가져오는지, 로딩을 어떻게 관리하는지는 전혀 모릅니다.
/// ConsumerWidget: Riverpod 상태를 읽을 수 있는 위젯입니다.
class UserListView extends ConsumerWidget {
  const UserListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // [#2 ref.listen] 에러가 났을 때 스낵바를 한 번 띄웁니다. (그리기가 아닌 사건 처리)
    ref.listen(userListViewModelProvider, (previous, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('목록을 불러오지 못했습니다')),
        );
      }
    });

    // ViewModel의 현재 상태를 구독합니다. 상태가 바뀌면 이 build가 다시 돕니다.
    final usersState = ref.watch(userListViewModelProvider);

    // [#4 select] 전체 상태가 아니라 '인원수'만 구독합니다.
    // 인원수가 그대로면 리스트 내용이 바뀌어도 이 값 때문에 다시 그리지는 않습니다.
    final count = ref.watch(
      userListViewModelProvider.select((state) => state.valueOrNull?.length ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('사용자 목록 ($count명)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            // 명령을 ViewModel에 위임합니다.
            onPressed: () =>
                ref.read(userListViewModelProvider.notifier).refresh(),
          ),
        ],
      ),
      // AsyncValue.when: 로딩 / 에러 / 데이터 세 경우를 각각 그려 줍니다.
      body: usersState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('에러가 발생했습니다: $error')),
        data: (users) => ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return ListTile(
              leading: CircleAvatar(child: Text(user.name.substring(0, 1))),
              title: Text(user.name),
              subtitle: Text(user.email),
              // 탭하면 상세 화면으로 이동. id를 넘겨 family provider가 쓰게 합니다.
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => UserDetailView(userId: user.id),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

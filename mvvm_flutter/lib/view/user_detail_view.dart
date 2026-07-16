import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodel/user_detail_viewmodel.dart';

/// 상세 화면 View.
///
/// 목록에서 넘겨받은 userId로 family provider를 구독합니다.
class UserDetailView extends ConsumerWidget {
  const UserDetailView({super.key, required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // [#2 ref.listen] 상태가 '바뀔 때 한 번' 실행되는 콜백.
    // watch(그리기)와 달리, 스낵바처럼 일회성 사건에 씁니다.
    ref.listen(userDetailViewModelProvider(userId), (previous, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('사용자를 불러오지 못했습니다')),
        );
      }
    });

    // [#3 family] provider에 인자(userId)를 넣어 구독합니다.
    final userState = ref.watch(userDetailViewModelProvider(userId));

    return Scaffold(
      appBar: AppBar(title: const Text('사용자 상세')),
      body: userState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('에러가 발생했습니다: $error')),
        data: (user) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('이름: ${user.name}', style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text('이메일: ${user.email}'),
              const SizedBox(height: 8),
              Text('ID: ${user.id}'),
            ],
          ),
        ),
      ),
    );
  }
}

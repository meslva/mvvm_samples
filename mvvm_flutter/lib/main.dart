import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'view/user_list_view.dart';

void main() {
  // ProviderScope: Riverpod을 쓰기 위한 최상단 래퍼.
  // 앱 전체의 provider 상태를 여기서 보관합니다.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MVVM Flutter',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const UserListView(),
    );
  }
}

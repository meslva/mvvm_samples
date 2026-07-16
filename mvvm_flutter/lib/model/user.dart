/// Model 계층.
///
/// 순수 데이터만 담습니다. Flutter/Riverpod에 의존하지 않으며,
/// 화면이 어떻게 생겼는지도 전혀 알지 못합니다.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;
}

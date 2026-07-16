import Foundation

/// Model 계층.
///
/// 순수 데이터만 담습니다. SwiftUI에 의존하지 않으며,
/// 화면이 어떻게 생겼는지도 전혀 알지 못합니다.
/// (Flutter의 lib/model/user.dart 와 동일한 역할)
///
/// Identifiable: List가 각 항목을 구분할 때 쓰는 id를 제공.
struct User: Identifiable {
    let id: Int
    let name: String
    let email: String
}

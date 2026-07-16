import Foundation

/// Flutter의 `AsyncValue<T>`에 해당하는 타입.
///
/// 로딩 / 성공 / 실패 세 경우를 한 타입으로 표현합니다.
/// Riverpod은 이걸 프레임워크가 기본 제공(AsyncValue)하지만,
/// SwiftUI에는 없어서 이렇게 직접 만듭니다.
///
/// View에서는 switch로 세 경우를 나눠 그립니다 (Flutter의 when 에 해당).
enum LoadState<Value> {
    case loading
    case loaded(Value)
    case failed(Error)
}

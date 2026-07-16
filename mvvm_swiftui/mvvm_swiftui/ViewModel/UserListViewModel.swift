import Foundation
import Observation

/// ViewModel 계층.
///
/// - 화면이 보여줄 "상태"를 가집니다: LoadState<[User]>
///   (로딩 / 에러 / 데이터 세 경우를 한 타입으로 표현)
/// - Repository에서 데이터를 가져오는 "로직"을 가집니다.
/// - View에는 전혀 의존하지 않습니다.
///
/// [의존성 방향 리트머스] 이 파일에 `import SwiftUI`가 없다는 점을 보세요.
/// ViewModel이 View/Color/Button 같은 UI 타입을 알기 시작하면 MVVM이 깨집니다.
/// 의존은 항상 한 방향입니다:
///   View ──▶ ViewModel ──▶ Repository ──▶ Model   (역방향 금지)
///
/// @Observable: 이 클래스의 프로퍼티(state)가 바뀌면, 그 값을 읽던 View가
///              자동으로 다시 그려집니다. (Flutter의 ref.watch 자동 재빌드에 해당)
/// @MainActor: 상태 변경을 항상 메인 스레드에서 하도록 보장(UI 안전).
@MainActor
@Observable
final class UserListViewModel {
    /// 화면이 보여줄 상태. 이 값을 바꾸면 View가 자동으로 다시 그립니다.
    /// (Flutter의 `state = ...` 대입 = 자동 통지 와 동일)
    var state: LoadState<[User]> = .loading

    private let repository: UserRepository

    /// Repository를 주입받습니다. (Flutter의 provider override처럼, 테스트에서 가짜를 주입 가능)
    /// 기본 인자(= UserRepository())를 두지 않는 이유: @MainActor init의 기본 인자 표현식이
    /// 격리 경고를 일으켜서, 생성을 호출부(@MainActor인 View.init)로 옮겼습니다.
    init(repository: UserRepository) {
        self.repository = repository
    }

    /// 목록을 불러옵니다. 최초 로드 + 새로고침 공용.
    /// (Flutter의 build() 초기 로드 + refresh() 를 하나로 합친 셈)
    func load() async {
        state = .loading
        do {
            let users = try await repository.fetchUsers()
            state = .loaded(users)
        } catch {
            state = .failed(error)
        }
    }
}

import Foundation
import Observation

/// 상세 화면용 ViewModel.
///
/// Flutter에서는 이 "id별로 다른 상태"를 Riverpod의 `.family`로 표현했습니다.
/// SwiftUI에는 family 개념이 없어서, 그냥 **id를 init으로 받는 인스턴스**를
/// 화면마다 하나씩 만듭니다. (id가 곧 이 ViewModel의 정체성)
@MainActor
@Observable
final class UserDetailViewModel {
    var state: LoadState<User> = .loading

    private let userId: Int
    private let repository: UserRepository

    init(userId: Int, repository: UserRepository) {
        self.userId = userId
        self.repository = repository
    }

    func load() async {
        state = .loading
        do {
            let user = try await repository.fetchUser(id: userId)
            state = .loaded(user)
        } catch {
            state = .failed(error)
        }
    }
}

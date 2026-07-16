import Foundation

// 두 메서드(fetchUsers / fetchUser)가 함께 쓰는 가짜 데이터.
private let sampleUsers = [
    User(id: 1, name: "김민준", email: "minjun@example.com"),
    User(id: 2, name: "이서연", email: "seoyeon@example.com"),
    User(id: 3, name: "박도윤", email: "doyun@example.com"),
]

/// Repository 계층.
///
/// "데이터를 어디서 가져오는가"만 책임집니다.
/// 지금은 네트워크 대신 sleep + 하드코딩으로 흉내 냈지만,
/// 실제 앱에서는 이 안에서 HTTP 호출이나 DB 조회를 합니다.
/// (Flutter의 lib/repository/user_repository.dart 와 동일한 역할)
struct UserRepository {
    /// 전체 목록을 가져옵니다.
    func fetchUsers() async throws -> [User] {
        // 네트워크 지연을 흉내 냅니다.
        try await Task.sleep(for: .seconds(1))
        return sampleUsers
    }

    /// id로 사용자 한 명을 가져옵니다. (상세 화면에서 사용)
    func fetchUser(id: Int) async throws -> User {
        try await Task.sleep(for: .seconds(1))
        guard let user = sampleUsers.first(where: { $0.id == id }) else {
            throw URLError(.badURL)
        }
        return user
    }
}

import SwiftUI

/// View 계층.
///
/// 하는 일은 딱 두 가지 (Flutter의 UserListView 와 동일):
/// 1. ViewModel의 상태를 관찰해서 화면에 그린다.
/// 2. 사용자 입력이 오면 ViewModel의 메서드를 호출한다.
struct UserListView: View {
    /// View가 ViewModel 인스턴스를 소유합니다.
    /// @State + @Observable 조합이 "관찰"을 만듭니다:
    /// viewModel.state 가 바뀌면 이 View가 자동으로 다시 그려집니다.
    /// (Flutter는 provider라는 열쇠를 거쳤지만, SwiftUI는 인스턴스를 직접 소유 —
    ///  이게 "일반적인 MVVM"에 더 가까운 형태)
    @State private var viewModel: UserListViewModel

    /// @State 초기화는 '프로퍼티 기본값' 자리가 아니라 View의 init에서 합니다.
    /// 기본값 자리(= UserListViewModel())는 nonisolated 문맥이라 @MainActor VM 생성 시 경고가 나지만,
    /// View.init은 @MainActor라서 경고 없이 생성됩니다.
    init() {
        _viewModel = State(wrappedValue: UserListViewModel(repository: UserRepository()))
    }

    /// Flutter의 `.select`(인원수만 구독)에 해당하는 계산 프로퍼티.
    /// @Observable은 실제로 읽은 값에만 반응하도록 자동 최적화해 줍니다.
    private var count: Int {
        if case .loaded(let users) = viewModel.state { return users.count }
        return 0
    }

    var body: some View {
        content
            .navigationTitle("사용자 목록 (\(count)명)")
            .toolbar {
                // 새로고침: 명령을 ViewModel에 위임.
                Button {
                    Task { await viewModel.load() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
            // 화면이 나타날 때 최초 로드. (Flutter의 build() 초기 로드에 해당)
            .task {
                await viewModel.load()
            }
    }

    /// LoadState를 switch로 분기 (Flutter의 usersState.when 에 해당).
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(let error):
            Text("에러가 발생했습니다: \(error.localizedDescription)")
        case .loaded(let users):
            List(users) { user in
                // 탭하면 상세로 이동. id를 넘겨 상세 ViewModel이 쓰게 합니다.
                NavigationLink(value: user.id) {
                    userRow(user)
                }
            }
        }
    }

    private func userRow(_ user: User) -> some View {
        HStack(spacing: 12) {
            Text(String(user.name.prefix(1)))
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.accentColor.opacity(0.2)))
            VStack(alignment: .leading, spacing: 2) {
                Text(user.name)
                Text(user.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

import SwiftUI

/// 상세 화면 View.
///
/// 목록에서 넘겨받은 userId로 상세 ViewModel을 만들어 관찰합니다.
struct UserDetailView: View {
    @State private var viewModel: UserDetailViewModel
    @State private var showError = false

    /// id를 받아 ViewModel을 생성. (Flutter의 family provider(userId) 에 해당)
    /// @State에 초기값을 주입할 땐 이 `_viewModel = State(initialValue:)` 형태를 씁니다.
    init(userId: Int) {
        _viewModel = State(initialValue: UserDetailViewModel(userId: userId, repository: UserRepository()))
    }

    var body: some View {
        content
            .navigationTitle("사용자 상세")
            .task {
                await viewModel.load()
            }
            // [ref.listen 대응] 상태가 '에러로 바뀌는 순간'에 한 번 반응(알럿 띄우기).
            // watch(그리기)와 달리, onChange는 변화에 곁다리 동작을 겁니다.
            .onChange(of: isError) { _, nowError in
                if nowError { showError = true }
            }
            .alert("사용자를 불러오지 못했습니다", isPresented: $showError) {
                Button("확인", role: .cancel) {}
            }
    }

    private var isError: Bool {
        if case .failed = viewModel.state { return true }
        return false
    }

    /// LoadState 분기 (Flutter의 when 에 해당).
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(let error):
            Text("에러가 발생했습니다: \(error.localizedDescription)")
        case .loaded(let user):
            VStack(alignment: .leading, spacing: 8) {
                Text("이름: \(user.name)").font(.title2)
                Text("이메일: \(user.email)")
                Text("ID: \(user.id)")
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

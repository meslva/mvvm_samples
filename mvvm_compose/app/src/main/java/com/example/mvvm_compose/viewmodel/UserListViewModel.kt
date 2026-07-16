package com.example.mvvm_compose.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.mvvm_compose.model.User
import com.example.mvvm_compose.repository.UserRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/**
 * ViewModel 계층.
 *
 * - 화면이 보여줄 "상태"를 가집니다: StateFlow<UiState<List<User>>>
 *   (로딩 / 에러 / 데이터 세 경우를 한 타입으로 표현)
 * - Repository에서 데이터를 가져오는 "로직"을 가집니다.
 * - View(Composable)에는 전혀 의존하지 않습니다.
 *
 * [의존성 방향 리트머스] 이 파일에 androidx.compose.* import가 없다는 점을 보세요.
 * ViewModel이 Composable/Modifier/Color 같은 UI를 알기 시작하면 MVVM이 깨집니다.
 *   View ──▶ ViewModel ──▶ Repository ──▶ Model   (역방향 금지)
 *
 * StateFlow: "관찰 가능한 상태 값". Compose가 이걸 구독하다가 값이 바뀌면 다시 그립니다.
 *            (Flutter의 ref.watch, SwiftUI의 @Observable 관찰에 해당)
 * - _uiState (private, 변경 가능): ViewModel 내부에서만 값을 바꿈
 * - uiState  (public, 읽기 전용): View는 읽기만 함  ← 캡슐화
 */
class UserListViewModel(
    private val repository: UserRepository,
) : ViewModel() {

    // repository 없이 생성할 수 있는 no-arg 생성자.
    // viewModel() 기본 팩토리가 이 생성자로 인스턴스를 만듭니다.
    constructor() : this(UserRepository())

    private val _uiState = MutableStateFlow<UiState<List<User>>>(UiState.Loading)
    val uiState: StateFlow<UiState<List<User>>> = _uiState.asStateFlow()

    // ViewModel이 만들어질 때 최초 로드. (Flutter build(), SwiftUI .task 에 해당)
    init {
        load()
    }

    /** 목록을 불러옵니다. 최초 로드 + 새로고침 공용. */
    fun load() {
        // viewModelScope: 이 ViewModel이 살아있는 동안만 도는 코루틴 영역.
        // ViewModel이 사라지면 진행 중인 작업도 자동 취소됩니다.
        viewModelScope.launch {
            _uiState.value = UiState.Loading
            _uiState.value = try {
                UiState.Success(repository.fetchUsers())
            } catch (e: Throwable) {
                UiState.Error(e)
            }
        }
    }
}

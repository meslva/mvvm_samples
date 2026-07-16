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
 * 상세 화면용 ViewModel.
 *
 * 목록 ViewModel과 다른 점은 딱 하나: **id를 생성자로 받는다**는 것.
 * Flutter는 이 "id별 상태"를 Riverpod `.family`로, SwiftUI는 init(userId:)로,
 * 안드로이드는 이렇게 생성자 인자 + 팩토리(뷰에서 지정)로 표현합니다.
 */
class UserDetailViewModel(
    private val userId: Int,
    private val repository: UserRepository = UserRepository(),
) : ViewModel() {

    private val _uiState = MutableStateFlow<UiState<User>>(UiState.Loading)
    val uiState: StateFlow<UiState<User>> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            _uiState.value = UiState.Loading
            _uiState.value = try {
                UiState.Success(repository.fetchUser(userId))
            } catch (e: Throwable) {
                UiState.Error(e)
            }
        }
    }
}

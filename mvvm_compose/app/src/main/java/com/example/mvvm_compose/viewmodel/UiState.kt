package com.example.mvvm_compose.viewmodel

/**
 * Flutter의 `AsyncValue<T>`, SwiftUI의 `LoadState<T>`에 해당하는 타입.
 *
 * 로딩 / 성공 / 실패 세 경우를 한 타입으로 표현합니다.
 * Flutter는 프레임워크가 기본 제공(AsyncValue)하지만,
 * Kotlin에는 없어서 이렇게 sealed interface로 직접 만듭니다.
 *
 * sealed: "이 타입을 상속(구현)하는 건 여기 적힌 셋뿐"이라는 봉인.
 * 덕분에 when으로 분기할 때 셋을 다 처리하면 else가 필요 없습니다.
 * (SwiftUI enum + associated value 와 같은 발상)
 */
sealed interface UiState<out T> {
    data object Loading : UiState<Nothing>
    data class Success<T>(val data: T) : UiState<T>
    data class Error(val throwable: Throwable) : UiState<Nothing>
}

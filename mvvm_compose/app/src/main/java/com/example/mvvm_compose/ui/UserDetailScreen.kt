package com.example.mvvm_compose.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.example.mvvm_compose.viewmodel.UiState
import com.example.mvvm_compose.viewmodel.UserDetailViewModel

/**
 * 상세 화면 (Composable).
 *
 * @param userId 목록에서 넘겨받은 사용자 id.
 * @param onBack 뒤로가기 콜백.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun UserDetailScreen(
    userId: Int,
    onBack: () -> Unit,
) {
    // [id별 인스턴스] 팩토리로 userId를 넣어 ViewModel을 만듭니다.
    // key = userId 라서, id가 다르면 다른 ViewModel 인스턴스가 만들어집니다.
    // (Flutter .family(id), SwiftUI init(userId:) 와 같은 "id로 키잉된 인스턴스")
    val viewModel: UserDetailViewModel = viewModel(
        key = "detail_$userId",
        factory = viewModelFactory {
            initializer { UserDetailViewModel(userId) }
        },
    )

    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val snackbarHostState = remember { SnackbarHostState() }

    // [ref.listen / onChange 대응] 상태가 '에러가 되는 순간'에 한 번 반응(스낵바).
    // LaunchedEffect는 key(isError)가 바뀔 때 곁다리 동작을 실행합니다.
    val isError = uiState is UiState.Error
    LaunchedEffect(isError) {
        if (isError) snackbarHostState.showSnackbar("사용자를 불러오지 못했습니다")
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("사용자 상세") },
                navigationIcon = { TextButton(onClick = onBack) { Text("뒤로") } },
            )
        },
        snackbarHost = { SnackbarHost(snackbarHostState) },
    ) { padding ->
        Box(Modifier.padding(padding).fillMaxSize()) {
            when (val state = uiState) {
                is UiState.Loading ->
                    CircularProgressIndicator(Modifier.align(Alignment.Center))

                is UiState.Error ->
                    Text(
                        "에러가 발생했습니다: ${state.throwable.message}",
                        Modifier.align(Alignment.Center),
                    )

                is UiState.Success -> {
                    val user = state.data
                    Column(Modifier.padding(24.dp)) {
                        Text("이름: ${user.name}", style = MaterialTheme.typography.titleLarge)
                        Spacer(Modifier.height(8.dp))
                        Text("이메일: ${user.email}")
                        Spacer(Modifier.height(8.dp))
                        Text("ID: ${user.id}")
                    }
                }
            }
        }
    }
}

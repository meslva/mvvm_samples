package com.example.mvvm_compose.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.mvvm_compose.model.User
import com.example.mvvm_compose.viewmodel.UiState
import com.example.mvvm_compose.viewmodel.UserListViewModel

/**
 * View 계층 (Composable).
 *
 * 하는 일은 딱 두 가지 (Flutter/SwiftUI 목록 화면과 동일):
 * 1. ViewModel의 상태를 구독해서 화면에 그린다.
 * 2. 입력이 오면 ViewModel의 함수를 호출한다.
 *
 * @param onUserClick 항목을 탭했을 때 상위(NavHost)에 "이 id로 이동해줘"를 알리는 콜백.
 *                    View는 화면 전환을 직접 하지 않고 콜백으로 위임합니다.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun UserListScreen(
    onUserClick: (Int) -> Unit,
    // viewModel(): 이 화면에 붙은 ViewModel을 가져옵니다(없으면 생성).
    // Flutter는 provider(열쇠), 안드로이드는 이 viewModel() 함수가 열쇠 역할.
    viewModel: UserListViewModel = viewModel(),
) {
    // StateFlow를 구독. 값이 바뀌면 이 Composable이 다시 그려집니다.
    // (Flutter ref.watch, SwiftUI viewModel.state 읽기 에 해당)
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()

    // Flutter의 .select(인원수만) 에 해당하는 파생 값.
    val count = (uiState as? UiState.Success)?.data?.size ?: 0

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("사용자 목록 (${count}명)") },
                actions = {
                    // 명령을 ViewModel에 위임.
                    TextButton(onClick = { viewModel.load() }) { Text("새로고침") }
                },
            )
        },
    ) { padding ->
        Box(Modifier.padding(padding).fillMaxSize()) {
            // UiState를 when으로 분기 (Flutter when, SwiftUI switch 에 해당).
            when (val state = uiState) {
                is UiState.Loading ->
                    CircularProgressIndicator(Modifier.align(Alignment.Center))

                is UiState.Error ->
                    Text(
                        "에러가 발생했습니다: ${state.throwable.message}",
                        Modifier.align(Alignment.Center),
                    )

                is UiState.Success ->
                    LazyColumn {
                        items(state.data, key = { it.id }) { user ->
                            UserRow(user = user, onClick = { onUserClick(user.id) })
                        }
                    }
            }
        }
    }
}

@Composable
private fun UserRow(user: User, onClick: () -> Unit) {
    ListItem(
        headlineContent = { Text(user.name) },
        supportingContent = { Text(user.email) },
        modifier = Modifier.clickable(onClick = onClick),
    )
}

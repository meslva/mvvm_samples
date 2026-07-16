package com.example.mvvm_compose

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.example.mvvm_compose.ui.UserDetailScreen
import com.example.mvvm_compose.ui.UserListScreen
import com.example.mvvm_compose.ui.theme.Mvvm_composeTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            Mvvm_composeTheme {
                // NavHost: 화면 스택을 관리. (Flutter Navigator, SwiftUI NavigationStack 에 해당)
                val navController = rememberNavController()
                NavHost(navController = navController, startDestination = "list") {
                    // 목록 화면
                    composable("list") {
                        UserListScreen(
                            onUserClick = { id -> navController.navigate("detail/$id") },
                        )
                    }
                    // 상세 화면: 경로에 userId를 담아 전달.
                    // (SwiftUI navigationDestination(for: Int.self) 에 해당)
                    composable(
                        route = "detail/{userId}",
                        arguments = listOf(navArgument("userId") { type = NavType.IntType }),
                    ) { backStackEntry ->
                        val userId = backStackEntry.arguments?.getInt("userId") ?: 0
                        UserDetailScreen(
                            userId = userId,
                            onBack = { navController.popBackStack() },
                        )
                    }
                }
            }
        }
    }
}

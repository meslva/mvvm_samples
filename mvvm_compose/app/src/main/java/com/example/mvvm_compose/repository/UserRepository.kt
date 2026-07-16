package com.example.mvvm_compose.repository

import com.example.mvvm_compose.model.User
import kotlinx.coroutines.delay

// 두 함수(fetchUsers / fetchUser)가 함께 쓰는 가짜 데이터.
private val sampleUsers = listOf(
    User(1, "김민준", "minjun@example.com"),
    User(2, "이서연", "seoyeon@example.com"),
    User(3, "박도윤", "doyun@example.com"),
)

/**
 * Repository 계층.
 *
 * "데이터를 어디서 가져오는가"만 책임집니다.
 * 지금은 네트워크 대신 delay + 하드코딩으로 흉내 냈지만,
 * 실제 앱에서는 이 안에서 Retrofit/Room 같은 걸로 HTTP·DB 접근을 합니다.
 * (Flutter의 user_repository.dart, SwiftUI의 UserRepository.swift 와 동일한 역할)
 *
 * suspend: "시간이 걸리는(비동기) 함수"라는 표시. 코루틴 안에서만 호출 가능.
 */
class UserRepository {
    /** 전체 목록을 가져옵니다. */
    suspend fun fetchUsers(): List<User> {
        delay(1000) // 네트워크 지연을 흉내 냅니다.
        return sampleUsers
    }

    /** id로 사용자 한 명을 가져옵니다. (상세 화면에서 사용) */
    suspend fun fetchUser(id: Int): User {
        delay(1000)
        return sampleUsers.first { it.id == id }
    }
}

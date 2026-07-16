package com.example.mvvm_compose.model

/**
 * Model 계층.
 *
 * 순수 데이터만 담습니다. Compose/안드로이드 UI에 의존하지 않으며,
 * 화면이 어떻게 생겼는지도 전혀 알지 못합니다.
 * (Flutter의 user.dart, SwiftUI의 User.swift 와 동일한 역할)
 */
data class User(
    val id: Int,
    val name: String,
    val email: String,
)

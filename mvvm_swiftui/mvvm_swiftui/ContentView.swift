//
//  ContentView.swift
//  mvvm_swiftui
//
//  Created by meslva on 7/16/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        // NavigationStack: 목록 → 상세 화면 전환을 담당.
        NavigationStack {
            UserListView()
                // 목록에서 NavigationLink(value: user.id)로 넘긴 Int를 받아
                // 상세 화면으로 연결. (Flutter의 Navigator.push + family(id) 조합에 해당)
                .navigationDestination(for: Int.self) { userId in
                    UserDetailView(userId: userId)
                }
        }
    }
}

#Preview {
    ContentView()
}

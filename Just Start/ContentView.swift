//
//  ContentView.swift
//  Just Start
//
//  메인 네비게이션 컨테이너

import SwiftUI

struct ContentView: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(path: $path)
                .navigationDestination(for: SessionInfo.self) { sessionInfo in
                    ExecutionView(path: $path, sessionInfo: sessionInfo)
                }
                .navigationDestination(for: SessionResult.self) { result in
                    TraceView(path: $path, result: result)
                }
        }
    }
}

#Preview {
    ContentView()
}

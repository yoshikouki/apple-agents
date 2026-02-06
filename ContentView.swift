//
//  ContentView.swift
//  apple-agents
//
//  Created by yoshikouki on 2026/02/05.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Hello, world!")
                .font(.system(size: 48, weight: .bold, design: .rounded))
            Text("Xcode 26.2 の Hello, world! です")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding(32)
    }
}

#Preview {
    ContentView()
}

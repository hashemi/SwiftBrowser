//
//  ContentView.swift
//  SwiftBrowser
//
//  Created by Ahmad Alhashemi on 17/03/2024.
//

import SwiftUI

let SCROLL_STEP = 100.0

struct ContentView: View {
    @State var addressBar: String = ""
    @State var currentTask: Task<(), Never>? = nil
    @State var content: String = ""
    @State var scroll = 0.0
    
    var body: some View {
        VStack {
            TextField("Address", text: $addressBar)
                .onSubmit {
                    currentTask?.cancel()
                    guard let url = URL(string: addressBar) else {
                        print("Failed to convert URL")
                        return
                    }

                    self.currentTask = Task {
                        guard
                            let (data, response) = try? await URLSession.shared.data(from: url)
                        else {
                            print("Failoed to load page")
                            return
                        }

                        guard
                            let response = response as? HTTPURLResponse,
                            response.statusCode == 200
                        else {
                            print("Failed to get OK response")
                            return
                        }

                        guard
                            let content = String(data: data, encoding: .utf8)
                        else {
                            print("Failoed decode content to UTF8 string")
                            return
                        }

                        await MainActor.run {
                            self.content = content
                            self.scroll = 0.0
                        }
                    }
                }
            Browser(content: content, scroll: scroll)
            Spacer()
        }
        .padding()
        .onKeyPress(.downArrow) {
            scroll += SCROLL_STEP
            return .handled
        }
    }
}

#Preview {
    ContentView()
}

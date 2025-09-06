//
//  ContentView.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 27.08.25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    
    @State private var settingsSheetPresented = false
    
    var body: some View {
        TabView {
            Tab {
                NavigationStack {
                    HomeView()
                }
            } label: {
                Label("Home", systemImage: "house.fill")
            }
            
            Tab {
                HomeworkView()
            } label: {
                Label("Homework", systemImage: "book.fill")
            }
            
            Tab {
                NavigationStack{
                    CalendarView()
                }
            } label: {
                Label("Calendar", systemImage: "calendar")
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .defaultAdaptableTabBarPlacement(.tabBar)
        .sheet(isPresented: $settingsSheetPresented) {
            Text("Settings")
        }
    }
}

#Preview {
    ContentView()
}

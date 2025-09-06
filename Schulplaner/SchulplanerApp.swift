//
//  SchulplanerApp.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 27.08.25.
//

import SwiftUI
import SwiftData

@main
struct SchulplanerApp: App {
//    init() {
//        deleteOldStore()
//    }
//    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Subject.self, Teacher.self, Homework.self, HomeworkImage.self, Schedule.self, Lesson.self])
    }
}

func deleteOldStore() {
    guard let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appendingPathComponent("default.store") else { return }
    try? FileManager.default.removeItem(at: url)
}

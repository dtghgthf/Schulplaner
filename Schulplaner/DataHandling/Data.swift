//
//  Data.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 28.08.25.
//

import Foundation
import SwiftUI
import SwiftData
import UIKit

// MARK: - Subject
@Model
class Subject: Hashable {
    @Attribute(.unique) var id = UUID()
    var name: String
    var abbreviation: String
    var colorHex: String?
    
    init(name: String, abbreviation: String, colorHex: String? = nil) {
        self.name = name
        self.abbreviation = abbreviation
        self.colorHex = colorHex
    }

    static func == (lhs: Subject, rhs: Subject) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Gender
enum Gender: String, Codable {
    case male
    case female
    
    var formOfAddress: String {
        switch self {
        case .male:
            "Hr. "
        case .female:
            "Fr. "
        }
    }
}

// MARK: - Teacher
@Model
class Teacher: Hashable {
    @Attribute(.unique) var id = UUID()
    var name: String
    var abbreviation: String
    var gender: Gender
    
    @Relationship var subjects: [Subject]
    
    init(id: UUID = UUID(), name: String, abbreviation: String, gender: Gender, subjects: [Subject]) {
        self.id = id
        self.name = name
        self.abbreviation = abbreviation
        self.gender = gender
        self.subjects = subjects
    }
    
    static func == (lhs: Teacher, rhs: Teacher) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Homework
@Model
class Homework: Hashable {
    @Attribute(.unique) var id: UUID
    var exercise: String
    var dueDate: Date
    var notes: String
    var isCompleted: Bool
    
    @Relationship var subject: Subject
    @Relationship(deleteRule: .cascade) var images: [HomeworkImage]
    
    init(exercise: String, dueDate: Date, notes: String, subject: Subject, isCompleted: Bool, images: [HomeworkImage] = []) {
        self.id = UUID()
        self.exercise = exercise
        self.dueDate = dueDate
        self.notes = notes
        self.subject = subject
        self.isCompleted = isCompleted
        self.images = images
    }
    
    static func == (lhs: Homework, rhs: Homework) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - HomeworkImage
@Model
class HomeworkImage: Hashable {
    @Attribute(.unique) var id: UUID
    var imageData: Data
    
    init(image: UIImage) {
        self.id = UUID()
        self.imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
    }
    
    func uiImage() -> UIImage? {
        UIImage(data: imageData)
    }
    
    static func == (lhs: HomeworkImage, rhs: HomeworkImage) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: Schedule
@Model
class Schedule {
    @Attribute(.unique) var id: UUID
    
    @Relationship(deleteRule: .cascade)
    var days: [DaySchedule]
    
    init(days: [DaySchedule] = []) {
        self.id = UUID()
        self.days = days
    }
}

// MARK: DaySchedule
@Model
class DaySchedule {
    @Attribute(.unique) var id: UUID
    
    var weekday: Int
    
    @Relationship(deleteRule: .cascade)
    var lessons: [Lesson]
    
    init(weekday: Int, lessons: [Lesson] = []) {
        self.id = UUID()
        self.weekday = weekday
        self.lessons = lessons
    }
}

// MARK: Lesson
@Model
class Lesson {
    @Attribute(.unique) var id: UUID
    
    @Relationship var subject: Subject
    @Relationship var teacher: Teacher

    var room: String
    var period: Int // Add this property to maintain chronological order
    
    init(subject: Subject, teacher: Teacher, room: String, period: Int = 0) {
        self.id = UUID()
        self.subject = subject
        self.teacher = teacher
        self.room = room
        self.period = period
    }
}

enum Weekday: String, CaseIterable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    
    var displayName: String {
        switch self {
        case .monday:
            "Monday"
        case .tuesday:
            "Tuesday"
        case .wednesday:
            "Wednesday"
        case .thursday:
            "Thursday"
        case .friday:
            "Friday"
        }
    }
    
    var abbreviation: String {
        switch self {
        case .monday:
            "Mon"
        case .tuesday:
            "Tue"
        case .wednesday:
            "Wed"
        case .thursday:
            "Thu"
        case .friday:
            "Fri"
        }
    }
    
    static func byIndex(_ index: Int) -> Weekday? {
        switch index {
        case 0: .monday
        case 1: .tuesday
        case 2: .wednesday
        case 3: .thursday
        case 4: .friday
        default: nil
        }
    }
    
    static func from(date: Date) -> Weekday? {
            let calendar = Calendar.current
            let weekdayNumber = calendar.component(.weekday, from: date)
            // In Calendar.current ist Sonntag = 1, Montag = 2, ..., Samstag = 7
            switch weekdayNumber {
            case 2: return .monday
            case 3: return .tuesday
            case 4: return .wednesday
            case 5: return .thursday
            case 6: return .friday
            default: return nil // Wochenende wird ignoriert
            }
        }
}




let lessonStartTimes: [String] = [
    "08:20", "09:10", "10:15", "11:05", "12:10",
    "13:00", "14:35", "15:25"
]

let lessonEndTimes: [String] = [
    "09:05", "09:55", "11:00", "11:50", "12:55",
    "13:45", "15:20", "16:10"
]

func map(_ value: Double, from source: ClosedRange<Double>, to target: ClosedRange<Double>) -> Double {
    guard source.upperBound != source.lowerBound else { return target.lowerBound } // prevent division by zero
    let ratio = (value - source.lowerBound) / (source.upperBound - source.lowerBound)
    return target.lowerBound + ratio * (target.upperBound - target.lowerBound)
}

// Integer version using Double internally for precision
func map(_ value: Int, from source: ClosedRange<Int>, to target: ClosedRange<Int>) -> Int {
    let mappedValue = map(Double(value), from: Double(source.lowerBound)...Double(source.upperBound),
                          to: Double(target.lowerBound)...Double(target.upperBound))
    return Int(mappedValue.rounded())
}


func timeStringToDate(_ time: String) -> Date? {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    formatter.timeZone = .current
    
    let today = Date()
    let calendar = Calendar.current
    
    if let timeDate = formatter.date(from: time) {
        return calendar.date(
            bySettingHour: Calendar.current.component(.hour, from: timeDate),
            minute: Calendar.current.component(.minute, from: timeDate),
            second: 0,
            of: today
        )
    }
    return nil
}

extension View {
    func standartFrame(
        minWidth: CGFloat = 50,
        idealWidth: CGFloat = 100,
        maxWidth: CGFloat = 150,
        minHeight: CGFloat = 70,
        idealHeight: CGFloat = 70,
        maxHeight: CGFloat = 70,
        alignment: Alignment = .center
    ) -> some View {
        self.frame(
            minWidth: minWidth,
            idealWidth: idealWidth,
            maxWidth: maxWidth,
            minHeight: minHeight,
            idealHeight: idealHeight,
            maxHeight: maxHeight,
            alignment: alignment
        )
    }
}

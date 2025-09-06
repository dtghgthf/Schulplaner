//
//  CalendarView.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 16.08.25.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @AppStorage("settings_alwaysShowTimeWhenAvailable") var alwaysShowTimeWhenAvailableStored: Bool = false
    @State var alwaysShowTimeWhenAvailable: Bool = false
    
    @AppStorage("infoIsShown") private var infoIsShownStored: Bool = false
    @State private var infoIsShown: Bool = false
    
    @State private var lessonSheetPresented = false
    @State private var settingsSheetPresented = false
    @State private var currentLesson: Lesson? = nil
    
    @State private var xOffset: CGFloat = .zero
    @State private var timeOpacity: Double = 0
    
    @State private var currentDate = Date()
    @State private var currentWeekOffset: Int = 0 // <-- week logic
    
    @Query private var schedule_list: [Schedule]
    
    private var schedule: Schedule? {
        schedule_list.first
    }
    
    private var weekStartDate: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: currentWeekOffset, to: Date()) ?? Date()
    }
    
    var body: some View {
        NavigationStack {
            if let schedule = schedule {
                VStack {
                    // Week navigation
                    HStack {
                        Button(action: { currentWeekOffset -= 1 }) {
                            Image(systemName: "chevron.left")
                        }
                        Spacer()
                        Text("Week of \(formattedWeekStart())")
                            .font(.headline)
                        Spacer()
                        Button(action: { currentWeekOffset += 1 }) {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .padding(.horizontal)
                    
                    VStack {
                        // Weekdays header
                        HStack {
                            ForEach(schedule.days.sorted(by: { $0.weekday < $1.weekday })) { day in
                                let weekdayIndex = day.weekday
                                let weekday = Weekday.byIndex(weekdayIndex)
                                
                                Text(horizontalSizeClass == .regular ? weekday?.displayName ?? "OUT OF RANGE" : weekday?.abbreviation ?? "OUT OF RANGE")
                                    .fontWeight(.bold)
                                    .standartFrame(minHeight: 30, idealHeight: 30, maxHeight: 30)
                            }
                        }
                        
                        ZStack(alignment: .topLeading) {
                            HStack(alignment: .top) {
                                ForEach(schedule.days.sorted(by: { $0.weekday < $1.weekday })) { day in
                                    VStack {
                                        ForEach(Array(day.lessons.enumerated()), id: \.element.id) { index, lesson in
                                            let previousLesson: Lesson? = index - 1 >= 0 ? day.lessons[index - 1] : nil
                                            let nextLesson: Lesson? = index + 1 < day.lessons.count ? day.lessons[index + 1] : nil
                                            
                                            // Compute start/end for lesson times
                                            let start = timeStringToDate(lessonStartTimes[index])
                                            let end = timeStringToDate(lessonEndTimes[index])
                                            
                                            // Check if this is the current lesson for this week
                                            let isCurrent: Bool = {
                                                guard let s = start, let e = end,
                                                      let today = Weekday.from(date: currentDate) else { return false }
                                                let startOfWeek = Calendar.current.startOfDay(for: weekStartDate)
                                                let endOfWeek = Calendar.current.date(byAdding: .day, value: 6, to: startOfWeek)!
                                                return (s...e).contains(currentDate) &&
                                                       (startOfWeek...endOfWeek).contains(currentDate) &&
                                                       (today == Weekday.byIndex(day.weekday))
                                            }()
                                            
                                            LessonTile(
                                                lesson: lesson,
                                                previousLesson: previousLesson,
                                                nextLesson: nextLesson,
                                                isCurrentLesson: isCurrent,
                                                infoIsShown: $infoIsShown
                                            )
                                            .onTapGesture {
                                                currentLesson = lesson
                                                lessonSheetPresented.toggle()
                                            }
                                        }
                                    }
                                }
                            }
                            
                            VStack {
                                ForEach(0..<lessonStartTimes.count, id: \.self) { index in
                                    VStack {
                                        Text(lessonStartTimes[index])
                                        Text(lessonEndTimes[index])
                                    }
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .opacity((alwaysShowTimeWhenAvailable && horizontalSizeClass == .regular) ? 1 : timeOpacity)
                                    .standartFrame(minWidth: 50, idealWidth: 50, maxWidth: 50)
                                }
                            }
                            .offset(CGSize(width: -70, height: 0))
                        }
                    }
                    .offset(CGSize(width: (alwaysShowTimeWhenAvailable && horizontalSizeClass == .regular) ? 0 : xOffset, height: 0))
                }
                .highPriorityGesture(
                    DragGesture()
                        .onChanged { value in
                            let x = value.translation.width
                            if x > 0 && x <= 75 {
                                xOffset = x
                                timeOpacity = map(x, from: 0...75, to: 0...1)
                            }
                        }
                        .onEnded { value in
                            withAnimation {
                                xOffset = .zero
                                timeOpacity = 0
                            }
                        }
                )
                .padding()
                .toolbar {
                    ToolbarItem {
                        Button {
                            infoIsShownStored.toggle()
                        } label: {
                            Label("Switch Info", systemImage: "info.circle\(infoIsShownStored == true ? ".fill" : "")")
                        }
                    }
                    ToolbarItem {
                        Button {
                            settingsSheetPresented.toggle()
                        } label: {
                            Label("Settings", systemImage: "gear")
                        }
                    }
                }
                .sheet(item: $currentLesson) { lesson in
                    LessonSheetView(lesson: lesson)
                }
                .sheet(isPresented: $settingsSheetPresented) {
                    ScheduleSettingsSheetView()
                }
            }
        }
        .onAppear {
            infoIsShown = infoIsShownStored
            
            Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
                currentDate = Date()
            }
        }
        .onChange(of: infoIsShownStored) { _, newValue in
            withAnimation {
                infoIsShown = newValue
            }
        }
        .onChange(of: alwaysShowTimeWhenAvailableStored) { _, newValue in
            withAnimation {
                alwaysShowTimeWhenAvailable = newValue
            }
        }
    }
    
    // Format the start date of the week for display
    private func formattedWeekStart() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: weekStartDate)
    }
}


struct LessonSheetView: View {
    @Environment(\.dismiss) var dismiss
    
    var lesson: Lesson
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    DataDisplay(label: "Raum", value: lesson.room)
                    DataDisplay(label: "Lehrer", value: lesson.teacher.gender.formOfAddress + lesson.teacher.name)
                }
            }
            .navigationTitle(lesson.subject.name)
            .toolbar {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

struct DataDisplay: View {
    var label: String
    var value: String
    
    var body: some View {
        HStack {
            Text("\(label):")
            Spacer()
            Text(value)
        }
    }
}

struct LessonTile: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @AppStorage("settings_doubleLessonsConnected") var doubleLessonsConnectedStored: Bool = true
    @State var doubleLessonsConnected: Bool = true
    
        
    var lesson: Lesson
    var previousLesson: Lesson?
    var nextLesson: Lesson?
    
    var isCurrentLesson: Bool = false
    
    @Binding var infoIsShown: Bool
    
    var body: some View {
        ZStack {
            ZStack {
                if lesson.subject != previousLesson?.subject || !doubleLessonsConnected {
                    VStack {
                        Text(horizontalSizeClass == .regular ? lesson.subject.name : lesson.subject.abbreviation)
                            .fontWeight(.bold)
                        if infoIsShown {
                            Text(horizontalSizeClass == .regular ? lesson.teacher.name : lesson.teacher.abbreviation)
                            Text(lesson.room)
                        }
                    }
                }
            }
            .foregroundStyle(.background)
            .standartFrame()
            .background(isCurrentLesson ? Color.green : .gray)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .background() {
                if let nextLesson {
                    if lesson.subject == nextLesson.subject && doubleLessonsConnected {
                        Rectangle()
                            .fill(.gray)
                            .frame(height: 30)
                            .offset(y: 40)
                    }
                }
            }
        }
        .onAppear {
            doubleLessonsConnected = doubleLessonsConnectedStored
        }
        .onChange(of: doubleLessonsConnectedStored) { oldValue, newValue in
            withAnimation {
                doubleLessonsConnected = newValue
            }
        }
    }
}

struct ScheduleSettingsSheetView: View {
    @Environment(\.dismiss) var dismiss
    
    @AppStorage("settings_doubleLessonsConnected") var doubleLessonsConnected: Bool = true
    @AppStorage("settings_alwaysShowTimeWhenAvailable") var alwaysShowTimeWhenAvailable: Bool = false
    
    private let device = UIDevice.current.userInterfaceIdiom
    
    var body: some View {
        NavigationStack {
            Form {
                Toggle("Doppelstunden verbunden", isOn: $doubleLessonsConnected)
                if device != .phone {
                    Toggle("Zeiten immer zeigen wenn möglich", isOn: $alwaysShowTimeWhenAvailable)
                }
            }
            .navigationTitle("Einstellungen")
            .toolbar {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

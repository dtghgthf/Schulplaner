//
//  HomeworkView.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 29.08.25.
//

import SwiftUI
import SwiftData

struct HomeworkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    @Query private var subjects: [Subject]
    @Query(sort: [SortDescriptor(\Homework.subject.name),
                  SortDescriptor(\Homework.dueDate)])
    private var homework: [Homework]
    
    @State private var path: [Homework] = []
    
    var groupedHomework: [Subject: [Homework]] {
        let filteredHomework: [Homework]
        if showChecked {
            // alle anzeigen (auch erledigte)
            filteredHomework = homework
        } else {
            // nur unerledigte
            filteredHomework = homework.filter { !$0.isCompleted }
        }
        
        let notEmptyHomework = filteredHomework.filter { !$0.exercise.isEmpty }
        return Dictionary(grouping: notEmptyHomework) { $0.subject }
    }
    
    @State private var pendingCompletion: [UUID: Bool] = [:]
    
    @AppStorage("showChecked") private var showChecked = false
    @AppStorage("showInfo") private var showInfo = false

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                List {
                    ForEach(subjects) { subject in
                        if let items = groupedHomework[subject], !items.isEmpty {
                            Section(subject.name) {
                                ForEach(items) { hw in
                                    NavigationLink(value: hw) {
                                        HStack(spacing: 10) {
                                            Toggle(isOn: Binding(
                                                get: {
                                                    pendingCompletion[hw.id] ?? hw.isCompleted
                                                },
                                                set: { newValue in
                                                    pendingCompletion[hw.id] = newValue

                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                                        if let pending = pendingCompletion[hw.id], pending == newValue {
                                                            withAnimation {
                                                                hw.isCompleted = newValue
                                                                pendingCompletion[hw.id] = nil
                                                            }
                                                        }
                                                    }
                                                }
                                            )) {
                                                Image(systemName: (pendingCompletion[hw.id] ?? hw.isCompleted)
                                                      ? "inset.filled.circle" : "circle")
                                                    .contentTransition(.symbolEffect(.replace.magic(fallback: .downUp.byLayer), options: .nonRepeating))
                                            }
                                            .toggleStyle(IconOnlyToggleStyle())
                                            .toggleStyle(.button)

                                            
                                            VStack(alignment: .leading) {
                                                Text(hw.exercise)
                                                    .fontWeight(.semibold)
                                                
                                                
                                                let calendar = Calendar.current
                                                let today = calendar.startOfDay(for: Date())
                                                let dueDay = calendar.startOfDay(for: hw.dueDate)

                                                let daysDiff = calendar.dateComponents([.day], from: today, to: dueDay).day ?? 0

                                                if daysDiff == 0 {
                                                    Text("Today")
                                                        .font(.callout)
                                                        .foregroundStyle(.red)
                                                } else if daysDiff > 0 && daysDiff <= 2 {
                                                    Text("in \(daysDiff) day\(daysDiff == 1 ? "" : "s")")
                                                        .font(.callout)
                                                        .foregroundStyle(dateColorByDate(date: hw.dueDate))
                                                } else if daysDiff < 0 {
                                                    Text("Overdue")
                                                        .font(.callout)
                                                        .foregroundStyle(.red)
                                                } else {
                                                    Text(hw.dueDate.formatted(.dateTime.day().month(.abbreviated)))
                                                        .font(.callout)
                                                        .foregroundStyle(dateColorByDate(date: hw.dueDate))
                                                }
                                            }
                                            
                                            Spacer()
                                            
                                            if hw.notes.trimmingCharacters(in: .whitespacesAndNewlines) != "" && showInfo {
                                                Image(systemName: "note.text")
                                                    .foregroundStyle(.gray)
                                            }
                                            
                                            if !hw.images.isEmpty && showInfo {
                                                Image(systemName: "photo")
                                                    .foregroundStyle(.gray)
                                            }
                                        }
                                    }
                                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                                }
                                .onDelete { indexSet in
                                    deleteHomework(indexSet, in: subject)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: 750)
                .animation(.easeInOut, value: homework)
                //            .navigationTitle("Homework")
    //            .contentMargins(.horizontal, 350)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Add Homework", systemImage: "plus", action: addHomework)
                    }
                    
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            Button("Show Checked", systemImage: showChecked ? "checklist.checked" : "checklist.unchecked") {
                                withAnimation {
                                    showChecked.toggle()
                                }
                            }
                            
                            Button("Show Info", systemImage: showInfo ? "info.circle.fill" : "info.circle") {
                                withAnimation {
                                    showInfo.toggle()
                                }
                            }
                        } label: {
                            Label("More", systemImage: "ellipsis")
                        }

                    }
                }
                .navigationDestination(for: Homework.self) { hw in
                    HomeworkDetailView(detailHomework: hw, creationView: false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                colorScheme == .light ?
                Color(UIColor.secondarySystemBackground) :
                Color.clear
            )
        }
    }
    
    func addHomework() {
        let hw = Homework(exercise: "", dueDate: .now.addingTimeInterval(60*60*24), notes: "", subject: subjects[0], isCompleted: false)
        modelContext.insert(hw)
        
        path = [hw]
    }
    
    func deleteHomework(_ indexSet: IndexSet, in subject: Subject) {
        if let items = groupedHomework[subject] {
            for index in indexSet {
                modelContext.delete(items[index])
            }
        }
    }

}


let dayInSeconds: TimeInterval = 86400

func dateColorByDate(date: Date) -> Color {
    let timeInterval = date.timeIntervalSinceNow
    
    if timeInterval <= dayInSeconds {
        return .red
    } else if timeInterval <= (dayInSeconds * 2) {
        return .yellow
    } else {
        return .gray
    }
}

struct IconOnlyToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onTapGesture {
                configuration.isOn.toggle()
            }
            .foregroundStyle(.blue)
    }
}

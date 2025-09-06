//
//  HomeView.swift
//  Schulplaner
//
//  Created by Erik Echterhoff on 28.08.25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query private var homework: [Homework]
    @Query private var subjects: [Subject]
    @Query private var teachers: [Teacher]
    
    @Query private var schedules: [Schedule]
    
    @State private var subjectsExpanded = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Hello, World!")
            Button("Insert Dummy Subjects") {
                modelContext.insert(Subject(name: "Deutsch", abbreviation: "D"))
                modelContext.insert(Subject(name: "Englisch", abbreviation: "E"))
                modelContext.insert(Subject(name: "Französisch", abbreviation: "Fr"))
                modelContext.insert(Subject(name: "Mathe", abbreviation: "M"))
                modelContext.insert(Subject(name: "Geschichte", abbreviation: "Ge"))
                modelContext.insert(Subject(name: "Erdkunde", abbreviation: "EK"))
                modelContext.insert(Subject(name: "Sport", abbreviation: "Sp"))
                modelContext.insert(Subject(name: "PPL", abbreviation: "PPL"))
                modelContext.insert(Subject(name: "Physik", abbreviation: "Ph"))
                modelContext.insert(Subject(name: "Kunst", abbreviation: "Ku"))
                modelContext.insert(Subject(name: "Musik", abbreviation: "Mu"))
                modelContext.insert(Subject(name: "Chemie", abbreviation: "Ch"))
                modelContext.insert(Subject(name: "MG", abbreviation: "MG"))
                modelContext.insert(Subject(name: "Biologie", abbreviation: "Bio"))
                modelContext.insert(Subject(name: "WiPo", abbreviation: "WiPo"))
            }

            Button("Insert Dummy Teachers") {
                modelContext.insert(Teacher(name: "Altmann", abbreviation: "Alt", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "von Altrock", abbreviation: "Ar", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Bigalke", abbreviation: "Bi", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Bönsch", abbreviation: "Bn", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Bulucu", abbreviation: "Bul", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Christoffer", abbreviation: "Cr", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Clemm", abbreviation: "Cl", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Deffke", abbreviation: "De", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Deters", abbreviation: "Det", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Dieckow", abbreviation: "Die", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Drießen", abbreviation: "Dri", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Engel", abbreviation: "En", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Erkelenz", abbreviation: "Ez", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Faßbender", abbreviation: "Fa", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Finke", abbreviation: "Fi", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Flink", abbreviation: "Fl", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Geisen", abbreviation: "Gei", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Gröting", abbreviation: "Gr", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Heesen", abbreviation: "He", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Hissel", abbreviation: "His", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Höfer", abbreviation: "Hoe", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Hoffmann", abbreviation: "Hof", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Jung", abbreviation: "Jun", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Knop", abbreviation: "Kn", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Knüpling", abbreviation: "Kg", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Koch", abbreviation: "Kh", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Köster", abbreviation: "Koe", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Krefis", abbreviation: "Ks", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Kurzweil", abbreviation: "Kur", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Labuhn", abbreviation: "Lab", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Lagodka", abbreviation: "Lg", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Lamers", abbreviation: "Lam", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Leh", abbreviation: "Leh", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Linden", abbreviation: "Li", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Lüttichau", abbreviation: "Lue", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Maetschke", abbreviation: "Mae", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Maßenberg", abbreviation: "Mg", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Montag", abbreviation: "Mm", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Müller", abbreviation: "Mr", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Pallaske", abbreviation: "Pal", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Riddermann", abbreviation: "Rid", gender: .male, subjects: []))
                modelContext.insert(Teacher(name: "Riebschläger", abbreviation: "Rs", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Riplinger", abbreviation: "Ri", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Roll", abbreviation: "Rol", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Weiden", abbreviation: "We", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Wiedemann", abbreviation: "Wie", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Walser", abbreviation: "Wa", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Wiskirchen", abbreviation: "Wis", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Schäfer", abbreviation: "Sch", gender: .female, subjects: []))
                modelContext.insert(Teacher(name: "Steinbuß", abbreviation: "Stb", gender: .female, subjects: []))
            }

            Button("Insert Dummy Schedule") {
                var days: [DaySchedule] = []
                
                // Montag bis Freitag
                let weekData: [[(String, String)]] = [
                    // Monday
                    [("Sport", "Wiedemann"), ("Sport", "Wiedemann"), ("Biologie", "Montag"), ("Biologie", "Montag"), ("Physik", "Altmann"), ("Physik", "Altmann")],
                    // Tuesday
                    [("Englisch", "Weiden"), ("Englisch", "Weiden"), ("Deutsch", "Knop"), ("Geschichte", "Riddermann"), ("PPL", "Riddermann"), ("PPL", "Riddermann")],
                    // Wednesday
                    [("Sport", "Wiedemann"), ("Mathe", "Finke"), ("Englisch", "Weiden"), ("Französisch", "Steinbuß"), ("Geschichte", "Riddermann"), ("WiPo", "Pallaske"), ("MG", "Schäfer"), ("MG", "Schäfer")],
                    // Thursday
                    [("WiPo", "Pallaske"), ("MG", "Schäfer"), ("Mathe", "Finke"), ("Mathe", "Finke"), ("Deutsch", "Knop"), ("Deutsch", "Knop")],
                    // Friday
                    [("Musik", "Heesen"), ("Musik", "Heesen"), ("Kunst", "Walser"), ("Kunst", "Walser"), ("Französisch", "Steinbuß"), ("Französisch", "Steinbuß")]
                ]
                
                for (dayIndex, lessonsData) in weekData.enumerated() {
                    var lessons: [Lesson] = []
                    
                    for (periodIndex, (subjectName, teacherName)) in lessonsData.enumerated() {
                        if let subject = subjects.first(where: { $0.name == subjectName }),
                           let teacher = teachers.first(where: { $0.name == teacherName }) {
                            lessons.append(Lesson(subject: subject, teacher: teacher, room: "B107", period: periodIndex))
                        }
                    }
                    
                    days.append(DaySchedule(weekday: dayIndex, lessons: lessons))
                }
                
                let schedule = Schedule(days: days)
                modelContext.insert(schedule)
            }

            Button("Delete Dummy Data") {
                for subject in subjects {
                    modelContext.delete(subject)
                }
                
                for teacher in teachers {
                    modelContext.delete(teacher)
                }
                
                for schedule in schedules {
                    modelContext.delete(schedule)
                }
            }
            
            DisclosureGroup("Subjects", isExpanded: $subjectsExpanded) {
                ForEach(subjects, id: \.id) { subject in
                    HStack {
                        Text(subject.name)
                        Text(subject.abbreviation)
                            .foregroundStyle(.gray)
                    }
                }
            }
            .padding()
        }
    }
}

#Preview {
    HomeView()
}

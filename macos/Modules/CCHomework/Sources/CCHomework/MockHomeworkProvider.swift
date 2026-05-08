import Foundation
import CCCore

public struct MockHomeworkProvider: HomeworkProviding {
    public init() {}

    public func pendingHomework(from: Date) async throws -> [HomeworkItem] {
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: from) ?? from
        let dayAfter = cal.date(byAdding: .day, value: 2, to: from) ?? from
        return [
            HomeworkItem(id: "hw-1",
                         subject: "Mathématiques",
                         title: "Exercices p.42",
                         details: "n° 5 à 12 — chapitre fonctions affines",
                         dueDate: tomorrow),
            HomeworkItem(id: "hw-2",
                         subject: "Anglais",
                         title: "Lecture chapitre 3",
                         details: "Préparer le résumé pour lundi",
                         dueDate: dayAfter)
        ].filter { !$0.done && $0.dueDate >= cal.startOfDay(for: from) }
        .sorted(by: { $0.dueDate < $1.dueDate })
    }
}

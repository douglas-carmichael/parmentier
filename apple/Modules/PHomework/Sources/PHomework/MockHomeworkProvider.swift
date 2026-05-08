import Foundation
import PCore

public struct MockHomeworkProvider: HomeworkProviding {
    private let language: AppLanguage

    public init(language: AppLanguage = .french) {
        self.language = language
    }

    public func pendingHomework(from: Date) async throws -> [HomeworkItem] {
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: from) ?? from
        let dayAfter = cal.date(byAdding: .day, value: 2, to: from) ?? from
        return [
            HomeworkItem(id: "hw-1",
                         subject: Bilingual(fr: "Mathématiques", en: "Mathematics")(language),
                         title: Bilingual(fr: "Exercices p.42", en: "Exercises p.42")(language),
                         details: Bilingual(fr: "n° 5 à 12 — chapitre fonctions affines",
                                            en: "# 5 to 12 — linear functions chapter")(language),
                         dueDate: tomorrow),
            HomeworkItem(id: "hw-2",
                         subject: Bilingual(fr: "Anglais", en: "English")(language),
                         title: Bilingual(fr: "Lecture chapitre 3", en: "Read chapter 3")(language),
                         details: Bilingual(fr: "Préparer le résumé pour lundi",
                                            en: "Prepare the summary for Monday")(language),
                         dueDate: dayAfter)
        ].filter { !$0.done && $0.dueDate >= cal.startOfDay(for: from) }
        .sorted(by: { $0.dueDate < $1.dueDate })
    }
}

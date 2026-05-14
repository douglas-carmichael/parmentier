import Foundation
import PCore

/// Hard-coded RSS provider for previews, offline mode, and CI builds.
public struct MockRSSProvider: RSSProviding {
    public let language: AppLanguage

    public init(language: AppLanguage = .french) {
        self.language = language
    }

    public func fetchFeed() async throws -> RSSFeed {
        let now = Date()
        let items: [RSSItem]
        let title: String

        switch language {
        case .french:
            title = "Annonces de l'école (démo)"
            items = [
                RSSItem(
                    id: "demo-1",
                    title: "Réunion parents-professeurs jeudi 18h",
                    summary: "Salle polyvalente, premier étage.",
                    publishedAt: now.addingTimeInterval(-30 * 60)
                ),
                RSSItem(
                    id: "demo-2",
                    title: "Conseil de classe ce vendredi",
                    summary: "Les bulletins du trimestre seront remis aux familles.",
                    publishedAt: now.addingTimeInterval(-3 * 60 * 60)
                ),
                RSSItem(
                    id: "demo-3",
                    title: "Sortie au musée reportée au 18 mai",
                    summary: "Pensez à signer l'autorisation parentale.",
                    publishedAt: now.addingTimeInterval(-9 * 60 * 60)
                )
            ]
        case .english:
            title = "School notices (demo)"
            items = [
                RSSItem(
                    id: "demo-1",
                    title: "Parent–teacher meeting Thursday 6 PM",
                    summary: "Multi-purpose room, first floor.",
                    publishedAt: now.addingTimeInterval(-30 * 60)
                ),
                RSSItem(
                    id: "demo-2",
                    title: "Class council this Friday",
                    summary: "Term reports will be handed out to families.",
                    publishedAt: now.addingTimeInterval(-3 * 60 * 60)
                ),
                RSSItem(
                    id: "demo-3",
                    title: "Museum trip rescheduled to May 18",
                    summary: "Please remember to sign the parental release form.",
                    publishedAt: now.addingTimeInterval(-9 * 60 * 60)
                )
            ]
        }

        return RSSFeed(title: title, items: items)
    }
}

import SwiftUI
import PCore
import PDashboardUI

struct TVSettingsView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.dismiss) private var dismiss

    @ViewBuilder
    private func reorderActions(for kind: TileKind, lang: AppLanguage) -> some View {
        if let index = env.settings.tileOrder.firstIndex(of: kind) {
            if index > 0 {
                Button {
                    env.settings.tileOrder.swapAt(index, index - 1)
                } label: {
                    Label(lang == .french ? "Monter" : "Move up", systemImage: "arrow.up")
                }
                Button {
                    var order = env.settings.tileOrder
                    order.remove(at: index)
                    order.insert(kind, at: 0)
                    env.settings.tileOrder = order
                } label: {
                    Label(lang == .french ? "Mettre en premier" : "Move to top", systemImage: "arrow.up.to.line")
                }
            }
            if index < env.settings.tileOrder.count - 1 {
                Button {
                    env.settings.tileOrder.swapAt(index, index + 1)
                } label: {
                    Label(lang == .french ? "Descendre" : "Move down", systemImage: "arrow.down")
                }
            }
        }
    }

    var body: some View {
        let lang = env.settings.language
        List {
            Section {
                Picker(selection: $env.settings.language) {
                    ForEach(AppLanguage.allCases) { l in
                        Text(l.displayName)
                            .font(.title3)
                            .tag(l)
                    }
                } label: {
                    Text(UIStrings.languagePicker(lang))
                        .font(.title3)
                }
                Toggle(isOn: $env.settings.doNotDisturb) {
                    Text(UIStrings.doNotDisturb(lang))
                        .font(.title3)
                }
                Toggle(isOn: $env.settings.showSeconds) {
                    Text(lang == .french ? "Afficher les secondes" : "Show seconds")
                        .font(.title3)
                }
            }

            Section {
                Picker(selection: $env.settings.weatherSource) {
                    ForEach(AppSettings.WeatherSource.allCases) { s in
                        Text(s.displayName)
                            .font(.title3)
                            .tag(s)
                    }
                } label: {
                    Text("Source")
                        .font(.title3)
                }
                LabeledContent {
                    Text(env.settings.locationName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                } label: {
                    Text(lang == .french ? "Lieu" : "Location")
                        .font(.title3)
                }
            } header: {
                Text(lang == .french ? "Météo" : "Weather")
                    .font(.headline)
            }

            Section {
                Picker(selection: $env.settings.calendarSource) {
                    Text("Mock").tag(AppSettings.CalendarSource.mock)
                        .font(.title3)
                    Text("Local Network").tag(AppSettings.CalendarSource.localRelay)
                        .font(.title3)
                } label: {
                    Text("Source")
                        .font(.title3)
                }
                if env.settings.calendarSource == .localRelay {
                    Text(lang == .french
                         ? "L'app Mac doit être ouverte en mode EventKit sur le même réseau."
                         : "The Mac app must be running in EventKit mode on the same network.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text(lang == .french ? "Calendrier" : "Calendar")
                    .font(.headline)
            }

            Section {
                Picker(selection: $env.settings.homeworkSource) {
                    ForEach(AppSettings.HomeworkSource.allCases) { s in
                        Text(s.displayName)
                            .font(.title3)
                            .tag(s)
                    }
                } label: {
                    Text("Source")
                        .font(.title3)
                }
            } header: {
                Text(lang == .french ? "Devoirs" : "Homework")
                    .font(.headline)
            }

            Section {
                if env.settings.videoFeeds.isEmpty {
                    Text(lang == .french
                         ? "Flux de démo BipBop. Configurez vos propres URLs HLS depuis l'app Mac."
                         : "BipBop demo feed. Configure your own HLS URLs from the Mac app.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(env.settings.videoFeeds) { feed in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 14) {
                                Image(systemName: feed.url == nil ? "exclamationmark.triangle" : "play.rectangle")
                                    .foregroundStyle(feed.url == nil ? .red : .secondary)
                                    .frame(width: 32)
                                Text(feed.label.isEmpty ? "—" : feed.label)
                                    .font(.title3)
                            }
                            Text(feed.streamURL)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                }
            } header: {
                Text(lang == .french ? "Flux vidéo" : "Video feeds")
                    .font(.headline)
            }

            Section {
                Picker(selection: $env.settings.rssSource) {
                    ForEach(AppSettings.RSSSource.allCases) { s in
                        Text(s.displayName)
                            .font(.title3)
                            .tag(s)
                    }
                } label: {
                    Text("Source")
                        .font(.title3)
                }
                if env.settings.rssSource == .live {
                    LabeledContent {
                        Text(env.settings.rssFeedURL.isEmpty
                             ? (lang == .french ? "Configurer depuis le Mac" : "Configure from Mac")
                             : env.settings.rssFeedURL)
                            .font(.system(.callout, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    } label: {
                        Text("URL")
                            .font(.title3)
                    }
                }
            } header: {
                Text(lang == .french ? "RSS" : "RSS")
                    .font(.headline)
            }

            Section {
                ForEach(TileKind.allCases) { kind in
                    Toggle(isOn: Binding(
                        get: { env.settings.tileOrder.contains(kind) },
                        set: { isOn in
                            if isOn, !env.settings.tileOrder.contains(kind) {
                                env.settings.tileOrder.append(kind)
                            } else if !isOn {
                                env.settings.tileOrder.removeAll { $0 == kind }
                            }
                        }
                    )) {
                        HStack(spacing: 14) {
                            Image(systemName: kind.icon)
                                .font(.body)
                                .frame(width: 32)
                            Text(kind.displayName(lang))
                                .font(.title3)
                        }
                    }
                    .contextMenu { reorderActions(for: kind, lang: lang) }
                }
                Button(lang == .french ? "Réinitialiser la disposition" : "Reset layout") {
                    env.settings.tileOrder = TileKind.defaultOrder
                }
                .disabled(env.settings.tileOrder == TileKind.defaultOrder)
            } header: {
                Text(lang == .french ? "Tuiles visibles" : "Visible tiles")
                    .font(.headline)
            } footer: {
                Text(lang == .french
                     ? "Maintenez une tuile activée pour la réorganiser."
                     : "Long-press an enabled tile to reorder it.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

import SwiftUI
import PCore
import PDashboardUI

struct TVSettingsView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.dismiss) private var dismiss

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
                ForEach(Array(env.settings.tileOrder.enumerated()), id: \.element) { index, kind in
                    Button {
                        guard index > 0 else { return }
                        withAnimation { env.settings.tileOrder.swapAt(index, index - 1) }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: kind.icon)
                                .font(.body)
                                .frame(width: 32)
                            Text(kind.displayName(lang))
                                .font(.title3)
                            Spacer()
                            if index > 0 {
                                Image(systemName: "arrow.up")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(index == 0)
                }
                Button(lang == .french ? "Réinitialiser la disposition" : "Reset layout") {
                    env.settings.tileOrder = TileKind.defaultOrder
                }
                .disabled(env.settings.tileOrder == TileKind.defaultOrder)
            } header: {
                Text(lang == .french ? "Disposition des tuiles" : "Tile layout")
                    .font(.headline)
            }
        }
    }
}

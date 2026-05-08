import SwiftUI
import AppKit
import PCore
import PDashboardUI

struct SettingsView: View {
    @EnvironmentObject var env: AppEnvironment

    private var lang: AppLanguage { env.settings.language }

    var body: some View {
        TabView {
            GeneralTab(settings: $env.settings, lang: lang)
                .tabItem { Label(lang == .french ? "Général" : "General", systemImage: "gearshape") }

            WeatherTab(settings: $env.settings, lang: lang)
                .tabItem { Label(UIStrings.weather(lang), systemImage: "cloud.sun") }

            CalendarTab(settings: $env.settings, lang: lang)
                .tabItem { Label(lang == .french ? "Calendrier" : "Calendar", systemImage: "calendar") }

            HomeworkTab(settings: $env.settings, lang: lang)
                .tabItem { Label(UIStrings.homework(lang), systemImage: "book") }
        }
        .frame(width: 400)
        .background(WindowShadowRemover())
    }
}

private struct WindowShadowRemover: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            view.window?.hasShadow = false
        }
        return view
    }
    func updateNSView(_ nsView: NSView, context: Context) {
        nsView.window?.hasShadow = false
    }
}

// MARK: - General

private struct GeneralTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        Form {
            Picker(UIStrings.languagePicker(lang), selection: $settings.language) {
                ForEach(AppLanguage.allCases) { l in
                    Text(l.displayName).tag(l)
                }
            }
            .pickerStyle(.segmented)

            Toggle(UIStrings.doNotDisturb(lang), isOn: $settings.doNotDisturb)
            Toggle(lang == .french ? "Afficher les secondes" : "Show seconds", isOn: $settings.showSeconds)

            Divider()

            HStack {
                Text(lang == .french ? "Disposition des tuiles" : "Tile layout")
                Spacer()
                Button(lang == .french ? "Réinitialiser" : "Reset") {
                    settings.tileOrder = TileKind.defaultOrder
                }
                .disabled(settings.tileOrder == TileKind.defaultOrder)
            }
            Text(lang == .french
                 ? "Glissez les tuiles sur le tableau de bord pour les réorganiser."
                 : "Drag tiles on the dashboard to rearrange them.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

// MARK: - Weather

private struct WeatherTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        Form {
            Picker("Source", selection: $settings.weatherSource) {
                ForEach(AppSettings.WeatherSource.allCases) { s in
                    Text(s.displayName).tag(s)
                }
            }

            TextField(lang == .french ? "Lieu" : "Location", text: $settings.locationName)
            TextField("Latitude", value: $settings.latitude, format: .number)
            TextField("Longitude", value: $settings.longitude, format: .number)
        }
        .padding()
    }
}

// MARK: - Calendar

private struct CalendarTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        Form {
            Picker("Source", selection: $settings.calendarSource) {
                ForEach(AppSettings.CalendarSource.allCases) { s in
                    Text(s.displayName).tag(s)
                }
            }
        }
        .padding()
    }
}

// MARK: - Homework

private struct HomeworkTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        Form {
            Picker("Source", selection: $settings.homeworkSource) {
                ForEach(AppSettings.HomeworkSource.allCases) { s in
                    Text(s.displayName).tag(s)
                }
            }

            if settings.homeworkSource == .ecoleDirecte {
                TextField(lang == .french ? "Identifiant" : "Username",
                          text: $settings.ecoleDirecteUsername)
                SecureField(lang == .french ? "Mot de passe" : "Password",
                            text: $settings.ecoleDirectePasswordRef)
                Text(lang == .french
                     ? "L'intégration Ecole Directe est en cours — utiliser le mode mock pour le moment."
                     : "Ecole Directe integration is in progress — use mock mode for now.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

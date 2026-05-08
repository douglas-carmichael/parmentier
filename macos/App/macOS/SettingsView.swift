import SwiftUI
import CCCore
import CCDashboardUI

struct SettingsView: View {
    @EnvironmentObject var env: AppEnvironment

    var body: some View {
        let lang = env.settings.language
        Form {
            Section(UIStrings.languagePicker(lang)) {
                Picker(UIStrings.languagePicker(lang), selection: $env.settings.language) {
                    ForEach(AppLanguage.allCases) { l in
                        Text(l.displayName).tag(l)
                    }
                }
                .pickerStyle(.segmented)
                Toggle(UIStrings.doNotDisturb(lang), isOn: $env.settings.doNotDisturb)
            }

            Section("Météo / Weather") {
                Picker("Source", selection: $env.settings.weatherSource) {
                    ForEach(AppSettings.WeatherSource.allCases) { s in
                        Text(s.displayName).tag(s)
                    }
                }
                TextField(lang == .french ? "Lieu" : "Location", text: $env.settings.locationName)
                HStack {
                    TextField("Latitude", value: $env.settings.latitude, format: .number)
                    TextField("Longitude", value: $env.settings.longitude, format: .number)
                }
            }

            Section(lang == .french ? "Calendrier" : "Calendar") {
                Picker("Source", selection: $env.settings.calendarSource) {
                    ForEach(AppSettings.CalendarSource.allCases) { s in
                        Text(s.displayName).tag(s)
                    }
                }
            }

            Section(lang == .french ? "Devoirs" : "Homework") {
                Picker("Source", selection: $env.settings.homeworkSource) {
                    ForEach(AppSettings.HomeworkSource.allCases) { s in
                        Text(s.displayName).tag(s)
                    }
                }
                if env.settings.homeworkSource == .ecoleDirecte {
                    TextField(lang == .french ? "Identifiant" : "Username",
                              text: $env.settings.ecoleDirecteUsername)
                    SecureField(lang == .french ? "Mot de passe" : "Password",
                                text: $env.settings.ecoleDirectePasswordRef)
                    Text(lang == .french
                         ? "L'intégration Ecole Directe est en cours — utiliser le mode mock pour le moment."
                         : "Ecole Directe integration is in progress — use mock mode for now.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(minWidth: 480, minHeight: 520)
    }
}

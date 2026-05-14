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

            VideoTab(settings: $env.settings, lang: lang)
                .tabItem { Label(lang == .french ? "Vidéo" : "Video", systemImage: "play.rectangle") }

            RSSTab(settings: $env.settings, lang: lang)
                .tabItem { Label(lang == .french ? "RSS" : "RSS", systemImage: "newspaper") }
        }
        .frame(width: 460)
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
                Text(lang == .french ? "Tuiles visibles" : "Visible tiles")
                Spacer()
                Button(lang == .french ? "Réinitialiser" : "Reset") {
                    settings.tileOrder = TileKind.defaultOrder
                }
                .disabled(settings.tileOrder == TileKind.defaultOrder)
            }
            ForEach(TileKind.allCases) { kind in
                Toggle(isOn: Binding(
                    get: { settings.tileOrder.contains(kind) },
                    set: { isOn in
                        if isOn, !settings.tileOrder.contains(kind) {
                            settings.tileOrder.append(kind)
                        } else if !isOn {
                            settings.tileOrder.removeAll { $0 == kind }
                        }
                    }
                )) {
                    Label(kind.displayName(lang), systemImage: kind.icon)
                }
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

// MARK: - Video

private struct VideoTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(lang == .french ? "Flux HLS" : "HLS feeds")
                    .font(.headline)
                Spacer()
                Button {
                    settings.videoFeeds.append(
                        VideoFeed(
                            label: lang == .french ? "Nouveau flux" : "New feed",
                            streamURL: "https://"
                        )
                    )
                } label: {
                    Label(lang == .french ? "Ajouter" : "Add", systemImage: "plus")
                }
            }

            if settings.videoFeeds.isEmpty {
                Text(lang == .french
                     ? "Aucun flux configuré. Le flux de démonstration BipBop est utilisé."
                     : "No feeds configured. The BipBop demo feed is used.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach($settings.videoFeeds) { $feed in
                        VideoFeedRow(feed: $feed, lang: lang) {
                            settings.videoFeeds.removeAll { $0.id == feed.id }
                        }
                    }
                }
            }

            Text(lang == .french
                 ? "Coller une URL .m3u8. Les caméras compatibles HLS et flux YouTube/Vimeo Live fonctionnent directement ; le RTSP nécessite un pont (Frigate, MediaMTX)."
                 : "Paste an .m3u8 URL. HLS-compatible cameras and YouTube/Vimeo Live streams work directly; RTSP needs a bridge (Frigate, MediaMTX).")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

private struct VideoFeedRow: View {
    @Binding var feed: VideoFeed
    let lang: AppLanguage
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                TextField(lang == .french ? "Nom" : "Label", text: $feed.label)
                    .textFieldStyle(.roundedBorder)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }
            TextField("URL (.m3u8)", text: $feed.streamURL)
                .textFieldStyle(.roundedBorder)
                .font(.system(.callout, design: .monospaced))
            HStack {
                Picker(lang == .french ? "Catégorie" : "Category", selection: $feed.category) {
                    ForEach(VideoFeed.Category.allCases, id: \.self) { cat in
                        Text(categoryName(cat)).tag(cat)
                    }
                }
                .pickerStyle(.menu)
                Spacer()
                Toggle(lang == .french ? "Muet" : "Muted", isOn: $feed.prefersMuted)
            }
            if feed.url == nil && !feed.streamURL.isEmpty {
                Text(lang == .french ? "URL invalide" : "Invalid URL")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.secondary.opacity(0.08))
        )
    }

    private func categoryName(_ c: VideoFeed.Category) -> String {
        switch c {
        case .camera:  return lang == .french ? "Caméra" : "Camera"
        case .news:    return lang == .french ? "Actualités" : "News"
        case .school:  return lang == .french ? "École" : "School"
        case .ambient: return lang == .french ? "Ambiance" : "Ambient"
        }
    }
}

// MARK: - RSS

private struct RSSTab: View {
    @Binding var settings: AppSettings
    let lang: AppLanguage

    var body: some View {
        Form {
            Picker("Source", selection: $settings.rssSource) {
                ForEach(AppSettings.RSSSource.allCases) { s in
                    Text(s.displayName).tag(s)
                }
            }
            if settings.rssSource == .live {
                TextField("URL", text: $settings.rssFeedURL,
                          prompt: Text(lang == .french
                                       ? "Collez l'URL d'un flux RSS"
                                       : "Paste an RSS feed URL"))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.callout, design: .monospaced))
                if !settings.rssFeedURL.isEmpty,
                   URL(string: settings.rssFeedURL) == nil {
                    Text(lang == .french ? "URL invalide" : "Invalid URL")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                Text(lang == .french
                     ? "Aucun flux par défaut n'est fourni : entrez celui de votre choix."
                     : "No default feed is bundled — enter one of your choosing.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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

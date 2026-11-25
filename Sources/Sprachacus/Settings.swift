import Foundation

enum RefinerChoice: String, CaseIterable {
    case auto
    case appleIntelligence
    case claudeCLI
    case off

    var title: String {
        switch self {
        case .auto: return "Automatisch (Apple Intelligence → Claude)"
        case .appleIntelligence: return "Apple Intelligence (lokal)"
        case .claudeCLI: return "Claude CLI (Haiku)"
        case .off: return "Aus (Rohtext einfügen)"
        }
    }
}

final class Settings {
    static let shared = Settings()
    private let defaults = UserDefaults.standard

    var refiner: RefinerChoice {
        get { RefinerChoice(rawValue: defaults.string(forKey: "refiner") ?? "") ?? .auto }
        set { defaults.set(newValue.rawValue, forKey: "refiner") }
    }

    var localeIdentifier: String {
        get { defaults.string(forKey: "locale") ?? "de-DE" }
        set { defaults.set(newValue, forKey: "locale") }
    }

    var claudePath: String? {
        get { defaults.string(forKey: "claudePath") }
        set { defaults.set(newValue, forKey: "claudePath") }
    }

    /// Kurze, saubere Diktate ohne KI-Korrektur einfügen.
    ///
    /// Apples Erkennung liefert bereits Satzzeichen und Großschreibung; bei
    /// kurzen Sätzen ohne Füllwörter gibt das Modell oft denselben Text
    /// zurück — kostet aber gemessen rund 0,7 Sekunden. Standardmäßig aus,
    /// weil es Qualität gegen Tempo tauscht.
    var skipRefinementForShortText: Bool {
        get { defaults.bool(forKey: "skipRefinementForShortText") }
        set { defaults.set(newValue, forKey: "skipRefinementForShortText") }
    }

    /// Bis zu dieser Länge gilt ein Diktat als „kurz".
    static let shortTextLimit = 150

    /// Wurde das Einrichtungsfenster schon einmal gezeigt? Es kommt beim
    /// ersten Start von selbst und danach nur noch auf Wunsch.
    var setupSeen: Bool {
        get { defaults.bool(forKey: "setupSeen") }
        set { defaults.set(newValue, forKey: "setupSeen") }
    }

    /// Autostart bei Anmeldung — standardmäßig an.
    var launchAtLogin: Bool {
        get { defaults.object(forKey: "launchAtLogin") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "launchAtLogin") }
    }

    var windowCloseAction: WindowCloseAction {
        get { WindowCloseAction(rawValue: defaults.string(forKey: "windowCloseAction") ?? "") ?? .ask }
        set { defaults.set(newValue.rawValue, forKey: "windowCloseAction") }
    }

    /// Name, in dessen Auftrag die KI schreibt (Assist) und der im Meeting-Transkript
    /// als „Ich" gilt. Leer = die Prompts kommen ohne Namen aus.
    var userName: String {
        get { (defaults.string(forKey: "userName") ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
        set { defaults.set(newValue, forKey: "userName") }
    }

    /// Wunschreihenfolge der Mikrofone, beste zuerst (UIDs).
    ///
    /// Sprachacus nimmt das erste Gerät dieser Liste, das angeschlossen ist
    /// **und wirklich Ton liefert**. Beides ist nötig: Gemessen liefern sowohl
    /// das eingebaute Mikrofon bei geschlossenem Deckel als auch die AirPods
    /// Max digitale Stille, obwohl Core Audio sie als völlig normale Geräte
    /// meldet — angeschlossen, nicht stumm, Eingangspegel 1,0.
    var inputDevicePriority: [String] {
        get {
            if let list = defaults.array(forKey: "inputDevicePriority") as? [String] {
                return list.filter { !$0.isEmpty }
            }
            // Übernahme der alten Einstellung „ein festes Gerät".
            if let single = inputDeviceUID { return [single] }
            return []
        }
        set { defaults.set(newValue.filter { !$0.isEmpty }, forKey: "inputDevicePriority") }
    }

    /// Zuletzt gesehene Namen zu den UIDs — damit ein abgezogenes Gerät in der
    /// Liste nicht als Zeichensalat steht.
    var rememberedDeviceNames: [String: String] {
        get { (defaults.dictionary(forKey: "deviceNames") as? [String: String]) ?? [:] }
        set { defaults.set(newValue, forKey: "deviceNames") }
    }

    func rememberName(_ name: String, forUID uid: String) {
        var names = rememberedDeviceNames
        guard names[uid] != name else { return }
        names[uid] = name
        rememberedDeviceNames = names
    }

    /// Setzt ein Gerät an die erste Stelle der Wunschreihenfolge.
    func preferInputDevice(_ uid: String) {
        var list = inputDevicePriority.filter { $0 != uid }
        list.insert(uid, at: 0)
        inputDevicePriority = list
    }

    /// UID des Mikrofons für Diktat und Meetings. Leer = Systemstandard.
    /// Bewusst die UID und nicht die numerische ID: Letztere ändert sich beim
    /// Neuanstecken des Geräts.
    var inputDeviceUID: String? {
        get {
            let value = defaults.string(forKey: "inputDeviceUID") ?? ""
            return value.isEmpty ? nil : value
        }
        set { defaults.set(newValue ?? "", forKey: "inputDeviceUID") }
    }

    /// Eigene Begriffe, die die Spracherkennung bevorzugt erkennen soll —
    /// Namen, Kürzel, Standnummern („K2“), Produktbezeichnungen. Genau solche
    /// Wörter sind für ein allgemeines Sprachmodell die schwersten: Sie stehen
    /// in keinem Wörterbuch und gehen im schnellen Sprechen unter.
    var vocabulary: String {
        get { defaults.string(forKey: "vocabulary") ?? "" }
        set { defaults.set(newValue, forKey: "vocabulary") }
    }

    /// Das Vokabular als Liste. Trennt an Zeilenumbrüchen, Kommas und
    /// Semikola, damit es egal ist, wie man es hinschreibt.
    var vocabularyTerms: [String] { Self.parseVocabulary(vocabulary) }

    /// Zerlegt die Eingabe in Begriffe. Als Trenner gelten Zeilenumbruch,
    /// Komma und Semikolon — damit es egal ist, wie man es hinschreibt.
    static func parseVocabulary(_ text: String) -> [String] {
        var seen = Set<String>()
        return text
            .components(separatedBy: CharacterSet(charactersIn: "\n,;"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(maximumVocabularyTerms)
            .map { $0 }
    }

    /// Obergrenze — eine sehr lange Liste verwässert die Gewichtung, statt zu helfen.
    static let maximumVocabularyTerms = 100

    /// Sprechertrennung nach dem Meeting („Sprecher 1/2/3“ statt nur „Andere“).
    var speakerDiarization: Bool {
        get { defaults.object(forKey: "speakerDiarization") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "speakerDiarization") }
    }

    /// Mitschnitt der Gegenseite nach der Auswertung behalten. Aus, weil eine
    /// Stunde rund 55 MB belegt; an, wenn man später neu zuordnen will.
    var keepMeetingAudio: Bool {
        get { defaults.bool(forKey: "keepMeetingAudio") }
        set { defaults.set(newValue, forKey: "keepMeetingAudio") }
    }


    var assistProvider: AssistProviderChoice {
        get { AssistProviderChoice(rawValue: defaults.string(forKey: "assistProvider") ?? "") ?? .auto }
        set { defaults.set(newValue.rawValue, forKey: "assistProvider") }
    }

    /// Letzter Fehlschlag der Claude CLI, oder nil, wenn sie zuletzt lief.
    var lastCLIError: String? {
        get { Self.nonEmpty(defaults.string(forKey: "lastCLIError")) }
        set { defaults.set(newValue, forKey: "lastCLIError") }
    }

    /// Einmal bestätigter Hinweis zur Rechtslage bei Meeting-Aufzeichnungen.
    var meetingLegalNoticeAccepted: Bool {
        get { defaults.bool(forKey: "meetingLegalNoticeAccepted") }
        set { defaults.set(newValue, forKey: "meetingLegalNoticeAccepted") }
    }

    // MARK: - Custom prompts (empty/unset = built-in default)

    static func promptKey(for languageCode: String) -> String {
        languageCode.hasPrefix("de") ? "customPrompt.de" : "customPrompt.en"
    }

    static func assistPromptKey(for languageCode: String) -> String {
        languageCode.hasPrefix("de") ? "assistPrompt.de" : "assistPrompt.en"
    }

    /// Returns the user's custom prompt for the language, or nil to use the default.
    func customPrompt(for languageCode: String) -> String? {
        Self.nonEmpty(defaults.string(forKey: Self.promptKey(for: languageCode)))
    }

    func customAssistPrompt(for languageCode: String) -> String? {
        Self.nonEmpty(defaults.string(forKey: Self.assistPromptKey(for: languageCode)))
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return value
    }
}

/// Welche KI den Assist-Text verfasst.
///
/// Standard ist bewusst die Claude CLI: Das lokale Apple-Intelligence-Modell
/// befolgt nachweislich Anweisungen, die im eingefügten Fremdtext stehen
/// (Prompt Injection), und formuliert bei Antworten deutlich schwächer.
enum AssistProviderChoice: String, CaseIterable {
    case auto
    case claudeCLI
    case appleIntelligence

    var title: String {
        switch self {
        case .auto: return "Automatisch (Claude CLI → Apple Intelligence)"
        case .claudeCLI: return "Nur Claude CLI (empfohlen)"
        case .appleIntelligence: return "Nur Apple Intelligence (lokal, unsicherer)"
        }
    }
}

/// Was beim Schließen des Hauptfensters passiert.
enum WindowCloseAction: String, CaseIterable {
    case ask
    case background
    case quit

    var title: String {
        switch self {
        case .ask: return "Nachfragen"
        case .background: return "Im Hintergrund weiterlaufen"
        case .quit: return "App komplett beenden"
        }
    }
}

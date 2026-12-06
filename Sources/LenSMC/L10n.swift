import Foundation

enum LenLanguage: String, CaseIterable, Identifiable {
    case cs = "cs"
    case en = "en"
    case sk = "sk"
    case de = "de"
    case es = "es"
    case it = "it"

    var id: String { rawValue }
    var shortCode: String { rawValue.uppercased() }

    var displayName: String {
        switch self {
        case .cs: return "Čeština"
        case .en: return "English"
        case .sk: return "Slovenčina"
        case .de: return "Deutsch"
        case .es: return "Español"
        case .it: return "Italiano"
        }
    }

    static var defaultForSystem: LenLanguage {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
        if preferred.hasPrefix("cs") { return .cs }
        if preferred.hasPrefix("sk") { return .sk }
        if preferred.hasPrefix("de") { return .de }
        if preferred.hasPrefix("es") { return .es }
        if preferred.hasPrefix("it") { return .it }
        return .en
    }
}

struct LenL10n {
    let lang: LenLanguage

    private func pick(cs: String, en: String, sk: String, de: String, es: String, it: String) -> String {
        switch lang {
        case .cs: return cs
        case .en: return en
        case .sk: return sk
        case .de: return de
        case .es: return es
        case .it: return it
        }
    }

    // Navigation Tabs (Top Pill Bar)
    var tabDashboard: String { pick(cs: "Přehled", en: "Dashboard", sk: "Prehľad", de: "Übersicht", es: "Panel", it: "Panoramica") }
    var tabPower: String { pick(cs: "Napájení", en: "Power & Battery", sk: "Napájanie", de: "Energie", es: "Energía", it: "Energia") }
    var tabControls: String { pick(cs: "Ovládání", en: "Controls", sk: "Ovládanie", de: "Steuerung", es: "Controles", it: "Controlli") }
    var tabSystem: String { pick(cs: "Systém", en: "System", sk: "Systém", de: "System", es: "Sistema", it: "Sistema") }

    // Driver & Status
    var kextConnected: String { pick(cs: "Ovladač aktivní", en: "Driver Active", sk: "Ovládač aktívny", de: "Treiber aktiv", es: "Driver activo", it: "Driver attivo") }
    var kextDisconnected: String { pick(cs: "Kext nenalezen", en: "Kext Offline", sk: "Kext nenájdený", de: "Kext offline", es: "Kext sin conexión", it: "Kext offline") }
    var openStudio: String { pick(cs: "Otevřít LenSMC", en: "Open LenSMC", sk: "Otvoriť LenSMC", de: "LenSMC öffnen", es: "Abrir LenSMC", it: "Apri LenSMC") }
    var quitApp: String { pick(cs: "Ukončit", en: "Quit", sk: "Ukončiť", de: "Beenden", es: "Salir", it: "Esci") }
    var refreshNow: String { pick(cs: "Obnovit", en: "Refresh", sk: "Obnoviť", de: "Aktualisieren", es: "Actualizar", it: "Aggiorna") }

    // Common States
    var onLabel: String { pick(cs: "Zapnuto", en: "On", sk: "Zapnuté", de: "Ein", es: "Activado", it: "Attivo") }
    var offLabel: String { pick(cs: "Vypnuto", en: "Off", sk: "Vypnuté", de: "Aus", es: "Desactivado", it: "Spento") }
    var lowLabel: String { pick(cs: "Mírné", en: "Low", sk: "Mierne", de: "Niedrig", es: "Bajo", it: "Basso") }
    var highLabel: String { pick(cs: "Max", en: "Max", sk: "Max", de: "Max", es: "Máx", it: "Max") }
    var unavailable: String { pick(cs: "Nedostupné", en: "Unavailable", sk: "Nedostupné", de: "Nicht verfügbar", es: "No disponible", it: "Non disponibile") }
    var readyLabel: String { pick(cs: "Připraveno", en: "Ready", sk: "Pripravené", de: "Bereit", es: "Listo", it: "Pronto") }

    // Thermal / DYTC Modes
    var thermalProfile: String { pick(cs: "Tepelný režim", en: "Thermal Profile", sk: "Tepelný režim", de: "Wärmeprofil", es: "Perfil térmico", it: "Profilo termico") }
    var thermalSubtitle: String { pick(cs: "Řízení výkonu a chlazení přes Lenovo DYTC (Fn+Q)", en: "Performance & cooling managed via Lenovo DYTC (Fn+Q)", sk: "Riadenie výkonu a chladenia cez Lenovo DYTC (Fn+Q)", de: "Leistung & Kühlung über Lenovo DYTC (Fn+Q)", es: "Rendimiento y refrigeración vía Lenovo DYTC (Fn+Q)", it: "Prestazioni e raffreddamento tramite Lenovo DYTC (Fn+Q)") }
    var modeQuiet: String { pick(cs: "Tichý", en: "Quiet", sk: "Tichý", de: "Leise", es: "Silencioso", it: "Silenzioso") }
    var modeBalanced: String { pick(cs: "Vyvážený", en: "Balanced", sk: "Vyvážený", de: "Ausgewogen", es: "Equilibrado", it: "Bilanciato") }
    var modePerformance: String { pick(cs: "Výkonný", en: "Performance", sk: "Výkonný", de: "Leistung", es: "Rendimiento", it: "Prestazioni") }
    var fnQHint: String { pick(cs: "Přepínej kdykoli klávesou Fn + Q", en: "Switch anytime with Fn + Q", sk: "Prepínaj kedykoľvek klávesom Fn + Q", de: "Jederzeit mit Fn + Q wechseln", es: "Cambia en cualquier momento con Fn + Q", it: "Cambia in qualsiasi momento con Fn + Q") }

    // Sensors
    var sensorsTitle: String { pick(cs: "Teploty a senzory", en: "Thermals & Sensors", sk: "Teploty a senzory", de: "Temperaturen & Sensoren", es: "Temperaturas y sensores", it: "Temperature e sensori") }
    var cpuTemp: String { pick(cs: "Procesor (CPU)", en: "Processor (CPU)", sk: "Procesor (CPU)", de: "Prozessor (CPU)", es: "Procesador (CPU)", it: "Processore (CPU)") }
    var batteryTemp: String { pick(cs: "Baterie", en: "Battery", sk: "Batéria", de: "Akku", es: "Batería", it: "Batteria") }
    var gpuTemp: String { pick(cs: "Grafika (GPU)", en: "Graphics (GPU)", sk: "Grafika (GPU)", de: "Grafik (GPU)", es: "Gráficos (GPU)", it: "Grafica (GPU)") }
    var fanSpeed: String { pick(cs: "Ventilátor", en: "Fan Speed", sk: "Ventilátor", de: "Lüfter", es: "Ventilador", it: "Ventola") }
    var ecManaged: String { pick(cs: "Řízeno EC", en: "EC Auto", sk: "Riadené EC", de: "EC Auto", es: "EC Auto", it: "EC Auto") }

    // Battery & Charging
    var batteryTitle: String { pick(cs: "Baterie a nabíjení", en: "Battery & Charging", sk: "Batéria a nabíjanie", de: "Akku & Laden", es: "Batería y carga", it: "Batteria e ricarica") }
    var conservationTitle: String { pick(cs: "Šetrný režim baterie", en: "Battery Conservation", sk: "Šetrný režim batérie", de: "Akkuschonmodus", es: "Modo conservación", it: "Conservazione batteria") }
    var conservationDesc: String { pick(cs: "Omezí nabíjení kolem 60 % pro delší životnost baterie při napájení ze sítě", en: "Limits charge around 60% to preserve battery lifespan while plugged in", sk: "Obmedzí nabíjanie okolo 60 % pre dlhšiu životnosť batérie zo siete", de: "Begrenzt das Laden auf ~60 % für längere Akkulebensdauer am Netzteil", es: "Limita la carga al ~60 % para cuidar la batería conectado a corriente", it: "Limita la carica al ~60 % per preservare la batteria collegato alla rete") }
    var rapidChargeTitle: String { pick(cs: "Rychlé nabíjení", en: "Rapid Charge", sk: "Rýchle nabíjanie", de: "Schnellladen", es: "Carga rápida", it: "Ricarica rapida") }
    var rapidChargeDesc: String { pick(cs: "Zvýší nabíjecí proud pro rychlejší dobití (vypne šetrný režim)", en: "Boosts charging rate for faster top-ups (disables conservation mode)", sk: "Zvýši nabíjací prúd pre rýchlejšie dobitie (vypne šetrný režim)", de: "Erhöht den Ladestrom für schnelleres Laden (deaktiviert Schonmodus)", es: "Aumenta la velocidad de carga (desactiva el modo conservación)", it: "Aumenta la velocità di ricarica (disattiva conservazione)") }
    var batteryHealth: String { pick(cs: "Kondice", en: "Health", sk: "Kondícia", de: "Zustand", es: "Salud", it: "Salute") }
    var batteryCycles: String { pick(cs: "Cykly", en: "Cycles", sk: "Cykly", de: "Zyklen", es: "Ciclos", it: "Cicli") }
    var batteryPower: String { pick(cs: "Příkon", en: "Power", sk: "Príkon", de: "Leistung", es: "Potencia", it: "Potenza") }
    var batteryVoltage: String { pick(cs: "Napětí", en: "Voltage", sk: "Napätie", de: "Spannung", es: "Voltaje", it: "Tensione") }
    var batteryCapacity: String { pick(cs: "Kapacita", en: "Capacity", sk: "Kapacita", de: "Kapazität", es: "Capacidad", it: "Capacità") }
    var batteryAdapter: String { pick(cs: "Adaptér", en: "Adapter", sk: "Adaptér", de: "Netzteil", es: "Adaptador", it: "Alimentatore") }
    var stateCharging: String { pick(cs: "Nabíjí se", en: "Charging", sk: "Nabíja sa", de: "Lädt", es: "Cargando", it: "In carica") }
    var stateDischarging: String { pick(cs: "Na baterii", en: "On Battery", sk: "Na batérii", de: "Akkubetrieb", es: "Con batería", it: "A batteria") }
    var stateFull: String { pick(cs: "Plně nabito", en: "Fully Charged", sk: "Plne nabité", de: "Voll geladen", es: "Carga completa", it: "Carica completa") }
    var statePluggedNotCharging: String { pick(cs: "Napájeno · Nenabíjí se", en: "Plugged In · Holding", sk: "Napájané · Nenabíja sa", de: "Netzteil · Hält Stand", es: "Conectado · En espera", it: "Collegato · In pausa") }

    // Hardware Controls
    var keyboardBacklight: String { pick(cs: "Podsvícení klávesnice", en: "Keyboard Backlight", sk: "Podsvietenie klávesnice", de: "Tastaturbeleuchtung", es: "Retroiluminación del teclado", it: "Retroilluminazione tastiera") }
    var keyboardBacklightDesc: String { pick(cs: "Ovládání úrovně podsvícení (Fn + Mezerník)", en: "Control keyboard backlight level (Fn + Space)", sk: "Ovládanie úrovne podsvietenia (Fn + Medzerník)", de: "Tastaturbeleuchtung steuern (Fn + Leertaste)", es: "Controla el nivel de luz del teclado (Fn + Espacio)", it: "Controlla la retroilluminazione (Fn + Spazio)") }
    var fnLockTitle: String { pick(cs: "Zámek kláves Fn", en: "Fn Lock", sk: "Zámok klávesov Fn", de: "Fn-Sperre", es: "Bloqueo Fn", it: "Blocco Fn") }
    var fnLockDesc: String { pick(cs: "Horní řada funguje přímo jako funkční klávesy (Fn + Esc)", en: "Use top row directly as hotkeys or F1–F12 (Fn + Esc)", sk: "Horný rad funguje priamo ako funkčné klávesy (Fn + Esc)", de: "Obere Reihe direkt als Funktionstasten nutzen (Fn + Esc)", es: "Usa la fila superior como teclas de función (Fn + Esc)", it: "Usa la riga superiore come tasti funzione (Fn + Esc)") }
    var alwaysOnUSBTitle: String { pick(cs: "Always-On USB", en: "Always-On USB", sk: "Always-On USB", de: "Always-On USB", es: "USB siempre activo", it: "USB sempre attiva") }
    var alwaysOnUSBDesc: String { pick(cs: "Napájení USB portu pro nabíjení telefonu i ve spánku", en: "Keep USB power active for charging devices during sleep", sk: "Napájanie USB portu na nabíjanie telefónu aj v spánku", de: "USB-Stromversorgung zum Laden im Ruhezustand", es: "Mantiene energía USB para cargar dispositivos en reposo", it: "Mantiene l'alimentazione USB per ricaricare in stop") }
    var usbOff: String { pick(cs: "Vypnuto", en: "Off", sk: "Vypnuté", de: "Aus", es: "Desactivado", it: "Spento") }
    var usbACOnly: String { pick(cs: "Jen ze sítě", en: "AC Only", sk: "Len zo siete", de: "Nur Netzteil", es: "Solo corriente", it: "Solo rete") }
    var usbBatteryToo: String { pick(cs: "I z baterie", en: "AC + Battery", sk: "Aj z batérie", de: "Auch Akku", es: "Con batería", it: "Anche batteria") }

    // Hardware Capabilities & OSD Events (100% localized!)
    var hardwareCapabilities: String { pick(cs: "Hardwarová výbava", en: "Hardware Capabilities", sk: "Hardvérová výbava", de: "Hardware-Funktionen", es: "Capacidades de hardware", it: "Capacità hardware") }
    var capCamera: String { pick(cs: "Kamera", en: "Camera", sk: "Kamera", de: "Kamera", es: "Cámara", it: "Fotocamera") }
    var capWifi: String { pick(cs: "Wi-Fi", en: "Wi-Fi", sk: "Wi-Fi", de: "WLAN", es: "Wi-Fi", it: "Wi-Fi") }
    var capBluetooth: String { pick(cs: "Bluetooth", en: "Bluetooth", sk: "Bluetooth", de: "Bluetooth", es: "Bluetooth", it: "Bluetooth") }
    var capTouchpad: String { pick(cs: "Touchpad", en: "Touchpad", sk: "Touchpad", de: "Touchpad", es: "Touchpad", it: "Touchpad") }
    var osdMicMute: String { pick(cs: "Ztlumení mikrofonu", en: "Microphone Mute", sk: "Stlmenie mikrofónu", de: "Mikrofon stumm", es: "Silenciar micrófono", it: "Disattiva microfono") }
    var osdTouchpadOn: String { pick(cs: "Touchpad zapnutý", en: "Touchpad Enabled", sk: "Touchpad zapnutý", de: "Touchpad aktiviert", es: "Touchpad activado", it: "Touchpad attivo") }
    var osdTouchpadOff: String { pick(cs: "Touchpad vypnutý", en: "Touchpad Disabled", sk: "Touchpad vypnutý", de: "Touchpad deaktiviert", es: "Touchpad desactivado", it: "Touchpad disattivo") }
    var osdAirplane: String { pick(cs: "Režim letadlo", en: "Airplane Mode", sk: "Režim lietadlo", de: "Flugmodus", es: "Modo avión", it: "Modalità aereo") }
    var osdScreenOff: String { pick(cs: "Displej vypnutý", en: "Display Off", sk: "Displej vypnutý", de: "Display aus", es: "Pantalla apagada", it: "Schermo spento") }
    var osdScreenOn: String { pick(cs: "Displej zapnutý", en: "Display On", sk: "Displej zapnutý", de: "Display ein", es: "Pantalla encendida", it: "Schermo acceso") }
    var osdYogaLaptop: String { pick(cs: "Režim notebooku", en: "Laptop Mode", sk: "Režim notebooku", de: "Laptop-Modus", es: "Modo portátil", it: "Modalità laptop") }
    var osdYogaTablet: String { pick(cs: "Režim tabletu", en: "Tablet Mode", sk: "Režim tabletu", de: "Tablet-Modus", es: "Modo tableta", it: "Modalità tablet") }
    var osdYogaStand: String { pick(cs: "Režim stojánku", en: "Stand Mode", sk: "Režim stojana", de: "Stand-Modus", es: "Modo soporte", it: "Modalità supporto") }
    var osdYogaTent: String { pick(cs: "Režim stanu", en: "Tent Mode", sk: "Režim stanu", de: "Zelt-Modus", es: "Modo tienda", it: "Modalità tenda") }
    var osdPreviewTitle: String { pick(cs: "Náhled HUD oznámení", en: "HUD Overlay Preview", sk: "Náhľad HUD oznámenia", de: "HUD-Vorschau", es: "Vista previa HUD", it: "Anteprima HUD") }
    var osdPreviewDesc: String { pick(cs: "Vyzkoušej si jak vypadá oznámení při stisku kláves Fn", en: "Test how the on-screen overlay looks when pressing Fn keys", sk: "Vyskúšaj si ako vyzerá oznámenie pri stlačení klávesov Fn", de: "Teste das On-Screen-HUD für deine Fn-Tasten", es: "Prueba cómo se ve el aviso en pantalla para teclas Fn", it: "Prova l'avviso su schermo per i tasti Fn") }

    // System & Settings
    var launchAtLogin: String { pick(cs: "Spustit po přihlášení", en: "Launch at Login", sk: "Spustiť po prihlásení", de: "Bei Anmeldung starten", es: "Iniciar al arrancar", it: "Avvia al login") }
    var launchAtLoginDesc: String { pick(cs: "Automaticky spustí LenSMC v horní liště při startu macOS", en: "Automatically opens LenSMC in the menu bar when macOS starts", sk: "Automaticky spustí LenSMC v hornej lište pri štarte macOS", de: "Startet LenSMC automatisch in der Menüleiste", es: "Abre LenSMC automáticamente en la barra de menús", it: "Avvia automaticamente LenSMC nella barra dei menu") }
    var showOSDTitle: String { pick(cs: "Zobrazovat plovoucí HUD", en: "Show On-Screen HUD", sk: "Zobrazovať plávajúci HUD", de: "On-Screen-HUD anzeigen", es: "Mostrar avisos HUD", it: "Mostra HUD su schermo") }
    var showOSDDesc: String { pick(cs: "Zobrazí přeložené oznámení při podsvícení klávesnice, Fn+Q, FnLock apod.", en: "Displays localized overlay for keyboard backlight, Fn+Q, FnLock, etc.", sk: "Zobrazí preložené oznámenie pre podsvietenie klávesnice, Fn+Q, FnLock atď.", de: "Zeigt übersetztes HUD für Tastaturlicht, Fn+Q, Fn-Sperre usw.", es: "Muestra avisos traducidos para retroiluminación, Fn+Q, FnLock, etc.", it: "Mostra notifiche tradotte per retroilluminazione, Fn+Q, Blocco Fn, ecc.") }
    var languageTitle: String { pick(cs: "Jazyk aplikace a HUD", en: "App & HUD Language", sk: "Jazyk aplikácie a HUD", de: "App- & HUD-Sprache", es: "Idioma de app y HUD", it: "Lingua app e HUD") }
    var languageDesc: String { pick(cs: "Okamžitě přeloží celé rozhraní i všechna hardwarová oznámení", en: "Instantly translates the entire interface and all hardware overlays", sk: "Okamžite preloží celé rozhranie aj všetky hardvérové oznámenia", de: "Übersetzt die gesamte Oberfläche und alle Hardware-HUDs sofort", es: "Traduce al instante toda la interfaz y avisos de hardware", it: "Traduce subito tutta l'interfaccia e gli avvisi hardware") }
    var diagnosticsTitle: String { pick(cs: "Identita hardwaru a diagnostika", en: "Hardware Identity & Diagnostics", sk: "Identita hardvéru a diagnostika", de: "Hardware-Identität & Diagnose", es: "Identidad de hardware y diagnóstico", it: "Identità hardware e diagnostica") }
    var copyReport: String { pick(cs: "Kopírovat report", en: "Copy Report", sk: "Kopírovať report", de: "Bericht kopieren", es: "Copiar informe", it: "Copia report") }
    var copiedLabel: String { pick(cs: "Zkopírováno ✓", en: "Copied ✓", sk: "Skopírované ✓", de: "Kopiert ✓", es: "Copiado ✓", it: "Copiato ✓") }
    var modelLabel: String { pick(cs: "Detekovaný model", en: "Detected Model", sk: "Detegovaný model", de: "Erkanntes Modell", es: "Modelo detectado", it: "Modello rilevato") }
    var detectionMethod: String { pick(cs: "Zdroj detekce", en: "Detection Source", sk: "Zdroj detekcie", de: "Erkennungsquelle", es: "Fuente de detección", it: "Fonte rilevamento") }
    var driverVersionLabel: String { pick(cs: "Verze kextu", en: "Kext Version", sk: "Verzia kextu", de: "Kext-Version", es: "Versión de kext", it: "Versione kext") }
    var providerClassLabel: String { pick(cs: "ACPI rozhraní", en: "ACPI Interface", sk: "ACPI rozhranie", de: "ACPI-Schnittstelle", es: "Interfaz ACPI", it: "Interfaccia ACPI") }
    var dsdtLabel: String { pick(cs: "DSDT tabulka", en: "DSDT Table", sk: "DSDT tabuľka", de: "DSDT-Tabelle", es: "Tabla DSDT", it: "Tabella DSDT") }
    var pciFingerprintLabel: String { pick(cs: "PCI otisk", en: "PCI Fingerprint", sk: "PCI odtlačok", de: "PCI-Fingerabdruck", es: "Huella PCI", it: "Impronta PCI") }

    func backlightLevelText(_ level: Int) -> String {
        switch level {
        case 0: return offLabel
        case 1: return lowLabel
        case 2: return highLabel
        default: return unavailable
        }
    }

    func thermalModeText(_ raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("quiet") || lower.contains("low") { return modeQuiet }
        if lower.contains("perf") || lower.contains("extreme") || lower.contains("high") { return modePerformance }
        if lower.contains("bal") || lower.contains("std") || lower.contains("auto") { return modeBalanced }
        return raw.isEmpty ? unavailable : raw
    }

    func usbModeText(_ state: Int) -> String {
        switch state {
        case 0: return usbOff
        case 1: return usbACOnly
        case 2: return usbBatteryToo
        default: return unavailable
        }
    }

    func batteryStateText(installed: Bool, charging: Bool, fullyCharged: Bool, externalPower: Bool, milliamps: Int?) -> String {
        if !installed { return unavailable }
        if charging { return stateCharging }
        if let ma = milliamps, ma < 0 { return stateDischarging }
        if fullyCharged { return stateFull }
        if externalPower { return statePluggedNotCharging }
        return stateDischarging
    }

    // MARK: - Updates
    var updatesTitle: String { pick(cs: "Aktualizace", en: "Updates", sk: "Aktualizácie", de: "Updates", es: "Actualizaciones", it: "Aggiornamenti") }
    var updatesDesc: String { pick(cs: "Zkontroluje nejnovější verzi LenSMC na GitHubu", en: "Check GitHub Releases for the latest version of LenSMC", sk: "Skontroluje najnovšiu verziu LenSMC na GitHube", de: "Prüft GitHub Releases auf die neueste LenSMC-Version", es: "Comprueba en GitHub Releases la última versión de LenSMC", it: "Controlla su GitHub Releases l'ultima versione di LenSMC") }
    var checkForUpdatesBtn: String { pick(cs: "Zkontrolovat aktualizace", en: "Check for Updates", sk: "Skontrolovať aktualizácie", de: "Nach Updates suchen", es: "Buscar actualizaciones", it: "Controlla aggiornamenti") }
    var checkingUpdates: String { pick(cs: "Kontroluji...", en: "Checking...", sk: "Kontrolujem...", de: "Suche...", es: "Buscando...", it: "Controllo...") }
    var downloadUpdateBtn: String { pick(cs: "Stáhnout aktualizaci", en: "Download Update", sk: "Stiahnuť aktualizáciu", de: "Update laden", es: "Descargar", it: "Scarica") }
    var updateCheckFailed: String { pick(cs: "Kontrola aktualizací se nezdařila", en: "Update check failed", sk: "Kontrola aktualizácií zlyhala", de: "Update-Prüfung fehlgeschlagen", es: "Error al comprobar actualizaciones", it: "Controllo aggiornamenti non riuscito") }

    func upToDateText(_ version: String) -> String {
        pick(
            cs: "Máš nejnovější verzi (v\(version))",
            en: "You're up to date (v\(version))",
            sk: "Máš najnovšiu verziu (v\(version))",
            de: "Auf dem neuesten Stand (v\(version))",
            es: "Tienes la última versión (v\(version))",
            it: "Versione aggiornata (v\(version))"
        )
    }

    func updateAvailableText(_ version: String) -> String {
        pick(
            cs: "Dostupná nová verze: v\(version)",
            en: "New version available: v\(version)",
            sk: "Dostupná nová verzia: v\(version)",
            de: "Neue Version verfügbar: v\(version)",
            es: "Nueva versión disponible: v\(version)",
            it: "Nuova versione disponibile: v\(version)"
        )
    }
}

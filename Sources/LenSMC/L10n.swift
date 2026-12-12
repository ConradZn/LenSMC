import Foundation

enum LenLanguage: String, CaseIterable, Identifiable {
    case en, cs, sk, de, fr, es, it, pl, pt, nl, sv, tr, uk, ja, ko, zh

    var id: String { rawValue }
    var shortCode: String { rawValue.uppercased() }

    var displayName: String {
        switch self {
        case .en: return "English"
        case .cs: return "Čeština"
        case .sk: return "Slovenčina"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pl: return "Polski"
        case .pt: return "Português"
        case .nl: return "Nederlands"
        case .sv: return "Svenska"
        case .tr: return "Türkçe"
        case .uk: return "Українська"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .zh: return "中文"
        }
    }

    static var defaultForSystem: LenLanguage {
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if let match = LenLanguage(rawValue: code) { return match }
        }
        let region: String
        if #available(macOS 13.0, *) {
            region = Locale.current.region?.identifier.uppercased() ?? ""
        } else {
            region = (Locale.current as NSLocale).object(forKey: .countryCode) as? String ?? ""
        }
        switch region {
        case "CZ": return .cs
        case "SK": return .sk
        case "DE", "AT", "CH", "LI": return .de
        case "FR", "MC": return .fr
        case "ES", "MX", "AR", "CO", "CL", "PE": return .es
        case "IT", "SM", "VA": return .it
        case "PL": return .pl
        case "PT", "BR": return .pt
        case "NL", "BE": return .nl
        case "SE": return .sv
        case "TR": return .tr
        case "UA": return .uk
        case "JP": return .ja
        case "KR": return .ko
        case "CN", "TW", "HK", "MO": return .zh
        default: return .en
        }
    }
}

struct LenL10n {
    let lang: LenLanguage

    private func t(_ map: [LenLanguage: String], en: String) -> String {
        map[lang] ?? en
    }

    // Navigation Tabs
    var tabDashboard: String { t([.cs:"Přehled",.sk:"Prehľad",.de:"Übersicht",.fr:"Aperçu",.es:"Panel",.it:"Panoramica",.pl:"Pulpit",.pt:"Painel",.nl:"Overzicht",.sv:"Översikt",.tr:"Genel Bakış",.uk:"Огляд",.ja:"ダッシュボード",.ko:"대시보드",.zh:"概览"], en: "Dashboard") }
    var tabPower: String { t([.cs:"Napájení",.sk:"Napájanie",.de:"Energie",.fr:"Énergie",.es:"Energía",.it:"Energia",.pl:"Zasilanie",.pt:"Energia",.nl:"Energie",.sv:"Ström",.tr:"Güç",.uk:"Живлення",.ja:"電源",.ko:"전원",.zh:"电源与电池"], en: "Power & Battery") }
    var tabControls: String { t([.cs:"Ovládání",.sk:"Ovládanie",.de:"Steuerung",.fr:"Contrôles",.es:"Controles",.it:"Controlli",.pl:"Sterowanie",.pt:"Controles",.nl:"Bediening",.sv:"Kontroller",.tr:"Kontroller",.uk:"Керування",.ja:"コントロール",.ko:"제어",.zh:"硬件控制"], en: "Controls") }
    var tabSystem: String { t([.cs:"Systém",.sk:"Systém",.de:"System",.fr:"Système",.es:"Sistema",.it:"Sistema",.pl:"System",.pt:"Sistema",.nl:"Systeem",.sv:"System",.tr:"Sistem",.uk:"Система",.ja:"システム",.ko:"시스템",.zh:"系统"], en: "System") }

    // Driver & Status
    var kextConnected: String { t([.cs:"Ovladač aktivní",.sk:"Ovládač aktívny",.de:"Treiber aktiv",.fr:"Pilote actif",.es:"Driver activo",.it:"Driver attivo",.pl:"Sterownik aktywny",.pt:"Driver ativo",.nl:"Driver actief",.sv:"Drivrutin aktiv",.tr:"Sürücü aktif",.uk:"Драйвер активний",.ja:"ドライバ有効",.ko:"드라이버 활성",.zh:"驱动已连接"], en: "Driver Active") }
    var kextDisconnected: String { t([.cs:"Kext nenalezen",.sk:"Kext nenájdený",.de:"Kext offline",.fr:"Kext hors ligne",.es:"Kext sin conexión",.it:"Kext offline",.pl:"Kext offline",.pt:"Kext offline",.nl:"Kext offline",.sv:"Kext offline",.tr:"Kext çevrimdışı",.uk:"Kext офлайн",.ja:"Kext オフライン",.ko:"Kext 오프라인",.zh:"Kext 未加载"], en: "Kext Offline") }
    var openStudio: String { t([.cs:"Otevřít LenSMC",.sk:"Otvoriť LenSMC",.de:"LenSMC öffnen",.fr:"Ouvrir LenSMC",.es:"Abrir LenSMC",.it:"Apri LenSMC",.pl:"Otwórz LenSMC",.pt:"Abrir LenSMC",.nl:"Open LenSMC",.sv:"Öppna LenSMC",.tr:"LenSMC'yi Aç",.uk:"Відкрити LenSMC",.ja:"LenSMC を開く",.ko:"LenSMC 열기",.zh:"打开 LenSMC"], en: "Open LenSMC") }
    var quitApp: String { t([.cs:"Ukončit",.sk:"Ukončiť",.de:"Beenden",.fr:"Quitter",.es:"Salir",.it:"Esci",.pl:"Zakończ",.pt:"Sair",.nl:"Stop",.sv:"Avsluta",.tr:"Çıkış",.uk:"Вийти",.ja:"終了",.ko:"종료",.zh:"退出"], en: "Quit") }
    var refreshNow: String { t([.cs:"Obnovit",.sk:"Obnoviť",.de:"Aktualisieren",.fr:"Actualiser",.es:"Actualizar",.it:"Aggiorna",.pl:"Odśwież",.pt:"Atualizar",.nl:"Vernieuwen",.sv:"Uppdatera",.tr:"Yenile",.uk:"Оновити",.ja:"更新",.ko:"새로고침",.zh:"刷新"], en: "Refresh") }

    // Common States
    var onLabel: String { t([.cs:"Zapnuto",.sk:"Zapnuté",.de:"Ein",.fr:"Activé",.es:"Activado",.it:"Attivo",.pl:"Włączone",.pt:"Ligado",.nl:"Aan",.sv:"På",.tr:"Açık",.uk:"Увімк.",.ja:"オン",.ko:"켜짐",.zh:"开"], en: "On") }
    var offLabel: String { t([.cs:"Vypnuto",.sk:"Vypnuté",.de:"Aus",.fr:"Désactivé",.es:"Desactivado",.it:"Spento",.pl:"Wyłączone",.pt:"Desligado",.nl:"Uit",.sv:"Av",.tr:"Kapalı",.uk:"Вимк.",.ja:"オフ",.ko:"꺼짐",.zh:"关"], en: "Off") }
    var lowLabel: String { t([.cs:"Mírné",.sk:"Mierne",.de:"Niedrig",.fr:"Faible",.es:"Bajo",.it:"Basso",.pl:"Niskie",.pt:"Baixo",.nl:"Laag",.sv:"Låg",.tr:"Düşük",.uk:"Слабке",.ja:"弱",.ko:"약함",.zh:"低"], en: "Low") }
    var highLabel: String { t([.cs:"Max",.sk:"Max",.de:"Max",.fr:"Max",.es:"Máx",.it:"Max",.pl:"Maks.",.pt:"Máx",.nl:"Max",.sv:"Max",.tr:"Maks",.uk:"Макс",.ja:"強",.ko:"최대",.zh:"高"], en: "Max") }
    var unavailable: String { t([.cs:"Nedostupné",.sk:"Nedostupné",.de:"Nicht verfügbar",.fr:"Indisponible",.es:"No disponible",.it:"Non disponibile",.pl:"Niedostępne",.pt:"Indisponível",.nl:"Niet beschikbaar",.sv:"Ej tillgänglig",.tr:"Kullanılamıyor",.uk:"Недоступно",.ja:"利用不可",.ko:"사용 불가",.zh:"不可用"], en: "Unavailable") }
    var readyLabel: String { t([.cs:"Připraveno",.sk:"Pripravené",.de:"Bereit",.fr:"Prêt",.es:"Listo",.it:"Pronto",.pl:"Gotowe",.pt:"Pronto",.nl:"Gereed",.sv:"Redo",.tr:"Hazır",.uk:"Готово",.ja:"準備完了",.ko:"준비됨",.zh:"就绪"], en: "Ready") }

    // Thermal / DYTC Modes
    var thermalProfile: String { t([.cs:"Tepelný režim",.sk:"Tepelný režim",.de:"Wärmeprofil",.fr:"Profil thermique",.es:"Perfil térmico",.it:"Profilo termico",.pl:"Profil termiczny",.pt:"Perfil térmico",.nl:"Thermisch profiel",.sv:"Värmeprofil",.tr:"Termal Profil",.uk:"Тепловий профіль",.ja:"サーマルモード",.ko:"열 관리 프로필",.zh:"散热模式"], en: "Thermal Profile") }
    var thermalSubtitle: String { t([.cs:"Řízení výkonu a chlazení přes Lenovo DYTC (Fn+Q)",.sk:"Riadenie výkonu a chladenia cez Lenovo DYTC (Fn+Q)",.de:"Leistung & Kühlung über Lenovo DYTC (Fn+Q)",.fr:"Performance et refroidissement via Lenovo DYTC (Fn+Q)",.es:"Rendimiento y refrigeración vía Lenovo DYTC (Fn+Q)",.it:"Prestazioni e raffreddamento tramite Lenovo DYTC (Fn+Q)",.pl:"Wydajność i chłodzenie przez Lenovo DYTC (Fn+Q)",.pt:"Desempenho e resfriamento via Lenovo DYTC (Fn+Q)",.nl:"Prestaties & koeling via Lenovo DYTC (Fn+Q)",.sv:"Prestanda & kylning via Lenovo DYTC (Fn+Q)",.tr:"Lenovo DYTC (Fn+Q) ile performans ve soğutma",.uk:"Продуктивність і охолодження через Lenovo DYTC (Fn+Q)",.ja:"Lenovo DYTC (Fn+Q) によるパフォーマンスと冷却制御",.ko:"Lenovo DYTC(Fn+Q)로 성능 및 냉각 제어",.zh:"通过 Lenovo DYTC (Fn+Q) 控制性能与散热"], en: "Performance & cooling managed via Lenovo DYTC (Fn+Q)") }
    var modeQuiet: String { t([.cs:"Tichý",.sk:"Tichý",.de:"Leise",.fr:"Silencieux",.es:"Silencioso",.it:"Silenzioso",.pl:"Cichy",.pt:"Silencioso",.nl:"Stil",.sv:"Tyst",.tr:"Sessiz",.uk:"Тихий",.ja:"静音",.ko:"저소음",.zh:"静音"], en: "Quiet") }
    var modeBalanced: String { t([.cs:"Vyvážený",.sk:"Vyvážený",.de:"Ausgewogen",.fr:"Équilibré",.es:"Equilibrado",.it:"Bilanciato",.pl:"Zrównoważony",.pt:"Equilibrado",.nl:"Gebalanceerd",.sv:"Balanserad",.tr:"Dengeli",.uk:"Збалансований",.ja:"バランス",.ko:"균형",.zh:"均衡"], en: "Balanced") }
    var modePerformance: String { t([.cs:"Výkonný",.sk:"Výkonný",.de:"Leistung",.fr:"Performance",.es:"Rendimiento",.it:"Prestazioni",.pl:"Wydajność",.pt:"Desempenho",.nl:"Prestaties",.sv:"Prestanda",.tr:"Performans",.uk:"Продуктивний",.ja:"パフォーマンス",.ko:"고성능",.zh:"野兽性能"], en: "Performance") }
    var fnQHint: String { t([.cs:"Přepínej kdykoli klávesou Fn + Q",.sk:"Prepínaj kedykoľvek klávesom Fn + Q",.de:"Jederzeit mit Fn + Q wechseln",.fr:"Basculez à tout moment avec Fn + Q",.es:"Cambia en cualquier momento con Fn + Q",.it:"Cambia in qualsiasi momento con Fn + Q",.pl:"Przełączaj w dowolnym momencie przez Fn + Q",.pt:"Alterne a qualquer momento com Fn + Q",.nl:"Wissel op elk moment met Fn + Q",.sv:"Växla när som helst med Fn + Q",.tr:"İstediğiniz zaman Fn + Q ile değiştirin",.uk:"Перемикайте будь-коли за допомогою Fn + Q",.ja:"Fn + Q でいつでも切替可能",.ko:"언제든 Fn + Q로 전환",.zh:"随时按 Fn + Q 切换"], en: "Switch anytime with Fn + Q") }

    // Sensors
    var sensorsTitle: String { t([.cs:"Teploty a senzory",.sk:"Teploty a senzory",.de:"Temperaturen & Sensoren",.fr:"Températures et capteurs",.es:"Temperaturas y sensores",.it:"Temperature e sensori",.pl:"Temperatury i czujniki",.pt:"Temperaturas e sensores",.nl:"Temperaturen & sensoren",.sv:"Temperaturer & sensorer",.tr:"Sıcaklık ve Sensörler",.uk:"Температури та сенсори",.ja:"温度・センサー",.ko:"온도 및 센서",.zh:"温度与传感器"], en: "Thermals & Sensors") }
    var cpuTemp: String { t([.cs:"Procesor (CPU)",.sk:"Procesor (CPU)",.de:"Prozessor (CPU)",.fr:"Processeur (CPU)",.es:"Procesador (CPU)",.it:"Processore (CPU)",.pl:"Procesor (CPU)",.pt:"Processador (CPU)",.nl:"Processor (CPU)",.sv:"Processor (CPU)",.tr:"İşlemci (CPU)",.uk:"Процесор (CPU)",.ja:"プロセッサ (CPU)",.ko:"프로세서 (CPU)",.zh:"处理器 (CPU)"], en: "Processor (CPU)") }
    var batteryTemp: String { t([.cs:"Baterie",.sk:"Batéria",.de:"Akku",.fr:"Batterie",.es:"Batería",.it:"Batteria",.pl:"Bateria",.pt:"Bateria",.nl:"Batterij",.sv:"Batteri",.tr:"Pil",.uk:"Батарея",.ja:"バッテリー",.ko:"배터리",.zh:"电池"], en: "Battery") }
    var gpuTemp: String { t([.cs:"Grafika (GPU)",.sk:"Grafika (GPU)",.de:"Grafik (GPU)",.fr:"Graphiques (GPU)",.es:"Gráficos (GPU)",.it:"Grafica (GPU)",.pl:"Grafika (GPU)",.pt:"Gráficos (GPU)",.nl:"Grafisch (GPU)",.sv:"Grafik (GPU)",.tr:"Grafik (GPU)",.uk:"Графіка (GPU)",.ja:"グラフィックス (GPU)",.ko:"그래픽 (GPU)",.zh:"显卡 (GPU)"], en: "Graphics (GPU)") }
    var fanSpeed: String { t([.cs:"Ventilátor",.sk:"Ventilátor",.de:"Lüfter",.fr:"Ventilateur",.es:"Ventilador",.it:"Ventola",.pl:"Wentylator",.pt:"Ventoinha",.nl:"Ventilator",.sv:"Fläkt",.tr:"Fan Hızı",.uk:"Вентилятор",.ja:"ファン速度",.ko:"팬 속도",.zh:"风扇转速"], en: "Fan Speed") }
    var ecManaged: String { t([.cs:"Řízeno EC",.sk:"Riadené EC",.de:"EC Auto",.fr:"EC Auto",.es:"EC Auto",.it:"EC Auto",.pl:"EC Auto",.pt:"EC Auto",.nl:"EC Auto",.sv:"EC Auto",.tr:"EC Oto",.uk:"EC Авто",.ja:"EC 自動",.ko:"EC 자동",.zh:"EC 自动"], en: "EC Auto") }

    // Battery & Charging
    var batteryTitle: String { t([.cs:"Baterie a nabíjení",.sk:"Batéria a nabíjanie",.de:"Akku & Laden",.fr:"Batterie et charge",.es:"Batería y carga",.it:"Batteria e ricarica",.pl:"Bateria i ładowanie",.pt:"Bateria e carga",.nl:"Batterij & laden",.sv:"Batteri & laddning",.tr:"Pil ve Şarj",.uk:"Батарея та зарядка",.ja:"バッテリーと充電",.ko:"배터리 및 충전",.zh:"电池与充电"], en: "Battery & Charging") }
    var conservationTitle: String { t([.cs:"Šetrný režim baterie",.sk:"Šetrný režim batérie",.de:"Akkuschonmodus",.fr:"Mode conservation",.es:"Modo conservación",.it:"Conservazione batteria",.pl:"Tryb ochrony baterii",.pt:"Modo conservação",.nl:"Batterijbesparing",.sv:"Batterisparläge",.tr:"Pil Koruma Modu",.uk:"Збереження батареї",.ja:"バッテリー保護モード",.ko:"배터리 보호 모드",.zh:"电池养护模式"], en: "Battery Conservation") }
    var conservationDesc: String { t([.cs:"Omezí nabíjení kolem 60 % pro delší životnost baterie",.sk:"Obmedzí nabíjanie okolo 60 % pre dlhšiu životnosť batérie",.de:"Begrenzt das Laden auf ~60 % für längere Akkulebensdauer",.fr:"Limite la charge à ~60 % pour préserver la batterie",.es:"Limita la carga al ~60 % para cuidar la batería",.it:"Limita la carica al ~60 % per preservare la batteria",.pl:"Ogranicza ładowanie do ~60 % dla dłuższej żywotności baterii",.pt:"Limita a carga a ~60 % para preservar a vida útil da bateria",.nl:"Beperkt opladen tot ~60 % voor langere batterijduur",.sv:"Begränsar laddningen till ~60 % för längre livslängd",.tr:"Pil ömrü için şarjı ~%60 ile sınırlar",.uk:"Обмежує зарядку до ~60 % для збереження ресурсу батареї",.ja:"充電を約60%に制限しバッテリー寿命を延ばします",.ko:"배터리 수명을 위해 충전을 약 60%로 제한합니다",.zh:"将电量限制在约 60% 以延长电池寿命"], en: "Limits charge around 60% to preserve battery lifespan while plugged in") }
    var rapidChargeTitle: String { t([.cs:"Rychlé nabíjení",.sk:"Rýchle nabíjanie",.de:"Schnellladen",.fr:"Charge rapide",.es:"Carga rápida",.it:"Ricarica rapida",.pl:"Szybkie ładowanie",.pt:"Carga rápida",.nl:"Snelladen",.sv:"Snabbladdning",.tr:"Hızlı Şarj",.uk:"Швидка зарядка",.ja:"急速充電",.ko:"고속 충전",.zh:"快速充电"], en: "Rapid Charge") }
    var rapidChargeDesc: String { t([.cs:"Zvýší nabíjecí proud pro rychlejší dobití (vypne šetrný režim)",.sk:"Zvýši nabíjací prúd (vypne šetrný režim)",.de:"Erhöht den Ladestrom (deaktiviert Schonmodus)",.fr:"Augmente la vitesse de charge (désactive la conservation)",.es:"Aumenta la velocidad de carga (desactiva conservación)",.it:"Aumenta la velocità di ricarica (disattiva conservazione)",.pl:"Przyspiesza ładowanie (wyłącza tryb ochrony)",.pt:"Acelera a recarga (desativa o modo conservação)",.nl:"Verhoogt laadsnelheid (schakelt besparing uit)",.sv:"Snabbar på laddningen (stänger av sparläge)",.tr:"Daha hızlı şarj eder (koruma modunu kapatır)",.uk:"Прискорює зарядку (вимикає режим збереження)",.ja:"充電速度を上げます（保護モードは無効化）",.ko:"충전 속도를 높입니다(보호 모드 꺼짐)",.zh:"提升充电速度（会关闭养护模式）"], en: "Boosts charging rate for faster top-ups (disables conservation mode)") }
    var batteryHealth: String { t([.cs:"Kondice",.sk:"Kondícia",.de:"Zustand",.fr:"Santé",.es:"Salud",.it:"Salute",.pl:"Kondycja",.pt:"Saúde",.nl:"Conditie",.sv:"Hälsa",.tr:"Sağlık",.uk:"Стан",.ja:"状態",.ko:"성능",.zh:"健康度"], en: "Health") }
    var batteryCycles: String { t([.cs:"Cykly",.sk:"Cykly",.de:"Zyklen",.fr:"Cycles",.es:"Ciclos",.it:"Cicli",.pl:"Cykle",.pt:"Ciclos",.nl:"Cycli",.sv:"Cykler",.tr:"Döngü",.uk:"Цикли",.ja:"充放電回数",.ko:"사이클",.zh:"循环"], en: "Cycles") }
    var batteryPower: String { t([.cs:"Příkon",.sk:"Príkon",.de:"Leistung",.fr:"Puissance",.es:"Potencia",.it:"Potenza",.pl:"Moc",.pt:"Potência",.nl:"Vermogen",.sv:"Effekt",.tr:"Güç",.uk:"Потужність",.ja:"電力",.ko:"전력",.zh:"功率"], en: "Power") }
    var batteryVoltage: String { t([.cs:"Napětí",.sk:"Napätie",.de:"Spannung",.fr:"Tension",.es:"Voltaje",.it:"Tensione",.pl:"Napięcie",.pt:"Voltagem",.nl:"Spanning",.sv:"Spänning",.tr:"Voltaj",.uk:"Напруга",.ja:"電圧",.ko:"전압",.zh:"电压"], en: "Voltage") }
    var batteryCapacity: String { t([.cs:"Kapacita",.sk:"Kapacita",.de:"Kapazität",.fr:"Capacité",.es:"Capacidad",.it:"Capacità",.pl:"Pojemność",.pt:"Capacidade",.nl:"Capaciteit",.sv:"Kapacitet",.tr:"Kapasite",.uk:"Ємність",.ja:"容量",.ko:"용량",.zh:"容量"], en: "Capacity") }
    var batteryAdapter: String { t([.cs:"Adaptér",.sk:"Adaptér",.de:"Netzteil",.fr:"Adaptateur",.es:"Adaptador",.it:"Alimentatore",.pl:"Zasilacz",.pt:"Adaptador",.nl:"Adapter",.sv:"Adapter",.tr:"Adaptör",.uk:"Адаптер",.ja:"アダプタ",.ko:"어댑터",.zh:"电源适配器"], en: "Adapter") }
    var stateCharging: String { t([.cs:"Nabíjí se",.sk:"Nabíja sa",.de:"Lädt",.fr:"En charge",.es:"Cargando",.it:"In carica",.pl:"Ładowanie",.pt:"Carregando",.nl:"Opladen",.sv:"Laddar",.tr:"Şarj oluyor",.uk:"Заряджається",.ja:"充電中",.ko:"충전 중",.zh:"充电中"], en: "Charging") }
    var stateDischarging: String { t([.cs:"Na baterii",.sk:"Na batérii",.de:"Akkubetrieb",.fr:"Sur batterie",.es:"Con batería",.it:"A batteria",.pl:"Na baterii",.pt:"Na bateria",.nl:"Op batterij",.sv:"På batteri",.tr:"Pilde",.uk:"Від батареї",.ja:"バッテリー駆動",.ko:"배터리 사용",.zh:"电池供电"], en: "On Battery") }
    var stateFull: String { t([.cs:"Plně nabito",.sk:"Plne nabité",.de:"Voll geladen",.fr:"Chargée",.es:"Carga completa",.it:"Carica completa",.pl:"Naładowana",.pt:"Carregada",.nl:"Volledig geladen",.sv:"Fulladdad",.tr:"Tam dolu",.uk:"Заряджено",.ja:"充電完了",.ko:"완충됨",.zh:"已充满"], en: "Fully Charged") }
    var statePluggedNotCharging: String { t([.cs:"Napájeno · Nenabíjí se",.sk:"Napájané · Nenabíja sa",.de:"Netzteil · Hält Stand",.fr:"Branché · En pause",.es:"Conectado · En espera",.it:"Collegato · In pausa",.pl:"Podłączony · Wstrzymane",.pt:"Conectado · Em espera",.nl:"Netstroom · Gepauzeerd",.sv:"Ansluten · Pausad",.tr:"Takılı · Şarj olmuyor",.uk:"Від мережі · Пауза",.ja:"電源接続 · 保留中",.ko:"전원 연결 · 대기 중",.zh:"已接电源 · 未充电"], en: "Plugged In · Holding") }

    // Hardware Controls
    var keyboardBacklight: String { t([.cs:"Podsvícení klávesnice",.sk:"Podsvietenie klávesnice",.de:"Tastaturbeleuchtung",.fr:"Rétroéclairage clavier",.es:"Retroiluminación",.it:"Retroilluminazione",.pl:"Podświetlenie klawiatury",.pt:"Luz do teclado",.nl:"Toetsenbordverlichting",.sv:"Tangentbordsbelysning",.tr:"Klavye Aydınlatması",.uk:"Підсвітка клавіатури",.ja:"キーボードバックライト",.ko:"키보드 백라이트",.zh:"键盘背光"], en: "Keyboard Backlight") }
    var keyboardBacklightDesc: String { t([.cs:"Ovládání úrovně podsvícení (Fn + Mezerník)",.sk:"Ovládanie úrovne podsvietenia (Fn + Medzerník)",.de:"Tastaturbeleuchtung steuern (Fn + Leertaste)",.fr:"Contrôler le rétroéclairage (Fn + Espace)",.es:"Controla el nivel de luz (Fn + Espacio)",.it:"Controlla la retroilluminazione (Fn + Spazio)",.pl:"Poziom podświetlenia (Fn + Spacja)",.pt:"Controlar luz do teclado (Fn + Espaço)",.nl:"Verlichtingsniveau regelen (Fn + Spatie)",.sv:"Styr ljusstyrka (Fn + Mellanslag)",.tr:"Aydınlatma seviyesi (Fn + Boşluk)",.uk:"Керування підсвіткою (Fn + Пробіл)",.ja:"バックライト輝度を制御 (Fn + Space)",.ko:"백라이트 밝기 제어 (Fn + Space)",.zh:"控制键盘背光亮度 (Fn + 空格)"], en: "Control keyboard backlight level (Fn + Space)") }
    var fnLockTitle: String { t([.cs:"Zámek kláves Fn",.sk:"Zámok klávesov Fn",.de:"Fn-Sperre",.fr:"Verrouillage Fn",.es:"Bloqueo Fn",.it:"Blocco Fn",.pl:"Blokada Fn",.pt:"Trava Fn",.nl:"Fn-vergrendeling",.sv:"Fn-lås",.tr:"Fn Kilidi",.uk:"Блокування Fn",.ja:"Fn ロック",.ko:"Fn 잠금",.zh:"Fn 键锁定"], en: "Fn Lock") }
    var fnLockDesc: String { t([.cs:"Horní řada funguje jako F1–F12 nebo zkratky (Fn + Esc)",.sk:"Horný rad ako F1–F12 alebo skratky (Fn + Esc)",.de:"Obere Reihe als Hotkeys oder F1–F12 (Fn + Esc)",.fr:"Rangée supérieure en raccourcis ou F1–F12 (Fn + Esc)",.es:"Fila superior como teclas de función o F1–F12 (Fn + Esc)",.it:"Riga superiore come tasti funzione o F1–F12 (Fn + Esc)",.pl:"Górny rząd jako skróty lub F1–F12 (Fn + Esc)",.pt:"Linha superior como atalhos ou F1–F12 (Fn + Esc)",.nl:"Bovenste rij als sneltoetsen of F1–F12 (Fn + Esc)",.sv:"Översta raden som snabbval eller F1–F12 (Fn + Esc)",.tr:"Üst sırayı kısayol veya F1–F12 yap (Fn + Esc)",.uk:"Верхній ряд як гарячі клавіші або F1–F12 (Fn + Esc)",.ja:"最上段をホットキーまたは F1–F12 に切替 (Fn + Esc)",.ko:"상단 행을 단축키 또는 F1–F12로 전환 (Fn + Esc)",.zh:"切换顶部功能键模式 (Fn + Esc)"], en: "Use top row directly as hotkeys or F1–F12 (Fn + Esc)") }
    var alwaysOnUSBTitle: String { "Always-On USB" }
    var alwaysOnUSBDesc: String { t([.cs:"Napájení USB portu pro nabíjení i ve spánku",.sk:"Napájanie USB portu aj v spánku",.de:"USB-Stromversorgung zum Laden im Ruhezustand",.fr:"Alimentation USB pour charger en veille",.es:"Energía USB para cargar en reposo",.it:"Alimentazione USB per caricare in stop",.pl:"Zasilanie USB do ładowania w uśpieniu",.pt:"Energia USB para carregar em repouso",.nl:"USB-stroom behouden tijdens sluimerstand",.sv:"Behåll USB-ström i viloläge",.tr:"Uykudayken USB şarj gücünü açık tut",.uk:"Живлення USB для зарядки у сні",.ja:"スリープ中も USB 充電給電を維持",.ko:"절전 모드 중에도 USB 충전 유지",.zh:"休眠时保持 USB 端口供电充电"], en: "Keep USB power active for charging devices during sleep") }
    var usbOff: String { offLabel }
    var usbACOnly: String { t([.cs:"Jen ze sítě",.sk:"Len zo siete",.de:"Nur Netzteil",.fr:"Secteur seul",.es:"Solo corriente",.it:"Solo rete",.pl:"Tylko zasilacz",.pt:"Apenas tomada",.nl:"Alleen netstroom",.sv:"Endast nät",.tr:"Sadece adaptör",.uk:"Лише мережа",.ja:"AC のみ",.ko:"전원만",.zh:"仅交流电"], en: "AC Only") }
    var usbBatteryToo: String { t([.cs:"I z baterie",.sk:"Aj z batérie",.de:"Auch Akku",.fr:"Secteur + Batterie",.es:"Con batería",.it:"Anche batteria",.pl:"Z baterią",.pt:"Com bateria",.nl:"Ook batterij",.sv:"Även batteri",.tr:"Pilde de",.uk:"І з батареї",.ja:"バッテリー含む",.ko:"배터리 포함",.zh:"含电池"], en: "AC + Battery") }

    // Capabilities & OSD
    var hardwareCapabilities: String { t([.cs:"Hardwarová výbava",.sk:"Hardvérová výbava",.de:"Hardware-Funktionen",.fr:"Capacités matérielles",.es:"Capacidades de hardware",.it:"Capacità hardware",.pl:"Funkcje sprzętowe",.pt:"Recursos de hardware",.nl:"Hardware-functies",.sv:"Hårdvarufunktioner",.tr:"Donanım Özellikleri",.uk:"Можливості обладнання",.ja:"ハードウェア機能",.ko:"하드웨어 기능",.zh:"硬件特性"], en: "Hardware Capabilities") }
    var capCamera: String { t([.cs:"Kamera",.sk:"Kamera",.de:"Kamera",.fr:"Caméra",.es:"Cámara",.it:"Fotocamera",.pl:"Kamera",.pt:"Câmera",.nl:"Camera",.sv:"Kamera",.tr:"Kamera",.uk:"Камера",.ja:"カメラ",.ko:"카메라",.zh:"摄像头"], en: "Camera") }
    var capWifi: String { "Wi-Fi" }
    var capBluetooth: String { "Bluetooth" }
    var capTouchpad: String { "Touchpad" }
    var osdMicMute: String { t([.cs:"Ztlumení mikrofonu",.sk:"Stlmenie mikrofónu",.de:"Mikrofon stumm",.fr:"Micro coupé",.es:"Silenciar micrófono",.it:"Disattiva microfono",.pl:"Wyciszenie mikrofonu",.pt:"Microfone mudo",.nl:"Microfoon dempen",.sv:"Mikrofon av",.tr:"Mikrofon Sessiz",.uk:"Вимкнення мікрофона",.ja:"マイクミュート",.ko:"마이크 음소거",.zh:"麦克风静音"], en: "Microphone Mute") }
    var osdTouchpadOn: String { t([.cs:"Touchpad zapnutý",.sk:"Touchpad zapnutý",.de:"Touchpad aktiviert",.fr:"Trackpad activé",.es:"Touchpad activado",.it:"Touchpad attivo",.pl:"Touchpad włączony",.pt:"Touchpad ativado",.nl:"Touchpad aan",.sv:"Styrplatta på",.tr:"Touchpad Açık",.uk:"Трекпад увімк.",.ja:"タッチパッド有効",.ko:"터치패드 켜짐",.zh:"触控板已开启"], en: "Touchpad Enabled") }
    var osdTouchpadOff: String { t([.cs:"Touchpad vypnutý",.sk:"Touchpad vypnutý",.de:"Touchpad deaktiviert",.fr:"Trackpad désactivé",.es:"Touchpad desactivado",.it:"Touchpad disattivo",.pl:"Touchpad wyłączony",.pt:"Touchpad desativado",.nl:"Touchpad uit",.sv:"Styrplatta av",.tr:"Touchpad Kapalı",.uk:"Трекпад вимк.",.ja:"タッチパッド無効",.ko:"터치패드 꺼짐",.zh:"触控板已禁用"], en: "Touchpad Disabled") }
    var osdAirplane: String { t([.cs:"Režim letadlo",.sk:"Režim lietadlo",.de:"Flugmodus",.fr:"Mode avion",.es:"Modo avión",.it:"Modalità aereo",.pl:"Tryb samolotowy",.pt:"Modo avião",.nl:"Vliegtuigmodus",.sv:"Flygplansläge",.tr:"Uçak Modu",.uk:"Режим польоту",.ja:"機内モード",.ko:"비행기 모드",.zh:"飞行模式"], en: "Airplane Mode") }
    var osdScreenOff: String { t([.cs:"Displej vypnutý",.sk:"Displej vypnutý",.de:"Display aus",.fr:"Écran éteint",.es:"Pantalla apagada",.it:"Schermo spento",.pl:"Ekran wyłączony",.pt:"Tela desligada",.nl:"Scherm uit",.sv:"Skärm av",.tr:"Ekran Kapalı",.uk:"Екран вимк.",.ja:"画面オフ",.ko:"화면 꺼짐",.zh:"关闭屏幕"], en: "Display Off") }
    var osdScreenOn: String { t([.cs:"Displej zapnutý",.sk:"Displej zapnutý",.de:"Display ein",.fr:"Écran allumé",.es:"Pantalla encendida",.it:"Schermo acceso",.pl:"Ekran włączony",.pt:"Tela ligada",.nl:"Scherm aan",.sv:"Skärm på",.tr:"Ekran Açık",.uk:"Екран увімк.",.ja:"画面オン",.ko:"화면 켜짐",.zh:"开启屏幕"], en: "Display On") }
    var osdYogaLaptop: String { t([.cs:"Režim notebooku",.sk:"Režim notebooku",.de:"Laptop-Modus",.fr:"Mode ordinateur",.es:"Modo portátil",.it:"Modalità laptop",.pl:"Tryb laptopa",.pt:"Modo notebook",.nl:"Laptopmodus",.sv:"Laptopläge",.tr:"Dizüstü Modu",.uk:"Режим ноутбука",.ja:"ラップトップモード",.ko:"노트북 모드",.zh:"笔记本模式"], en: "Laptop Mode") }
    var osdYogaTablet: String { t([.cs:"Režim tabletu",.sk:"Režim tabletu",.de:"Tablet-Modus",.fr:"Mode tablette",.es:"Modo tableta",.it:"Modalità tablet",.pl:"Tryb tabletu",.pt:"Modo tablet",.nl:"Tabletmodus",.sv:"Surfplatteläge",.tr:"Tablet Modu",.uk:"Режим планшета",.ja:"タブレットモード",.ko:"태블릿 모드",.zh:"平板模式"], en: "Tablet Mode") }
    var osdYogaStand: String { t([.cs:"Režim stojánku",.sk:"Režim stojana",.de:"Stand-Modus",.fr:"Mode chevalet",.es:"Modo soporte",.it:"Modalità supporto",.pl:"Tryb podstawki",.pt:"Modo suporte",.nl:"Standaardmodus",.sv:"Ställläge",.tr:"Stand Modu",.uk:"Режим підставки",.ja:"スタンドモード",.ko:"스탠드 모드",.zh:"站立模式"], en: "Stand Mode") }
    var osdYogaTent: String { t([.cs:"Režim stanu",.sk:"Režim stanu",.de:"Zelt-Modus",.fr:"Mode tente",.es:"Modo tienda",.it:"Modalità tenda",.pl:"Tryb namiotu",.pt:"Modo tenda",.nl:"Tentmodus",.sv:"Tältläge",.tr:"Çadır Modu",.uk:"Режим намету",.ja:"テントモード",.ko:"텐트 모드",.zh:"帐篷模式"], en: "Tent Mode") }
    var osdPreviewTitle: String { t([.cs:"Náhled HUD oznámení",.sk:"Náhľad HUD oznámenia",.de:"HUD-Vorschau",.fr:"Aperçu HUD",.es:"Vista previa HUD",.it:"Anteprima HUD",.pl:"Podgląd HUD",.pt:"Prévia do HUD",.nl:"HUD-voorbeeld",.sv:"HUD-förhandsvisning",.tr:"HUD Önizleme",.uk:"Перегляд HUD",.ja:"HUD プレビュー",.ko:"HUD 미리보기",.zh:"HUD 浮窗预览"], en: "HUD Overlay Preview") }
    var osdPreviewDesc: String { t([.cs:"Vyzkoušej si vzhled oznámení pro klávesy Fn",.sk:"Vyskúšaj vzhľad oznámenia pre klávesy Fn",.de:"Teste das On-Screen-HUD für Fn-Tasten",.fr:"Testez l'affichage à l'écran des touches Fn",.es:"Prueba cómo se ve el aviso para teclas Fn",.it:"Prova l'avviso su schermo per i tasti Fn",.pl:"Sprawdź wygląd powiadomień klawiszy Fn",.pt:"Teste o aviso na tela das teclas Fn",.nl:"Test hoe de overlay eruitziet bij Fn-toetsen",.sv:"Testa hur HUD ser ut vid Fn-tryck",.tr:"Fn tuşları için ekran bildirimini test et",.uk:"Перевірте вигляд HUD для клавіш Fn",.ja:"Fn キー押下時のオーバーレイ表示をテスト",.ko:"Fn 키 입력 시 표시되는 오버레이 테스트",.zh:"预览按下 Fn 键时的屏幕提示"], en: "Test how the on-screen overlay looks when pressing Fn keys") }

    // System & Settings
    var launchAtLogin: String { t([.cs:"Spustit po přihlášení",.sk:"Spustiť po prihlásení",.de:"Bei Anmeldung starten",.fr:"Ouvrir à la session",.es:"Iniciar al arrancar",.it:"Avvia al login",.pl:"Uruchom przy logowaniu",.pt:"Iniciar no login",.nl:"Start bij inloggen",.sv:"Starta vid inloggning",.tr:"Girişte başlat",.uk:"Запускати при вході",.ja:"ログイン時に開く",.ko:"로그인 시 열기",.zh:"登录时启动"], en: "Launch at Login") }
    var launchAtLoginDesc: String { t([.cs:"Automaticky spustí LenSMC v horní liště při startu macOS",.sk:"Automaticky spustí LenSMC v hornej lište",.de:"Startet LenSMC automatisch in der Menüleiste",.fr:"Ouvre LenSMC dans la barre des menus au démarrage",.es:"Abre LenSMC en la barra de menús al iniciar",.it:"Avvia LenSMC nella barra dei menu al login",.pl:"Automatycznie uruchamia LenSMC na pasku menu",.pt:"Abre o LenSMC na barra de menus ao iniciar",.nl:"Opent LenSMC automatisch in de menubalk",.sv:"Öppnar LenSMC automatiskt i menyraden",.tr:"macOS başlarken LenSMC'yi menü çubuğunda açar",.uk:"Автоматично запускає LenSMC у рядку меню",.ja:"macOS 起動時にメニューバーで自動起動",.ko:"macOS 시작 시 메뉴 막대에 자동 실행",.zh:"开机自动在菜单栏启动 LenSMC"], en: "Automatically opens LenSMC in the menu bar when macOS starts") }
    var showOSDTitle: String { t([.cs:"Zobrazovat plovoucí HUD",.sk:"Zobrazovať plávajúci HUD",.de:"On-Screen-HUD anzeigen",.fr:"Afficher le HUD à l'écran",.es:"Mostrar avisos HUD",.it:"Mostra HUD su schermo",.pl:"Pokazuj powiadomienia HUD",.pt:"Mostrar HUD na tela",.nl:"Toon HUD-meldingen",.sv:"Visa HUD på skärmen",.tr:"Ekran HUD bildirimini göster",.uk:"Показувати HUD на екрані",.ja:"画面上 HUD を表示",.ko:"화면 HUD 표시",.zh:"显示屏幕 HUD 提示"], en: "Show On-Screen HUD") }
    var showOSDDesc: String { t([.cs:"Zobrazí přeložené oznámení pro podsvícení, Fn+Q, FnLock apod.",.sk:"Zobrazí oznámenie pre podsvietenie, Fn+Q, FnLock.",.de:"Zeigt übersetztes HUD für Licht, Fn+Q, Fn-Sperre.",.fr:"Affiche un overlay traduit pour rétroéclairage, Fn+Q, etc.",.es:"Muestra avisos traducidos para luz, Fn+Q, FnLock.",.it:"Mostra notifiche per retroilluminazione, Fn+Q, Blocco Fn.",.pl:"Wyświetla komunikaty dla podświetlenia, Fn+Q, FnLock.",.pt:"Exibe avisos para luz do teclado, Fn+Q e FnLock.",.nl:"Toont meldingen voor verlichting, Fn+Q en Fn-slot.",.sv:"Visar aviseringar för belysning, Fn+Q och Fn-lås.",.tr:"Aydınlatma, Fn+Q ve FnLock için bildirim gösterir.",.uk:"Показує сповіщення для підсвітки, Fn+Q, FnLock.",.ja:"バックライトや Fn+Q などのオーバーレイを表示します。",.ko:"백라이트, Fn+Q, FnLock 오버레이를 표시합니다.",.zh:"调节背光、Fn+Q、FnLock 时显示提示浮窗。"], en: "Displays localized overlay for keyboard backlight, Fn+Q, FnLock, etc.") }
    var languageTitle: String { t([.cs:"Jazyk aplikace a HUD",.sk:"Jazyk aplikácie a HUD",.de:"App- & HUD-Sprache",.fr:"Langue de l'app et HUD",.es:"Idioma de app y HUD",.it:"Lingua app e HUD",.pl:"Język aplikacji i HUD",.pt:"Idioma do app e HUD",.nl:"Taal van app & HUD",.sv:"Språk för app & HUD",.tr:"Uygulama ve HUD Dili",.uk:"Мова програми та HUD",.ja:"アプリと HUD の言語",.ko:"앱 및 HUD 언어",.zh:"应用与 HUD 语言"], en: "App & HUD Language") }
    var languageDesc: String { t([.cs:"Okamžitě přeloží celé rozhraní i všechna hardwarová oznámení",.sk:"Okamžite preloží celé rozhranie aj oznámenia",.de:"Übersetzt Oberfläche und alle Hardware-HUDs sofort",.fr:"Traduit instantanément toute l'interface et les HUD",.es:"Traduce al instante toda la interfaz y avisos",.it:"Traduce subito tutta l'interfaccia e gli avvisi",.pl:"Natychmiast tłumaczy interfejs i powiadomienia",.pt:"Traduz toda a interface e os avisos na hora",.nl:"Vertaalt direct de hele interface en meldingen",.sv:"Översätter hela gränssnittet och HUD direkt",.tr:"Arayüzü ve tüm HUD bildirimlerini anında çevirir",.uk:"Миттєво перекладає інтерфейс і всі сповіщення",.ja:"画面とすべてのハードウェア通知を即座に翻訳",.ko:"인터페이스와 모든 하드웨어 HUD를 즉시 번역",.zh:"即时切换整个界面和所有硬件提示语言"], en: "Instantly translates the entire interface and all hardware overlays") }
    var diagnosticsTitle: String { t([.cs:"Identita hardwaru a diagnostika",.sk:"Identita hardvéru a diagnostika",.de:"Hardware-Identität & Diagnose",.fr:"Identité matérielle et diagnostic",.es:"Identidad de hardware y diagnóstico",.it:"Identità hardware e diagnostica",.pl:"Identyfikacja sprzętu i diagnostyka",.pt:"Identidade de hardware e diagnóstico",.nl:"Hardware-identiteit & diagnose",.sv:"Hårdvaruidentitet & diagnostik",.tr:"Donanım Kimliği ve Tanılama",.uk:"Обладнання та діагностика",.ja:"ハードウェア情報と診断",.ko:"하드웨어 정보 및 진단",.zh:"硬件信息与诊断"], en: "Hardware Identity & Diagnostics") }
    var copyReport: String { t([.cs:"Kopírovat report",.sk:"Kopírovať report",.de:"Bericht kopieren",.fr:"Copier le rapport",.es:"Copiar informe",.it:"Copia report",.pl:"Kopiuj raport",.pt:"Copiar relatório",.nl:"Kopieer rapport",.sv:"Kopiera rapport",.tr:"Raporu kopyala",.uk:"Копіювати звіт",.ja:"レポートをコピー",.ko:"리포트 복사",.zh:"复制报告"], en: "Copy Report") }
    var copiedLabel: String { t([.cs:"Zkopírováno ✓",.sk:"Skopírované ✓",.de:"Kopiert ✓",.fr:"Copié ✓",.es:"Copiado ✓",.it:"Copiato ✓",.pl:"Skopiowano ✓",.pt:"Copiado ✓",.nl:"Gekopieerd ✓",.sv:"Kopierat ✓",.tr:"Kopyalandı ✓",.uk:"Скопійовано ✓",.ja:"コピー完了 ✓",.ko:"복사됨 ✓",.zh:"已复制 ✓"], en: "Copied ✓") }
    var modelLabel: String { t([.cs:"Detekovaný model",.sk:"Detegovaný model",.de:"Erkanntes Modell",.fr:"Modèle détecté",.es:"Modelo detectado",.it:"Modello rilevato",.pl:"Wykryty model",.pt:"Modelo detectado",.nl:"Gedetecteerd model",.sv:"Upptäckt modell",.tr:"Algılanan Model",.uk:"Виявлена модель",.ja:"検出モデル",.ko:"감지된 모델",.zh:"识别型号"], en: "Detected Model") }
    var detectionMethod: String { t([.cs:"Zdroj detekce",.sk:"Zdroj detekcie",.de:"Erkennungsquelle",.fr:"Source",.es:"Fuente",.it:"Fonte",.pl:"Źródło",.pt:"Fonte",.nl:"Bron",.sv:"Källa",.tr:"Kaynak",.uk:"Джерело",.ja:"検出元",.ko:"감지 출처",.zh:"检测来源"], en: "Detection Source") }
    var driverVersionLabel: String { t([.cs:"Verze kextu",.sk:"Verzia kextu",.de:"Kext-Version",.fr:"Version kext",.es:"Versión kext",.it:"Versione kext",.pl:"Wersja kextu",.pt:"Versão do kext",.nl:"Kext-versie",.sv:"Kext-version",.tr:"Kext Sürümü",.uk:"Версія kext",.ja:"Kext バージョン",.ko:"Kext 버전",.zh:"Kext 版本"], en: "Kext Version") }
    var providerClassLabel: String { "ACPI" }
    var dsdtLabel: String { "DSDT" }
    var pciFingerprintLabel: String { "PCI ID" }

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

    // Updates
    var updatesTitle: String { t([.cs:"Aktualizace",.sk:"Aktualizácie",.de:"Updates",.fr:"Mises à jour",.es:"Actualizaciones",.it:"Aggiornamenti",.pl:"Aktualizacje",.pt:"Atualizações",.nl:"Updates",.sv:"Uppdateringar",.tr:"Güncellemeler",.uk:"Оновлення",.ja:"アップデート",.ko:"업데이트",.zh:"更新"], en: "Updates") }
    var updatesDesc: String { t([.cs:"Zkontroluje nejnovější verzi LenSMC na GitHubu",.sk:"Skontroluje najnovšiu verziu na GitHube",.de:"Prüft GitHub Releases auf neue Versionen",.fr:"Vérifie les dernières versions sur GitHub",.es:"Comprueba la última versión en GitHub",.it:"Controlla l'ultima versione su GitHub",.pl:"Sprawdza najnowszą wersję na GitHubie",.pt:"Verifica a versão mais recente no GitHub",.nl:"Controleert GitHub op nieuwe versies",.sv:"Söker efter senaste version på GitHub",.tr:"GitHub'da en son sürümü kontrol eder",.uk:"Перевіряє останню версію на GitHub",.ja:"GitHub で最新バージョンを確認します",.ko:"GitHub에서 최신 버전을 확인합니다",.zh:"在 GitHub 检查最新版本"], en: "Check GitHub Releases for the latest version of LenSMC") }
    var checkForUpdatesBtn: String { t([.cs:"Zkontrolovat aktualizace",.sk:"Skontrolovať aktualizácie",.de:"Nach Updates suchen",.fr:"Vérifier les mises à jour",.es:"Buscar actualizaciones",.it:"Controlla aggiornamenti",.pl:"Sprawdź aktualizacje",.pt:"Verificar atualizações",.nl:"Zoek updates",.sv:"Sök uppdateringar",.tr:"Güncellemeleri kontrol et",.uk:"Перевірити оновлення",.ja:"アップデートを確認",.ko:"업데이트 확인",.zh:"检查更新"], en: "Check for Updates") }
    var checkingUpdates: String { t([.cs:"Kontroluji...",.sk:"Kontrolujem...",.de:"Suche...",.fr:"Vérification...",.es:"Buscando...",.it:"Controllo...",.pl:"Sprawdzanie...",.pt:"Verificando...",.nl:"Controleren...",.sv:"Söker...",.tr:"Kontrol ediliyor...",.uk:"Перевірка...",.ja:"確認中...",.ko:"확인 중...",.zh:"检查中..."], en: "Checking...") }
    var downloadUpdateBtn: String { t([.cs:"Stáhnout aktualizaci",.sk:"Stiahnuť aktualizáciu",.de:"Update laden",.fr:"Télécharger",.es:"Descargar",.it:"Scarica",.pl:"Pobierz",.pt:"Baixar",.nl:"Download",.sv:"Hämta",.tr:"İndir",.uk:"Завантажити",.ja:"ダウンロード",.ko:"다운로드",.zh:"下载更新"], en: "Download Update") }
    var updateCheckFailed: String { t([.cs:"Kontrola aktualizací se nezdařila",.sk:"Kontrola zlyhala",.de:"Prüfung fehlgeschlagen",.fr:"Échec de vérification",.es:"Error al comprobar",.it:"Controllo non riuscito",.pl:"Błąd sprawdzania",.pt:"Falha ao verificar",.nl:"Controle mislukt",.sv:"Kunde inte söka",.tr:"Kontrol başarısız",.uk:"Помилка перевірки",.ja:"確認に失敗しました",.ko:"확인 실패",.zh:"检查更新失败"], en: "Update check failed") }
    func upToDateText(_ version: String) -> String { "\(t([.cs:"Aktuální verze",.sk:"Aktuálna verzia",.de:"Aktuell",.fr:"À jour",.es:"Actualizado",.it:"Aggiornato",.pl:"Aktualna wersja",.pt:"Atualizado",.nl:"Up-to-date",.sv:"Uppdaterad",.tr:"Güncel",.uk:"Актуальна версія",.ja:"最新バージョン",.ko:"최신 버전",.zh:"已是最新"], en: "You're up to date")) (v\(version))" }
    func updateAvailableText(_ version: String) -> String { "\(t([.cs:"Nová verze",.sk:"Nová verzia",.de:"Update verfügbar",.fr:"Nouvelle version",.es:"Nueva versión",.it:"Nuova versione",.pl:"Nowa wersja",.pt:"Nova versão",.nl:"Nieuwe versie",.sv:"Ny version",.tr:"Yeni sürüm",.uk:"Нова версія",.ja:"新バージョン",.ko:"새 버전",.zh:"新版本可用"], en: "New version available")): v\(version)" }
}

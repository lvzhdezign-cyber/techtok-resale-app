import SwiftUI
import AVFoundation

// MARK: - 1. Distinct Multi-Track Music & SFX Engine

public enum MusicTrack: String, CaseIterable, Codable, Sendable {
    case cheerfulPop = "Весёлый поп"
    case neonArcade = "Неон-драйв"
    case chillMarket = "Чилл-маркет"

    var hint: String {
        switch self {
        case .cheerfulPop: return "Бодрый мажорный перебор — легко и весело"
        case .neonArcade: return "Пульсирующий аркадный грув с басом — для драйва"
        case .chillMarket: return "Плавные мягкие аккорды — спокойно для торга и склада"
        }
    }
}

@MainActor
final class CartoonSoundEngine: ObservableObject {
    static let shared = CartoonSoundEngine()

    @Published var soundEffectsEnabled: Bool = true
    @Published var musicEnabled: Bool = true
    @Published var selectedTrack: MusicTrack = .cheerfulPop

    private var bgmPlayer: AVAudioPlayer?
    private var sfxPlayer: AVAudioPlayer?

    private init() {}

    func configureAudioSession() {
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {}
        #endif
    }

    func switchTrack(_ track: MusicTrack) {
        selectedTrack = track
        bgmPlayer?.stop()
        bgmPlayer = nil
        if musicEnabled {
            startBackgroundMusic()
        }
    }

    func syncMusicState() {
        configureAudioSession()
        if musicEnabled {
            startBackgroundMusic()
        } else {
            stopBackgroundMusic()
        }
    }

    func startBackgroundMusic() {
        guard musicEnabled else { return }
        if bgmPlayer == nil, let wavData = buildDistinctTrackWavData(track: selectedTrack) {
            bgmPlayer = try? AVAudioPlayer(data: wavData)
            bgmPlayer?.numberOfLoops = -1
            bgmPlayer?.volume = 0.22
        }
        if bgmPlayer?.isPlaying == false {
            bgmPlayer?.play()
        }
    }

    func stopBackgroundMusic() {
        bgmPlayer?.stop()
    }

    func playSfx(_ kind: SfxKind) {
        guard soundEffectsEnabled else { return }
        configureAudioSession()
        let data = buildToneWavData(for: kind)
        sfxPlayer = try? AVAudioPlayer(data: data)
        sfxPlayer?.volume = 0.45
        sfxPlayer?.play()
    }

    enum SfxKind {
        case click, coin, spin, win, lose, chat, repair, alert, ai, fun
    }

    private func buildDistinctTrackWavData(track: MusicTrack) -> Data? {
        let sampleRate = 22050
        let duration: Double
        let freqs: [Double]
        let decay: Double
        let usePulse: Bool

        switch track {
        case .cheerfulPop:
            duration = 3.2
            freqs = [523.25, 659.25, 783.99, 1046.50, 880.00, 783.99, 659.25, 783.99]
            decay = 3.6
            usePulse = false
        case .neonArcade:
            duration = 2.8
            freqs = [220.00, 440.00, 293.66, 587.33, 329.63, 659.25, 392.00, 783.99]
            decay = 5.2
            usePulse = true
        case .chillMarket:
            duration = 4.8
            freqs = [261.63, 329.63, 392.00, 493.88, 293.66, 349.23, 440.00, 523.25]
            decay = 1.6
            usePulse = false
        }

        let totalSamples = Int(Double(sampleRate) * duration)
        var samples = [Float](repeating: 0, count: totalSamples)
        let stepSamples = max(1, totalSamples / freqs.count)

        for i in 0..<totalSamples {
            let noteIdx = min(freqs.count - 1, i / stepSamples)
            let localIdx = i % stepSamples
            let env = Float(exp(-Double(localIdx) / Double(stepSamples) * decay))
            let freq = freqs[noteIdx]
            let t = Double(i) / Double(sampleRate)

            let mainWave: Double
            if usePulse {
                let sq = sin(2.0 * .pi * freq * t) >= 0 ? 0.22 : -0.22
                let sub = 0.24 * sin(2.0 * .pi * (freq * 0.5) * t)
                mainWave = sq + sub
            } else if track == .chillMarket {
                let pad1 = 0.22 * sin(2.0 * .pi * freq * t)
                let pad2 = 0.14 * sin(2.0 * .pi * (freq * 1.5) * t)
                mainWave = pad1 + pad2
            } else {
                mainWave = 0.24 * sin(2.0 * .pi * freq * t) + 0.10 * sin(2.0 * .pi * (freq * 2.0) * t)
            }
            samples[i] = Float(mainWave * Double(env))
        }
        return encodeWav(samples: samples, sampleRate: sampleRate)
    }

    private func buildToneWavData(for kind: SfxKind) -> Data {
        let sampleRate = 22050
        let freqs: [Double]
        let noteLen: Double
        switch kind {
        case .click: freqs = [680]; noteLen = 0.055
        case .coin: freqs = [987.77, 1318.51]; noteLen = 0.08
        case .spin: freqs = [440, 554.37, 659.25, 880, 659.25, 1046.50]; noteLen = 0.06
        case .win: freqs = [523.25, 659.25, 783.99, 1046.50, 1318.51]; noteLen = 0.09
        case .lose: freqs = [349.23, 311.13, 261.63]; noteLen = 0.09
        case .chat: freqs = [587.33, 880.00]; noteLen = 0.07
        case .repair: freqs = [392.0, 523.25, 659.25]; noteLen = 0.08
        case .alert: freqs = [330.0, 261.63]; noteLen = 0.10
        case .ai: freqs = [783.99, 1046.50, 1318.51]; noteLen = 0.07
        case .fun: freqs = [659.25, 880.00, 1174.66, 1567.98]; noteLen = 0.065
        }
        let perNote = max(1, Int(Double(sampleRate) * noteLen))
        let totalSamples = perNote * freqs.count
        var samples = [Float](repeating: 0, count: totalSamples)

        for i in 0..<totalSamples {
            let idx = min(freqs.count - 1, i / perNote)
            let local = i % perNote
            let env = Float(1.0 - (Double(local) / Double(perNote)))
            let t = Double(i) / Double(sampleRate)
            samples[i] = Float(sin(2.0 * .pi * freqs[idx] * t) * Double(env) * 0.45)
        }
        return encodeWav(samples: samples, sampleRate: sampleRate)
    }

    private func encodeWav(samples: [Float], sampleRate: Int) -> Data {
        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = UInt32(sampleRate) * UInt32(numChannels) * UInt32(bitsPerSample / 8)
        let blockAlign = numChannels * (bitsPerSample / 8)
        let dataSize = UInt32(samples.count * 2)
        let chunkSize = 36 + dataSize

        var data = Data()
        data.append("RIFF".data(using: .ascii)!)
        data.append(littleEndian: chunkSize)
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!)
        data.append(littleEndian: UInt32(16))
        data.append(littleEndian: UInt16(1))
        data.append(littleEndian: numChannels)
        data.append(littleEndian: UInt32(sampleRate))
        data.append(littleEndian: byteRate)
        data.append(littleEndian: blockAlign)
        data.append(littleEndian: bitsPerSample)
        data.append("data".data(using: .ascii)!)
        data.append(littleEndian: dataSize)

        for s in samples {
            let clamped = max(-1.0, min(1.0, s))
            let val = Int16(clamped * Float(Int16.max))
            data.append(littleEndian: val)
        }
        return data
    }
}

private extension Data {
    mutating func append<T: FixedWidthInteger>(littleEndian value: T) {
        var le = value.littleEndian
        Swift.withUnsafeBytes(of: &le) { append(contentsOf: $0) }
    }
}

// MARK: - 2. Press Animation Style, Glare Overlay & App Icon

struct PressBounceStyle: ButtonStyle {
    var scaleAmount: CGFloat = 0.94

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
            .brightness(configuration.isPressed ? 0.08 : 0.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.62), value: configuration.isPressed)
    }
}

struct GlareHighlightOverlay: View {
    var cornerRadius: CGFloat = 14
    var tint: Color = .white

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: tint.opacity(0.0), location: 0.0),
                .init(color: tint.opacity(0.38), location: 0.24),
                .init(color: tint.opacity(0.06), location: 0.50),
                .init(color: tint.opacity(0.30), location: 0.76),
                .init(color: tint.opacity(0.0), location: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

struct GameAppIconView: View {
    let palette: ThemePalette
    var size: CGFloat = 46

    var body: some View {
        let r = size * 0.27
        ZStack {
            RoundedRectangle(cornerRadius: r, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.14, green: 0.08, blue: 0.34),
                            palette.accent,
                            Color(red: 0.96, green: 0.26, blue: 0.62),
                            palette.gold
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: r, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.92), palette.mint.opacity(0.85), palette.gold.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(1.5, size * 0.045)
                        )
                )

            Circle()
                .fill(palette.mint.opacity(0.28))
                .frame(width: size * 0.68, height: size * 0.68)
                .blur(radius: size * 0.08)

            VStack(spacing: max(1, size * 0.02)) {
                ZStack {
                    Image(systemName: "crown.fill")
                        .font(.system(size: size * 0.22, weight: .black))
                        .foregroundColor(palette.gold)
                        .offset(y: -size * 0.16)
                    Image(systemName: "bolt.shield.fill")
                        .font(.system(size: size * 0.34, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, palette.mint],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                Text("LVZH")
                    .font(.system(size: max(8, size * 0.20), weight: .black, design: .rounded))
                    .tracking(0.6)
                    .foregroundColor(.black)
                    .padding(.horizontal, max(4, size * 0.09))
                    .padding(.vertical, 1)
                    .background(
                        LinearGradient(colors: [palette.gold, palette.mint], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(max(3, size * 0.08))
            }

            GlareHighlightOverlay(cornerRadius: r, tint: .white)
                .frame(width: size, height: size)
        }
        .shadow(color: palette.accent.opacity(0.45), radius: size * 0.14, x: 0, y: size * 0.06)
        .transaction { $0.animation = nil }
    }
}

struct CartoonTermLabel: View {
    let term: String
    let meaning: String
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(term)
                .font(.system(.subheadline, design: .rounded).weight(.black))
                .foregroundColor(palette.textPrimary)
            Text(meaning)
                .font(.system(.caption2, design: .rounded).weight(.semibold))
                .foregroundColor(palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - 3. Enums & Theme

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Тёмный"
    var hint: String { "Меняет фон экрана: светлый день или тёмный неон" }
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неоновый взрыв"
    case cyberCrimson = "Рубиновый бум"
    case aquaSurge = "Бирюзовый неон"
    case mangoSplash = "Манго-поп"
    case limePulse = "Лайм-драйв"
    var hint: String { "Меняет главный цвет кнопок, свечения и акцентов" }
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Мульти-поп"
    case neonCyber = "Неон-аркада"
    case cleanGlass = "Мягкий поп"
    var hint: String { "Стиль рамок и карточек в игре" }
}

public enum PriceTagTheme: String, CaseIterable, Codable, Sendable {
    case emerald = "Изумруд", gold = "Золото", violet = "Неон", ruby = "Рубин"
    case sky = "Небо", lime = "Лайм", coral = "Коралл", sunset = "Закат"

    var bg: Color {
        switch self {
        case .emerald: return Color(red: 0.05, green: 0.72, blue: 0.45)
        case .gold: return Color(red: 1.00, green: 0.76, blue: 0.14)
        case .violet: return Color(red: 0.56, green: 0.24, blue: 0.96)
        case .ruby: return Color(red: 0.92, green: 0.18, blue: 0.36)
        case .sky: return Color(red: 0.10, green: 0.60, blue: 0.98)
        case .lime: return Color(red: 0.48, green: 0.88, blue: 0.18)
        case .coral: return Color(red: 0.98, green: 0.42, blue: 0.28)
        case .sunset: return Color(red: 0.96, green: 0.32, blue: 0.62)
        }
    }

    var fg: Color {
        switch self {
        case .gold, .lime: return .black
        default: return .white
        }
    }
}

public enum CustomEditionBadge: String, CaseIterable, Codable, Sendable {
    case none = "Обычный"
    case lvzhGold = "LVZH GOLD"
    case cyberWave = "CYBER WAVE"
    case proVerified = "LVZH SEAL"
    case turboSticker = "TURBO +10%"
    case megaGlare = "GLARE PRO"
}

public enum BuyCategory: String, CaseIterable, Codable, Sendable {
    case phones = "Телефоны"
    case computers = "Компьютеры"
    case consoles = "Консоли"
    case cars = "Машины"
    case vacuums = "Пылесосы"
    case tablets = "Планшеты"
    case audio = "Аудио и фото"
    case wearables = "Часы и дроны"

    var icon: String {
        switch self {
        case .phones: return "iphone"
        case .computers: return "laptopcomputer"
        case .consoles: return "gamecontroller.fill"
        case .cars: return "car.fill"
        case .vacuums: return "wind"
        case .tablets: return "ipad"
        case .audio: return "headphones"
        case .wearables: return "applewatch"
        }
    }

    var shortHint: String {
        switch self {
        case .phones: return "52 смартфона — быстрый оборот и спрос"
        case .computers: return "52 ноутбука и ПК — крупный чек и мощный апгрейд"
        case .consoles: return "52 консоли и геймпада — стабильный спрос"
        case .cars: return "52 авто — жирный профит и торг"
        case .vacuums: return "52 пылесоса и робота — чистота и сезонность"
        case .tablets: return "52 планшета — экраны, стилусы и работа"
        case .audio: return "52 товара аудио и фото — быстрые лоты"
        case .wearables: return "52 часов, браслета и дрона — трендовые вещи"
        }
    }
}

public enum ItemConditionState: String, CaseIterable, Codable, Sendable {
    case all = "Все", used = "Б/у", newItem = "Новый"
}

public enum WorldDistrict: String, CaseIterable, Codable, Sendable {
    case techHub = "Техно-квартал", autoYard = "Авто-площадка", homeDistrict = "Домашний район", vipPlaza = "VIP-галерея"
}

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде", priceLow = "Дешевле", priceHigh = "Дороже"
}

public enum MarketEvent: String, CaseIterable, Codable, Sendable {
    case phoneRush = "Ажиотаж на телефоны (+14%)"
    case pcBoom = "Бум на компы и консоли (+12%)"
    case autoWave = "Движ на машины (+11%)"
    case cleanSeason = "Сезон чистоты: пылесосы (+13%)"
    case tabletTrend = "Спрос на планшеты (+12%)"
    case gadgetMania = "Мода на аудио, часы и дроны (+13%)"
    case calmWorld = "Ровный день в lvzh_shop"

    var simpleExplain: String {
        switch self {
        case .phoneRush: return "Покупатели охотнее берут телефоны и готовы платить выше"
        case .pcBoom: return "Компьютеры и приставки сейчас дорожают быстрее обычного"
        case .autoWave: return "На авто-площадке высокий спрос на машины"
        case .cleanSeason: return "Пылесосы и роботы-уборщики продаются выгоднее"
        case .tabletTrend: return "Планшеты приносят повышенную выручку"
        case .gadgetMania: return "Наушники, часы и дроны в топе спроса"
        case .calmWorld: return "Цены в обычном ритме без резких скачков"
        }
    }
}

public enum VisualArtworkKind: String, Codable, Sendable {
    case phonePro, laptopPro, consolePad, sportCar, vacuumJet, tabletPro, audioGear, watchDrone
}

struct ThemePalette {
    let isDark: Bool
    let designMode: DesignStyleMode
    let bg: Color
    let card: Color
    let elevatedCard: Color
    let headerTop: Color
    let headerBottom: Color
    let textPrimary: Color
    let textSecondary: Color
    let border: Color
    let accent: Color
    let mint: Color
    let gold: Color

    init(mode: AppThemeMode, preset: CartoonAccentPreset, design: DesignStyleMode) {
        self.isDark = (mode == .dark)
        self.designMode = design

        switch preset {
        case .mintPop:
            self.accent = Color(red: 0.00, green: 0.72, blue: 0.60)
            self.mint = Color(red: 0.24, green: 0.98, blue: 0.82)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.14)
        case .goldRush:
            self.accent = Color(red: 0.95, green: 0.50, blue: 0.06)
            self.mint = Color(red: 1.00, green: 0.85, blue: 0.26)
            self.gold = Color(red: 0.20, green: 0.94, blue: 0.78)
        case .neonViolet:
            self.accent = Color(red: 0.58, green: 0.24, blue: 0.98)
            self.mint = Color(red: 0.34, green: 0.95, blue: 0.92)
            self.gold = Color(red: 1.00, green: 0.74, blue: 0.20)
        case .cyberCrimson:
            self.accent = Color(red: 0.92, green: 0.16, blue: 0.36)
            self.mint = Color(red: 0.26, green: 0.96, blue: 0.85)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.18)
        case .aquaSurge:
            self.accent = Color(red: 0.04, green: 0.62, blue: 0.96)
            self.mint = Color(red: 0.35, green: 0.96, blue: 0.98)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.22)
        case .mangoSplash:
            self.accent = Color(red: 0.98, green: 0.38, blue: 0.16)
            self.mint = Color(red: 1.00, green: 0.82, blue: 0.24)
            self.gold = Color(red: 0.96, green: 0.25, blue: 0.65)
        case .limePulse:
            self.accent = Color(red: 0.26, green: 0.76, blue: 0.16)
            self.mint = Color(red: 0.64, green: 0.98, blue: 0.24)
            self.gold = Color(red: 1.00, green: 0.82, blue: 0.16)
        }

        if mode == .dark {
            self.bg = Color(red: 0.05, green: 0.06, blue: 0.12)
            self.card = Color(red: 0.12, green: 0.14, blue: 0.23)
            self.elevatedCard = Color(red: 0.17, green: 0.20, blue: 0.31)
            self.headerTop = Color(red: 0.06, green: 0.08, blue: 0.18)
            self.headerBottom = Color(red: 0.14, green: 0.20, blue: 0.36)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.72, green: 0.77, blue: 0.86)
            self.border = Color.white.opacity(0.24)
        } else {
            self.bg = Color(red: 0.93, green: 0.96, blue: 1.00)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.97, green: 0.98, blue: 1.00)
            self.headerTop = Color(red: 0.08, green: 0.16, blue: 0.32)
            self.headerBottom = Color(red: 0.05, green: 0.48, blue: 0.58)
            self.textPrimary = Color(red: 0.07, green: 0.10, blue: 0.18)
            self.textSecondary = Color(red: 0.38, green: 0.44, blue: 0.54)
            self.border = Color(red: 0.08, green: 0.11, blue: 0.18).opacity(0.20)
        }
    }
}

public enum LotCondition: String, CaseIterable, Codable, Sendable {
    case broken = "Битый / Ремонт"
    case weakPart = "Села батарея / Узел"
    case dirtyBug = "Грязный / Сбой"
    case good = "Хорошее"
    case refurbished = "Ребилд (восстановлен)"

    public var baseRepairCost: Int {
        switch self {
        case .broken: return 2400
        case .weakPart: return 1200
        case .dirtyBug: return 650
        case .good, .refurbished: return 0
        }
    }

    public var priceMultiplier: Double {
        switch self {
        case .broken: return 0.54
        case .weakPart: return 0.73
        case .dirtyBug: return 0.77
        case .good: return 0.96
        case .refurbished: return 1.17
        }
    }

    var badgeColor: Color {
        switch self {
        case .broken: return Color(red: 0.95, green: 0.22, blue: 0.28)
        case .weakPart: return Color(red: 0.98, green: 0.54, blue: 0.10)
        case .dirtyBug: return Color(red: 0.62, green: 0.30, blue: 0.96)
        case .good: return Color(red: 0.14, green: 0.58, blue: 0.98)
        case .refurbished: return Color(red: 0.05, green: 0.72, blue: 0.46)
        }
    }

    var plainExplanation: String {
        switch self {
        case .broken: return "Есть поломка или трещина — можно починить на складе и продать дороже"
        case .weakPart: return "Слабый аккумулятор или узел — замена поднимет цену"
        case .dirtyBug: return "Запылился или глючит софт — чистка и настройка быстро исправят"
        case .good: return "Рабочий товар без серьёзных проблем"
        case .refurbished: return "Полностью проверен и восстановлен — максимальная цена"
        }
    }
}

public enum NegotiatorStyle: String, CaseIterable, Codable, Sendable {
    case bargainHunter = "Жёсткий перекуп"
    case friendlyPupsik = "Душевный пупсик"
    case pickyBuyer = "Дотошный клиент"
    case hurrier = "Торопыга"
    case collector = "Коллекционер"
    case scammer = "Резкий скамер"

    var plainExplanation: String {
        switch self {
        case .bargainHunter: return "Сильно сбивает цену, любит жёсткий торг"
        case .friendlyPupsik: return "Добрый и весёлый, легко общается и идёт навстречу"
        case .pickyBuyer: return "Задаёт много вопросов про состояние и детали"
        case .hurrier: return "Спешит — мало терпения, если долго тянуть или низко давать"
        case .collector: return "Ценит редкие версии и хороший вид"
        case .scammer: return "Пытается обмануть без оплаты — можно забанить и получить награду"
        }
    }
}

// MARK: - 4. Data Models

public struct GoogleAccountProfile: Codable, Sendable, Equatable {
    public var isSignedIn: Bool
    public var fullName: String
    public var nickname: String
    public var email: String
    public var avatarInitials: String
    public var badgeColorHex: String
    public var cloudSyncEnabled: Bool
    public var isRealUserGoogle: Bool
}

public struct BusinessBranch: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public var name: String
    public let districtName: String
    public let whatItDoes: String
    public var level: Int
    public var staffCount: Int
    public var adLevel: Int
    public var dailyIncome: Int
    public var pendingCash: Int
    public var isOpen: Bool
}

public struct CatalogLotItem: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let category: BuyCategory
    public let brand: String
    public let title: String
    public let spec: String
    public let marketPrice: Int
    public let colorHex: String
    public let secondaryHex: String
    public let artwork: VisualArtworkKind
    public let phoneStory: String
    public let quickCheckNote: String
    public let releaseTag: String
    public let uniqueCode: String

    var accentColor: Color { Color.fromHex(colorHex) }
    var secondaryColor: Color { Color.fromHex(secondaryHex) }
}

public struct SellerProfile: Codable, Sendable {
    public let nickname: String
    public let rating: Double
    public let salesCount: Int
    public let city: String
    public let isScammer: Bool
}

public struct DeliveryInfo: Codable, Sendable {
    public let city: String
    public let streetAddress: String
    public let branchName: String
    public let deliveryFee: Int
    public let statusText: String
}

public struct MarketListing: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public var askPrice: Int
    public var condition: LotCondition
    public var isNewItem: Bool
    let seller: SellerProfile
    public var storyDetail: String
    public var priceTagTheme: PriceTagTheme = .emerald
    public var editionBadge: CustomEditionBadge = .none
    public var isHotDeal: Bool = false
    public var isRareEdition: Bool = false
    public var isChecked: Bool = false
    public var isSold: Bool = false
}

public struct AuctionLot: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public let condition: LotCondition
    public var currentBid: Int
    public let buyNowPrice: Int
    public var isClaimed: Bool = false
}

public struct InventoryLot: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public let buyPrice: Int
    public var spentOnPrep: Int = 0
    public var condition: LotCondition
    public var isNewItem: Bool = false
    public var isPolished: Bool = false
    public var hasBatterySwap: Bool = false
    public var hasGlassOrProtect: Bool = false
    public var hasExtraKit: Bool = false
    public var isBoosted: Bool = false
    public var isInsured: Bool = false
    public var hasGlareWrap: Bool = false
    public var editionBadge: CustomEditionBadge = .none
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    private var badgeMultiplier: Double {
        switch editionBadge {
        case .none: return 1.0
        case .lvzhGold: return 1.07
        case .cyberWave: return 1.06
        case .proVerified: return 1.05
        case .turboSticker: return 1.10
        case .megaGlare: return 1.08
        }
    }

    private var extrasMultiplier: Double {
        1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
            + (hasGlareWrap ? 0.05 : 0.0)
    }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
    }
}

public struct DealRecord: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let title: String
    public let category: BuyCategory
    public let buyPrice: Int
    public let sellPrice: Int
    public let netProfit: Int
    public let partnerName: String
    public let deliveryBranch: String
}

public struct ContractTask: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let title: String
    public let hint: String
    public let rewardMoney: Int
    public let rewardXp: Int
    public var isCompleted: Bool = false
}

public struct LeaderboardEntry: Identifiable, Sendable {
    public let id = UUID()
    public let rank: Int
    public let nickname: String
    public let roleTitle: String
    public let capital: Int
    public let purchasesCount: Int
    public let score: Int
    public let isPlayer: Bool
}

public struct ChatMessage: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let isFromUser: Bool
    public let text: String
    public let time: String
}

public enum ChatKind: Codable, Sendable {
    case buyingFromSeller(listingId: UUID)
    case sellingToBuyer(lotId: UUID)
}

public struct ChatSession: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let kind: ChatKind
    public let title: String
    public let category: BuyCategory
    public var partnerName: String
    public let partnerRating: Double
    public let isScammer: Bool
    public var style: NegotiatorStyle
    public var askingPrice: Int
    public var currentOffer: Int
    public var priceLimit: Int
    public var patience: Int = 5
    public var mood: String = "Спокоен"
    public var safeEscrowEnabled: Bool = true
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
}

public struct SpinHistoryEntry: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let prizeTitle: String
    public let rewardText: String
    public let dayLabel: String
}

public struct AiChatEntry: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let fromUser: Bool
    public let text: String
}

struct SaveSnapshot: Codable {
    var googleAccount: GoogleAccountProfile
    var themeMode: AppThemeMode
    var accentPreset: CartoonAccentPreset
    var designMode: DesignStyleMode
    var musicTrack: MusicTrack
    var selectedDistrict: WorldDistrict
    var selectedCategory: BuyCategory
    var marketEvent: MarketEvent
    var balance: Int
    var safeVault: Int
    var debtAmount: Int
    var totalProfit: Int
    var bestDealProfit: Int
    var purchasesCount: Int
    var spinsCount: Int
    var dailyRouletteClaimedDay: Int
    var rouletteStreak: Int
    var mysteryOpenedCount: Int
    var customBadgeCount: Int
    var miniGamesPlayed: Int
    var funActionsUsed: Int
    var workshopLevel: Int
    var perkEye: Int
    var perkTalk: Int
    var perkRadar: Int
    var xp: Int
    var reputation: Double
    var worldDay: Int
    var bonusClaimed: Bool
    var googleBonusClaimed: Bool
    var aggressiveBargain: Bool
    var hapticsEnabled: Bool
    var phoneAnimationsEnabled: Bool
    var soundEffectsEnabled: Bool
    var musicEnabled: Bool
    var selectedCity: String
    var selectedStreet: String
    var selectedBranch: String
    var bannedNicknames: [String]
    var businessBranches: [BusinessBranch]
    var inventory: [InventoryLot]
    var chats: [ChatSession]
    var dealsHistory: [DealRecord]
    var contracts: [ContractTask]
    var spinHistory: [SpinHistoryEntry]
    var aiHistory: [AiChatEntry]
}

extension Color {
    static func fromHex(_ hex: String) -> Color {
        switch hex.lowercased() {
        case "purple": return Color(red: 0.56, green: 0.24, blue: 0.94)
        case "blue": return Color(red: 0.12, green: 0.48, blue: 0.96)
        case "teal": return Color(red: 0.04, green: 0.68, blue: 0.64)
        case "pink": return Color(red: 0.94, green: 0.24, blue: 0.56)
        case "indigo": return Color(red: 0.26, green: 0.30, blue: 0.88)
        case "red": return Color(red: 0.90, green: 0.18, blue: 0.24)
        case "green": return Color(red: 0.08, green: 0.68, blue: 0.38)
        case "cyan": return Color(red: 0.06, green: 0.72, blue: 0.92)
        case "orange": return Color(red: 0.96, green: 0.48, blue: 0.08)
        case "gold": return Color(red: 0.92, green: 0.68, blue: 0.12)
        case "graphite": return Color(red: 0.24, green: 0.27, blue: 0.34)
        default: return Color(red: 0.14, green: 0.52, blue: 0.96)
        }
    }
}

// MARK: - 5. Studio Product Artwork

struct StudioProductArtworkView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    var editionBadge: CustomEditionBadge = .none
    var hasGlareWrap: Bool = false
    let palette: ThemePalette
    var width: CGFloat = 90
    var height: CGFloat = 108
    var zoomed: Bool = false
    var phoneAnimationsEnabled: Bool = false

    var body: some View {
        let scale: CGFloat = zoomed ? 1.05 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 15 : 18, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            item.accentColor.opacity(palette.isDark ? 0.50 : 0.30),
                            item.secondaryColor.opacity(palette.isDark ? 0.25 : 0.15),
                            palette.card
                        ],
                        center: .topLeading,
                        startRadius: 6,
                        endRadius: max(width, height)
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 15 : 18, style: .continuous)
                        .stroke(
                            editionBadge == .lvzhGold
                                ? palette.gold
                                : (palette.designMode == .neonCyber ? palette.mint : palette.textPrimary.opacity(0.28)),
                            lineWidth: 2
                        )
                )
                .frame(width: width, height: height)

            artworkBody(scale: scale)

            if hasGlareWrap || editionBadge == .megaGlare || zoomed {
                GlareHighlightOverlay(cornerRadius: palette.designMode == .cleanGlass ? 15 : 18, tint: palette.mint)
                    .frame(width: width, height: height)
            }

            VStack {
                HStack {
                    Text(isNewItem ? "НОВЫЙ" : "Б/У")
                        .font(.system(size: 7.5, weight: .black, design: .rounded))
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(isNewItem ? palette.mint : Color.black.opacity(0.80))
                        .foregroundColor(isNewItem ? .black : .white).cornerRadius(5)
                    Spacer()
                    Text(editionBadge == .none ? item.releaseTag : editionBadge.rawValue)
                        .font(.system(size: 6.8, weight: .black, design: .rounded))
                        .padding(.horizontal, 4).padding(.vertical, 2)
                        .background(editionBadge == .lvzhGold ? palette.gold : Color.black.opacity(0.72))
                        .foregroundColor(editionBadge == .lvzhGold ? .black : .white).cornerRadius(4)
                }
                .padding(5)

                Spacer()

                Text(item.brand.uppercased())
                    .font(.system(size: 7, weight: .black, design: .rounded))
                    .tracking(0.6)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color.black.opacity(0.78)).foregroundColor(.white).cornerRadius(5)
                    .padding(.bottom, 5)
            }
            .frame(width: width, height: height)
        }
        .transaction { $0.animation = nil }
    }

    @ViewBuilder
    private func artworkBody(scale: CGFloat) -> some View {
        switch item.artwork {
        case .phonePro: phoneArtwork(scale: scale)
        case .laptopPro: laptopArtwork(scale: scale)
        case .consolePad: consoleArtwork(scale: scale)
        case .sportCar: carArtwork(scale: scale)
        case .vacuumJet: vacuumArtwork(scale: scale)
        case .tabletPro: tabletArtwork(scale: scale)
        case .audioGear: audioArtwork(scale: scale)
        case .watchDrone: watchDroneArtwork(scale: scale)
        }
    }

    @ViewBuilder
    private func phoneArtwork(scale: CGFloat) -> some View {
        let w = min(width * 0.54, height * 0.68) * scale
        let h = height * 0.68 * scale
        let brightScreen = phoneAnimationsEnabled
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor, Color.black.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(brightScreen ? palette.mint : Color.white.opacity(0.35), lineWidth: 1.6))

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.07, green: 0.11, blue: 0.22), item.accentColor.opacity(brightScreen ? 0.55 : 0.30), item.secondaryColor.opacity(0.32)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w - 5, height: h - 5)

            Capsule().fill(Color.black).frame(width: w * 0.34, height: 3.5).offset(y: -h * 0.36)

            VStack(spacing: 2) {
                HStack(spacing: 2) { cameraLens(bright: brightScreen); cameraLens(bright: brightScreen) }
                cameraLens(bright: brightScreen)
            }
            .padding(3.5).background(Color.black.opacity(0.58)).cornerRadius(7)
            .offset(x: -w * 0.14, y: -h * 0.14)

            conditionOverlay(w: w, h: h)
        }
    }

    private func cameraLens(bright: Bool) -> some View {
        Circle()
            .fill(RadialGradient(colors: [bright ? palette.mint : Color.cyan.opacity(0.65), Color.black], center: .center, startRadius: 0.5, endRadius: 4))
            .frame(width: 8, height: 8)
            .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1))
    }

    @ViewBuilder
    private func laptopArtwork(scale: CGFloat) -> some View {
        let w = width * 0.74 * scale
        let h = height * 0.42 * scale
        VStack(spacing: 2) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.08, green: 0.12, blue: 0.22), item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w, height: h)
                Image(systemName: "sparkles").font(.system(size: 12, weight: .bold)).foregroundColor(.white.opacity(0.9))
                conditionOverlay(w: w, h: h)
            }
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Color.gray.opacity(0.7), Color.white.opacity(0.85)], startPoint: .leading, endPoint: .trailing))
                .frame(width: w * 1.1, height: 5.5)
        }
    }

    @ViewBuilder
    private func consoleArtwork(scale: CGFloat) -> some View {
        let s = 50 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: s * 1.2, height: s * 0.82)
            HStack(spacing: 10) {
                Circle().fill(Color.black.opacity(0.75)).frame(width: 10, height: 10)
                Image(systemName: "gamecontroller.fill").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                VStack(spacing: 2) {
                    Circle().fill(palette.mint).frame(width: 4.5, height: 4.5)
                    Circle().fill(palette.gold).frame(width: 4.5, height: 4.5)
                }
            }
        }
    }

    @ViewBuilder
    private func carArtwork(scale: CGFloat) -> some View {
        let w = width * 0.76 * scale
        VStack(spacing: -3) {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w * 0.64, height: 19 * scale)
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(LinearGradient(colors: [item.accentColor, Color.black.opacity(0.65)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: w, height: 19 * scale)
                HStack {
                    Circle().fill(palette.gold).frame(width: 5.5, height: 5.5).padding(.leading, 5)
                    Spacer()
                    Circle().fill(Color.red).frame(width: 5.5, height: 5.5).padding(.trailing, 5)
                }
                .frame(width: w)
            }
            HStack(spacing: w * 0.42) {
                Circle().fill(Color.black).frame(width: 12, height: 12)
                Circle().fill(Color.black).frame(width: 12, height: 12)
            }
        }
    }

    @ViewBuilder
    private func vacuumArtwork(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [item.accentColor, item.secondaryColor], center: .center, startRadius: 3, endRadius: 27 * scale))
                .frame(width: 50 * scale, height: 50 * scale)
            Image(systemName: "tornado").font(.system(size: 21 * scale, weight: .black)).foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func tabletArtwork(scale: CGFloat) -> some View {
        let w = width * 0.62 * scale
        let h = height * 0.68 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
            Image(systemName: "pencil.tip.crop.circle.fill").font(.system(size: 18 * scale)).foregroundColor(palette.mint)
            conditionOverlay(w: w, h: h)
        }
    }

    @ViewBuilder
    private func audioArtwork(scale: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 52 * scale, height: 46 * scale)
            Image(systemName: "headphones").font(.system(size: 22 * scale, weight: .black)).foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func watchDroneArtwork(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 50 * scale, height: 50 * scale)
            Image(systemName: "sparkles.tv.fill").font(.system(size: 20 * scale, weight: .black)).foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func conditionOverlay(w: CGFloat, h: CGFloat) -> some View {
        if condition == .broken {
            Path { p in
                p.move(to: CGPoint(x: w * 0.72, y: h * 0.12))
                p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.56))
                p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.84))
            }
            .stroke(Color.white.opacity(0.95), lineWidth: 1.8)
            .frame(width: w - 6, height: h - 6)
        } else if condition == .dirtyBug {
            Circle().fill(Color.brown.opacity(0.45)).frame(width: 12, height: 12).offset(x: w * 0.14, y: h * 0.14)
        } else if condition == .refurbished || isNewItem {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 11, weight: .bold)).foregroundColor(palette.mint).offset(x: w * 0.20, y: h * 0.24)
        }
    }
}

// MARK: - 6. ViewModel (40% Win / 60% Loss Roulette, 52+ Items Per Tab, All-Topic AI)

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_clean_v24"

    @Published public var googleAccount: GoogleAccountProfile = GoogleAccountProfile(
        isSignedIn: false,
        fullName: "Гость lvzh_shop",
        nickname: "lvzh_player",
        email: "Войдите в свой Google-аккаунт",
        avatarInitials: "LV",
        badgeColorHex: "blue",
        cloudSyncEnabled: true,
        isRealUserGoogle: false
    )

    @Published public var themeMode: AppThemeMode = .dark
    @Published public var accentPreset: CartoonAccentPreset = .mintPop
    @Published public var designMode: DesignStyleMode = .cartoonPop
    @Published public var musicTrack: MusicTrack = .cheerfulPop
    @Published public var selectedDistrict: WorldDistrict = .techHub
    @Published public var selectedCategory: BuyCategory = .phones
    @Published public var marketEvent: MarketEvent = .phoneRush

    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var onlyRareDeals: Bool = false
    @Published public var conditionFilter: ItemConditionState = .all
    @Published public var minPriceFilterText: String = ""
    @Published public var maxPriceFilterText: String = ""

    @Published public var aggressiveBargain: Bool = false
    @Published public var hapticsEnabled: Bool = true
    @Published public var phoneAnimationsEnabled: Bool = false
    @Published public var soundEffectsEnabled: Bool = true
    @Published public var musicEnabled: Bool = true

    @Published public var selectedCity: String = "Киев"
    @Published public var selectedStreet: String = "ул. Саксаганского, 42"
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (350 грн)"

    @Published public var balance: Int = 95000
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var totalProfit: Int = 0
    @Published public var bestDealProfit: Int = 0
    @Published public var purchasesCount: Int = 0
    @Published public var spinsCount: Int = 0
    @Published public var dailyRouletteClaimedDay: Int = 0
    @Published public var rouletteStreak: Int = 0
    @Published public var mysteryOpenedCount: Int = 0
    @Published public var customBadgeCount: Int = 0
    @Published public var miniGamesPlayed: Int = 0
    @Published public var funActionsUsed: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var perkEye: Int = 1
    @Published public var perkTalk: Int = 1
    @Published public var perkRadar: Int = 1
    @Published public var xp: Int = 0
    @Published public var reputation: Double = 4.9
    @Published public var worldDay: Int = 1
    @Published public var onlinePlayersCount: Int = 148
    @Published public var bonusClaimed: Bool = false
    @Published public var googleBonusClaimed: Bool = false

    @Published public var searchText: String = ""
    @Published public var bannedNicknames: [String] = []

    @Published public var businessBranches: [BusinessBranch] = []
    @Published public var catalog: [CatalogLotItem] = []
    @Published public var listings: [MarketListing] = []
    @Published public var auctionLots: [AuctionLot] = []
    @Published public var inventory: [InventoryLot] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var contracts: [ContractTask] = []
    @Published public var spinHistory: [SpinHistoryEntry] = []
    @Published public var aiHistory: [AiChatEntry] = []
    @Published public var bannerMessage: String? = nil

    public let cities = ["Киев", "Львов", "Одесса", "Днепр", "Харьков"]
    public let streets = ["ул. Саксаганского, 42", "пр. Победы, 18", "ул. Большая Васильковская, 91", "ул. Дерибасовская, 12", "пр. Свободы, 24"]
    public let branches = [
        "Отделение №14 • lvzh_shop (350 грн)",
        "Почтомат №7 • Центральный (200 грн)",
        "Авто-бокс №3 • Складской (600 грн)",
        "Точка выдачи lvzh_hub (250 грн)"
    ]

    public var activeDisplayName: String {
        let nick = googleAccount.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return nick.isEmpty ? googleAccount.fullName : nick
    }

    public var level: Int { 1 + (xp / 150) }
    public var levelTitle: String {
        switch level {
        case 1: return "Новичок lvzh_shop"
        case 2: return "Районный предприниматель"
        case 3: return "Мастер торга и бизнеса"
        case 4: return "Акула lvzh_shop"
        case 5: return "Владелец сети lvzh"
        default: return "Магнат мира lvzh_shop"
        }
    }

    public var currentDeliveryFee: Int {
        let baseFee: Int
        if selectedBranch.contains("600") { baseFee = 600 }
        else if selectedBranch.contains("350") { baseFee = 350 }
        else if selectedBranch.contains("250") { baseFee = 250 }
        else { baseFee = 200 }
        let discount = min(0.5, Double(perkRadar - 1) * 0.12)
        return max(100, Int(Double(baseFee) * (1.0 - discount) / 50) * 50)
    }

    public var businessPendingTotal: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + $1.pendingCash }
    }

    public var businessValuation: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + ($1.level * 18000) + ($1.adLevel * 5000) }
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue + businessValuation + businessPendingTotal - debtAmount
    }

    public var leaderboard: [LeaderboardEntry] {
        let rivals: [(String, String, Int, Int)] = [
            ("lvzh_prime", "Создатель империи", 175000 + worldDay * 5200, 16 + worldDay),
            ("kira_pro", "Сеть гаджетов", 112000 + worldDay * 3400, 11 + worldDay),
            ("auto_max", "Авто-бизнес", 136000 + worldDay * 3800, 9 + worldDay),
            ("pupsik_torg", "Точка у парка", 64000 + worldDay * 1900, 7 + worldDay),
            ("clean_boss", "Сервис чистоты", 49000 + worldDay * 1500, 5 + worldDay),
            ("denis_start", "Первый ларёк", 32000 + worldDay * 950, 3 + worldDay)
        ]

        let playerDisplayName = "@\(activeDisplayName) (Вы)"
        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append((playerDisplayName, levelTitle, netWorth, purchasesCount, true))

        let sorted = all.sorted { ($0.2 + ($0.3 * 4500)) > ($1.2 + ($1.3 * 4500)) }

        return sorted.enumerated().map { idx, row in
            LeaderboardEntry(
                rank: idx + 1,
                nickname: row.0,
                roleTitle: row.1,
                capital: row.2,
                purchasesCount: row.3,
                score: row.2 + (row.3 * 4500),
                isPlayer: row.4
            )
        }
    }

    private func eventMultiplier(for item: CatalogLotItem) -> Double {
        switch marketEvent {
        case .phoneRush: return item.category == .phones ? 1.14 : 1.0
        case .pcBoom: return (item.category == .computers || item.category == .consoles) ? 1.12 : 1.0
        case .autoWave: return item.category == .cars ? 1.11 : 1.0
        case .cleanSeason: return item.category == .vacuums ? 1.13 : 1.0
        case .tabletTrend: return item.category == .tablets ? 1.12 : 1.0
        case .gadgetMania: return (item.category == .audio || item.category == .wearables) ? 1.13 : 1.0
        case .calmWorld: return 1.0
        }
    }

    public func adjustedMarketPrice(for item: CatalogLotItem) -> Int {
        Int(Double(item.marketPrice) * eventMultiplier(for: item))
    }

    public func effectiveRepairCost(for condition: LotCondition) -> Int {
        guard condition.baseRepairCost > 0 else { return 0 }
        let discount = max(0.50, 1.0 - Double(workshopLevel - 1) * 0.10)
        return max(250, Int(Double(condition.baseRepairCost) * discount / 50) * 50)
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let topPrice = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.refurbished.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition) - currentDeliveryFee
    }

    private func buildFiftyPlusCatalog() -> [CatalogLotItem] {
        let catSpecs: [(BuyCategory, VisualArtworkKind, [(String, String, String, Int, String, String)])] = [
            (.phones, .phonePro, [
                ("Apple", "iPhone 16 Pro Max", "256 ГБ • Титан", 54000, "gold", "graphite"),
                ("Apple", "iPhone 15 Pro", "128 ГБ • Blue Titanium", 38500, "indigo", "cyan"),
                ("Apple", "iPhone 14 Plus", "256 ГБ • Midnight", 31000, "blue", "purple"),
                ("Apple", "iPhone 13 Pro", "256 ГБ • 120Hz", 27500, "blue", "teal"),
                ("Samsung", "Galaxy S24 Ultra", "512 ГБ • S-Pen AI", 44000, "teal", "gold"),
                ("Samsung", "Galaxy S23+", "256 ГБ • Phantom Black", 29000, "blue", "graphite"),
                ("Google", "Pixel 8 Pro", "256 ГБ • Tensor G3", 26500, "cyan", "indigo"),
                ("Google", "Pixel 9 Pro XL", "512 ГБ • Gemini AI", 46000, "purple", "pink"),
                ("Xiaomi", "Xiaomi 14 Ultra", "16/512 ГБ • Leica", 36000, "graphite", "orange"),
                ("OnePlus", "OnePlus 12", "16/512 ГБ • 100W", 28500, "red", "gold")
            ]),
            (.computers, .laptopPro, [
                ("Apple", "MacBook Pro 14 M3", "16/512 ГБ • Space Black", 64000, "graphite", "indigo"),
                ("Apple", "MacBook Air M2", "16/256 ГБ • Midnight", 39000, "blue", "cyan"),
                ("ASUS", "ROG Zephyrus G16", "RTX 4070 • OLED 240Hz", 59000, "red", "purple"),
                ("Lenovo", "Legion Pro 5i", "RTX 4060 • 32 ГБ RAM", 51000, "blue", "gold"),
                ("HP", "Victus 16 Gaming", "RX 7600M • 144Hz", 33000, "cyan", "blue"),
                ("Dell", "XPS 15 Creator", "i7 • 32 ГБ • 1 ТБ SSD", 56000, "indigo", "teal"),
                ("Acer", "Predator Helios Neo", "RTX 4070 • QHD", 54500, "teal", "purple"),
                ("MSI", "Stealth 14 Studio", "RTX 4060 • 1.7 кг", 48000, "pink", "indigo"),
                ("Huawei", "MateBook X Pro", "Ultra 9 • OLED Touch", 47000, "cyan", "graphite"),
                ("Apple", "Mac mini M4 Pro", "24/512 ГБ • Desktop", 45000, "graphite", "mint")
            ]),
            (.consoles, .consolePad, [
                ("Sony", "PlayStation 5 Pro", "2 ТБ • PSSR 4K", 31500, "blue", "cyan"),
                ("Sony", "PlayStation 5 Slim", "1 ТБ • Disc Drive", 21500, "blue", "indigo"),
                ("Microsoft", "Xbox Series X 1TB", "4K 120FPS • Carbon", 20500, "green", "graphite"),
                ("Microsoft", "Xbox Series S 1TB", "Robot White • SSD", 13500, "teal", "cyan"),
                ("Nintendo", "Switch OLED Model", "7\" OLED • Neon Joy-Con", 12500, "red", "blue"),
                ("Valve", "Steam Deck OLED", "512 ГБ • HDR 90Hz", 24000, "purple", "orange"),
                ("ASUS", "ROG Ally X", "24 ГБ • 1 ТБ SSD", 32500, "red", "gold"),
                ("Sony", "PS Portal Remote", "8\" FHD • Wi-Fi Play", 9500, "blue", "cyan"),
                ("Sony", "DualSense Edge", "Pro Controller + Кейс", 8200, "indigo", "pink"),
                ("8BitDo", "Arcade Stick Pro", "Wireless • Retro Edition", 5400, "orange", "gold")
            ]),
            (.cars, .sportCar, [
                ("BMW", "BMW M340i xDrive", "3.0 TwinPower • Полный", 340000, "blue", "cyan"),
                ("Audi", "Audi S5 Sportback", "3.0 TFSI • Quattro", 295000, "red", "graphite"),
                ("Mercedes", "Mercedes C300 AMG", "2.0 Turbo • 9G-Tronic", 275000, "indigo", "blue"),
                ("Volkswagen", "Golf R Mk8", "2.0 TSI • 320 л.с.", 230000, "cyan", "blue"),
                ("Porsche", "Cayenne Coupé S", "V6 Turbo • Sport Chrono", 460000, "gold", "red"),
                ("Tesla", "Model 3 Performance", "Dual Motor • AWD", 245000, "teal", "cyan"),
                ("Mazda", "MX-5 RF Club", "2.0 Skyactiv • Кабрио", 165000, "red", "orange"),
                ("Hyundai", "Elantra N Line", "1.6 T-GDI • DCT", 148000, "blue", "pink"),
                ("Toyota", "GR86 Coupe", "2.4 Boxer • RWD", 210000, "orange", "red"),
                ("Ford", "Mustang EcoBoost", "2.3 Turbo • Sport Mode", 195000, "indigo", "gold")
            ]),
            (.vacuums, .vacuumJet, [
                ("Dyson", "Dyson V15 Detect", "Лазер • 240 AW", 24500, "purple", "gold"),
                ("Dyson", "Dyson V12 Slim", "Лёгкий • Анти-запутывание", 19500, "teal", "purple"),
                ("Roborock", "Roborock S8 MaxV", "Лидар • Мойка + База", 32000, "blue", "cyan"),
                ("Dreame", "Dreame X40 Ultra", "12 000 Па • Авто-сушка", 34500, "gold", "teal"),
                ("Xiaomi", "Vacuum X20+", "Авто-станция • LDS", 16500, "cyan", "blue"),
                ("Philips", "AquaTrio Cordless", "Влажная + Сухая чистка", 18000, "blue", "green"),
                ("Kärcher", "WD 6 P Premium", "Мощный хозяйственный", 11500, "gold", "graphite"),
                ("iRobot", "Roomba j7+", "Распознавание препятствий", 21000, "orange", "indigo"),
                ("Tineco", "Floor ONE S7 Pro", "Умный моющий пылесос", 22500, "teal", "cyan"),
                ("Bosch", "Unlimited 7 ProHygienic", "Гибкая трубка • 2 АКБ", 15000, "green", "blue")
            ]),
            (.tablets, .tabletPro, [
                ("Apple", "iPad Pro 13 M4", "256 ГБ • Tandem OLED", 49500, "purple", "cyan"),
                ("Apple", "iPad Air 11 M2", "256 ГБ • Wi-Fi", 29500, "blue", "pink"),
                ("Apple", "iPad mini 7 A17", "128 ГБ • Компактный", 22500, "teal", "blue"),
                ("Samsung", "Galaxy Tab S9 Ultra", "14.6\" AMOLED • S-Pen", 42000, "indigo", "purple"),
                ("Samsung", "Galaxy Tab S9 FE+", "12.4\" • 8/128 ГБ", 21500, "green", "teal"),
                ("Lenovo", "Tab P12 Pro", "12.6\" AMOLED • 120Hz", 19500, "cyan", "indigo"),
                ("Xiaomi", "Pad 6S Pro 12.4", "144Hz • 120W Charge", 23000, "orange", "gold"),
                ("Huawei", "MatePad Pro 13.2", "OLED PaperMatte", 31000, "purple", "blue"),
                ("OnePlus", "Pad Pro", "3K 144Hz • Snapdragon", 24500, "red", "orange"),
                ("Microsoft", "Surface Pro 10", "Touchscreen • 16/512 ГБ", 46500, "blue", "cyan")
            ]),
            (.audio, .audioGear, [
                ("Apple", "AirPods Max USB-C", "ANC • Spatial Audio", 18500, "pink", "purple"),
                ("Apple", "AirPods Pro 2 USB-C", "MagSafe • Адаптивный ANC", 8900, "cyan", "blue"),
                ("Sony", "WH-1000XM5", "Топ ANC • 30ч работы", 11500, "graphite", "teal"),
                ("Bose", "QuietComfort Ultra", "Immersive Audio", 12800, "indigo", "pink"),
                ("JBL", "PartyBox Stage 320", "240W • Мощный звук", 19500, "orange", "red"),
                ("Marshall", "Stanmore III", "Ретро-колонка • Bluetooth 5.2", 12200, "gold", "graphite"),
                ("Sonos", "Era 300 Spatial", "Dolby Atmos Speaker", 15400, "teal", "cyan"),
                ("Sony", "FX30 Cinema Line", "4K 120p • Камера", 68000, "red", "indigo"),
                ("Fujifilm", "X100VI Compact", "40 МП • APS-C", 64000, "green", "gold"),
                ("Shure", "SM7dB Podcast Mic", "Студийный микрофон", 14200, "purple", "orange")
            ]),
            (.wearables, .watchDrone, [
                ("DJI", "Mini 4 Pro Fly More", "4K/60HDR • 3 АКБ", 33000, "cyan", "green"),
                ("DJI", "Avata 2 FPV Combo", "Полётный комплект", 39000, "orange", "red"),
                ("Apple", "Watch Ultra 2", "49 мм • Титан • GPS", 29000, "orange", "gold"),
                ("Apple", "Watch Series 10", "46 мм • Тонкий корпус", 16500, "pink", "blue"),
                ("Samsung", "Galaxy Watch Ultra", "47 мм • LTE • Титан", 21500, "teal", "orange"),
                ("Garmin", "Fenix 7 Pro Solar", "Сапфир • Фонарик", 27500, "green", "graphite"),
                ("DJI", "Action 4 Adventure", "Экшн-камера 4K/120", 14500, "blue", "cyan"),
                ("Insta360", "X4 8K 360°", "Панорамная камера", 18500, "purple", "pink"),
                ("Meta", "Ray-Ban Smart Glasses", "Камера + Аудио", 13800, "indigo", "cyan"),
                ("Oura", "Ring Gen 4 Stealth", "Умное кольцо сна", 12900, "graphite", "gold")
            ])
        ]

        let editions = ["Обычный", "LVZH-EDITION", "PRO-VER", "TURBO", "PLUS", "X-SERIES"]
        var result: [CatalogLotItem] = []

        for (cat, art, baseList) in catSpecs {
            for idx in 0..<52 {
                let template = baseList[idx % baseList.count]
                let packNum = (idx / baseList.count) + 1
                let suffix = packNum == 1 ? "" : " #\(packNum)"
                let priceDelta = ((idx % 5) - 2) * 700
                let finalPrice = max(3500, template.3 + priceDelta)
                let ed = editions[idx % editions.count]
                let code = "LVZH-\(cat.rawValue.prefix(2).uppercased())-\(100 + idx)"
                let title = "\(template.1)\(suffix)"
                result.append(CatalogLotItem(
                    category: cat,
                    brand: template.0,
                    title: title,
                    spec: "\(template.2) • \(ed)",
                    marketPrice: finalPrice,
                    colorHex: template.4,
                    secondaryHex: template.5,
                    artwork: art,
                    phoneStory: "История: лот \(title) прошёл приёмку в lvzh_shop, серийный код \(code).",
                    quickCheckNote: "Проверка: корпус, питание и основные узлы протестированы.",
                    releaseTag: ed,
                    uniqueCode: code
                ))
            }
        }
        return result
    }

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, salesCount: 38, city: "Мир lvzh_shop • Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, salesCount: 24, city: "Мир lvzh_shop • Парк", isScammer: false),
        SellerProfile(nickname: "clean_master", rating: 5.0, salesCount: 67, city: "Мир lvzh_shop • Дом-квартал", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.8, salesCount: 92, city: "Мир lvzh_shop • Автозона", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.5, salesCount: 3, city: "Мир lvzh_shop • Тёмный угол", isScammer: true)
    ]

    private let buyerPool: [(name: String, scammer: Bool, rating: Double)] = [
        ("pupsik_buyer", false, 4.9),
        ("kira_lvzh", false, 4.9),
        ("roman_torg", false, 4.7),
        ("scam_kid_007", true, 2.4)
    ]

    public var filteredListings: [MarketListing] {
        let minP = Int(minPriceFilterText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
        let maxP = Int(maxPriceFilterText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? Int.max

        let base = listings.filter { item in
            guard !item.isSold && item.item.category == selectedCategory else { return false }
            guard !bannedNicknames.contains(item.seller.nickname) else { return false }

            let matchesCond: Bool
            switch conditionFilter {
            case .all: matchesCond = true
            case .used: matchesCond = !item.isNewItem
            case .newItem: matchesCond = item.isNewItem
            }

            let matchesPrice = (item.askPrice >= minP) && (item.askPrice <= maxP)
            let matchesProfit = !onlyProfitable || (estimatedNetProfit(for: item) > 0)
            let matchesHot = !onlyHotDeals || item.isHotDeal
            let matchesRare = !onlyRareDeals || item.isRareEdition
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.item.title.lowercased().contains(q)
                || item.item.brand.lowercased().contains(q)
                || item.item.uniqueCode.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)

            return matchesCond && matchesPrice && matchesProfit && matchesHot && matchesRare && matchesQuery
        }

        switch sortMode {
        case .smart: return base.sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
        case .priceLow: return base.sorted { $0.askPrice < $1.askPrice }
        case .priceHigh: return base.sorted { $0.askPrice > $1.askPrice }
        }
    }

    public init() {
        catalog = buildFiftyPlusCatalog()
        if !loadState() {
            setupDefaultBusiness()
            setupContracts()
            setupDefaultAi()
            refreshWorld(showBanner: false)
            persist()
        } else {
            if businessBranches.isEmpty { setupDefaultBusiness() }
            if aiHistory.isEmpty { setupDefaultAi() }
            if listings.isEmpty { refreshWorld(showBanner: false) }
        }
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.selectedTrack = musicTrack
        CartoonSoundEngine.shared.syncMusicState()
    }

    public func syncAudioSettings() {
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.switchTrack(musicTrack)
        persist()
    }

    private func setupDefaultAi() {
        aiHistory = [
            AiChatEntry(fromUser: false, text: "Привет! Я lvzh_AI — универсальный помощник и ИИ мира lvzh_shop. Задавай любые вопросы: про код, идеи, математику, жизнь, науку или про игру и её создателей (@\(activeDisplayName) и Максим)!")
        ]
    }

    public func clearAiHistory() {
        setupDefaultAi()
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func askGameAi(_ rawQuestion: String) {
        let q = rawQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        aiHistory.append(AiChatEntry(fromUser: true, text: q))

        let lower = q.lowercased()
        let reply = composeUniversalReply(for: q, lower: lower)

        aiHistory.append(AiChatEntry(fromUser: false, text: reply))
        persist()
        CartoonSoundEngine.shared.playSfx(.ai)
    }

    private func composeUniversalReply(for q: String, lower: String) -> String {
        // 1. Вопросы про игру и создателей
        if lower.contains("создател") || lower.contains("кто сделал") || lower.contains("автор") || lower.contains("разработчик") || lower.contains("максим") {
            return "Создатели lvzh_shop — @\(activeDisplayName) и Максим! Вместе развиваем мир lvzh_shop, каталоги, склад, рулетку 40/60, сеть бизнеса и торги."
        }
        if lower.contains("создан") || lower.contains("дата") || lower.contains("когда") || lower.contains("верс") {
            return "lvzh_shop создан @\(activeDisplayName) и Максимом (2026). В игре 8 категорий по 52 товара, ребилд и апгрейды на складе, чаты, рулетка, бизнес и таблица лидеров."
        }
        if lower.contains("покупат") || lower.contains("выгод") || lower.contains("лот") || lower.contains("что брать") || lower.contains("играт") || lower.contains("тактик") {
            return "По игре: бери лоты с пометкой «ВЫГОДА» или в состоянии «Битый / Ремонт» и «Села батарея», делай ремонт/ребилд и апгрейды на складе (блик, бейджи, батарея, чистка), продавай в чатах дороже вложений и открывай филиалы бизнеса."
        }

        // 2. Простая арифметика / вычисления
        if let calcResult = tryEvaluateSimpleMath(in: lower) {
            return "Посчитал «\(q)» → \(calcResult). Если нужно разобрать задачу шаг за шагом — напиши условие подробнее!"
        }

        // 3. Программирование и код
        if lower.contains("swift") || lower.contains("код") || lower.contains("баг") || lower.contains("ошибк") || lower.contains("python") || lower.contains("js") || lower.contains("html") || lower.contains("git") {
            return "По теме кода («\(q)»): проверь типы данных и границы массивов/опционалов, локализуй первую ошибку сверху лога и разбей сложную логику на небольшие функции. Скинь фрагмент кода или точный текст ошибки — разберу конкретный пример!"
        }

        // 4. Идеи, проекты и мотивация
        if lower.contains("иде") || lower.contains("стартап") || lower.contains("бизнес") || lower.contains("контент") || lower.contains("видео") || lower.contains("тикток") || lower.contains("tiktok") {
            return "Идеи по запросу «\(q)»: 1) сделай короткий формат «до / после» с наглядным результатом за первые 2 секунды; 2) добавь интерактив или челлендж; 3) упакуй в понятную серию выпусков. Хочешь — накидаю 5 конкретных сценариев под твою нишу."
        }

        // 5. Общие вопросы «что такое / как / почему / зачем / совет»
        if lower.hasPrefix("что такое") || lower.hasPrefix("кто такой") || lower.hasPrefix("что значит") {
            let topic = q.replacingOccurrences(of: "что такое", with: "", options: .caseInsensitive)
                .replacingOccurrences(of: "кто такой", with: "", options: .caseInsensitive)
                .replacingOccurrences(of: "что значит", with: "", options: .caseInsensitive)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let label = topic.isEmpty ? q : topic
            return "Если говорить просто о «\(label)»: это понятие или явление, которое лучше всего понять через суть, пример из практики и главную пользу. Уточни контекст (учёба, техника, бизнес или повседневная жизнь) — объясню подробно!"
        }

        if lower.hasPrefix("почему") || lower.hasPrefix("зачем") {
            return "Отвечая на «\(q)»: обычно здесь работают сразу два фактора — причина самого процесса и практический эффект для результата. Напиши, к какой ситуации это относится, и я разберу по пунктам."
        }

        if lower.contains("привет") || lower.contains("хай") || lower.contains("здаров") || lower.contains("ку") {
            return "Привет, @\(activeDisplayName)! Я lvzh_AI — отвечу на любой вопрос: хоть про код и идеи, хоть про науку, советы или мир lvzh_shop. Что обсудим?"
        }

        return "Отвечаю на «\(q)»: главное — чётко определить цель, выбрать простой первый шаг и проверить результат на практике. Если хочешь более точный ответ (код, расчёт, разбор темы или совет) — уточни детали, я рядом!"
    }

    private func tryEvaluateSimpleMath(in text: String) -> String? {
        let cleaned = text.replacingOccurrences(of: "сколько будет", with: "")
            .replacingOccurrences(of: "посчитай", with: "")
            .replacingOccurrences(of: ",", with: ".")
        let tokens = cleaned.split(whereSeparator: { $0.isWhitespace })
        for i in 0..<tokens.count {
            if i + 2 < tokens.count,
               let a = Double(tokens[i]),
               let b = Double(tokens[i + 2]) {
                let op = tokens[i + 1]
                switch op {
                case "+": return formatNumber(a + b)
                case "-": return formatNumber(a - b)
                case "*", "x", "х": return formatNumber(a * b)
                case "/": return b != 0 ? formatNumber(a / b) : "на ноль делить нельзя"
                default: break
                }
            }
        }
        return nil
    }

    private func formatNumber(_ v: Double) -> String {
        if v.rounded() == v { return "\(Int(v))" }
        return String(format: "%.2f", v)
    }

    public func triggerFunTrick() {
        funActionsUsed += 1
        let bonus = 1200
        balance += bonus
        xp += 15
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: 2...9))
        let tricks = [
            "✨ Турбо-блик активирован! +1 200 грн на удачу и онлайн вырос!",
            "🎉 Счастливый импульс lvzh_shop! +1 200 грн и +15 XP!",
            "🔥 Экспресс-заряд на кассе! +1 200 грн в карман!"
        ]
        bannerMessage = tricks[funActionsUsed % tricks.count]
        persist()
        CartoonSoundEngine.shared.playSfx(.fun)
    }

    public func handleIncomingUrl(_ url: URL) {
        guard url.scheme?.lowercased() == "lvzhshop" else { return }
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let email = comps?.queryItems?.first(where: { $0.name == "email" })?.value ?? ""
        let name = comps?.queryItems?.first(where: { $0.name == "name" })?.value ?? ""
        let nick = comps?.queryItems?.first(where: { $0.name == "nick" })?.value ?? ""
        if !email.isEmpty {
            saveRealGoogleAccount(email: email, name: name, nick: nick)
        } else {
            bannerMessage = "Возврат в lvzh_shop выполнен!"
            CartoonSoundEngine.shared.playSfx(.win)
        }
    }

    public func saveRealGoogleAccount(email: String, name: String, nick: String) {
        let cleanMail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let fallbackName = cleanMail.components(separatedBy: "@").first ?? "Игрок"
        let finalName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallbackName : name.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawNick = nick.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "@", with: "")
        let finalNick = rawNick.isEmpty ? fallbackName.replacingOccurrences(of: ".", with: "_") : rawNick
        let initials = String(finalName.prefix(2)).uppercased()

        googleAccount = GoogleAccountProfile(
            isSignedIn: true,
            fullName: finalName,
            nickname: finalNick,
            email: cleanMail,
            avatarInitials: initials,
            badgeColorHex: "blue",
            cloudSyncEnabled: true,
            isRealUserGoogle: true
        )
        if !googleBonusClaimed {
            googleBonusClaimed = true
            balance += 10000
            xp += 50
            bannerMessage = "Google \(cleanMail) подключён! +10 000 грн"
        } else {
            bannerMessage = "Google \(cleanMail) сохранён (@\(finalNick))"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func signOutGoogle() {
        googleAccount = GoogleAccountProfile(
            isSignedIn: false,
            fullName: "Гость lvzh_shop",
            nickname: googleAccount.nickname,
            email: "Войдите в свой Google-аккаунт",
            avatarInitials: String(googleAccount.nickname.prefix(2)).uppercased(),
            badgeColorHex: "blue",
            cloudSyncEnabled: false,
            isRealUserGoogle: false
        )
        bannerMessage = "Аккаунт Google отключён"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func playQuickFlipMiniGame(guessHigher: Bool) {
        _ = guessHigher
        let cost = 1500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на мини-игру"; return }
        balance -= cost
        miniGamesPlayed += 1
        let roll = Int.random(in: 1...100)
        let won = roll <= 40
        if won {
            let prize = 3200
            balance += prize; totalProfit += (prize - cost); xp += 25
            bannerMessage = "🎯 Повезло (40%): \(roll) — выигрыш +3 200 грн!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
        } else {
            totalProfit -= cost
            bannerMessage = "🎲 Мимо (60%): \(roll) — попробуй ещё!"
            persist()
            CartoonSoundEngine.shared.playSfx(.lose)
        }
    }

    public func openMysteryBox() {
        let cost = 9500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на посылку"; return }
        balance -= cost; mysteryOpenedCount += 1
        let item = catalog.randomElement()!
        let cond: LotCondition = [.good, .refurbished, .weakPart, .broken].randomElement()!
        let isNew = Bool.random()
        xp += 45
        inventory.insert(InventoryLot(item: item, buyPrice: cost, spentOnPrep: 0, condition: cond, isNewItem: isNew, hasGlareWrap: Bool.random(), deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "📦 Выпал \(item.title)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    @discardableResult
    public func spinLuckyWheel(extraBonus: Int = 0, labelPrefix: String = "Колесо удачи") -> (won: Bool, title: String, desc: String) {
        let cost = 2000
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на прокрут"
            return (false, "Не хватает средств", "Нужно \(cost) грн для прокрута")
        }
        balance -= cost
        spinsCount += 1
        let roll = Int.random(in: 1...100)
        let won = roll <= 40

        if won {
            let rewards = [12000, 6500, 4500, 8500]
            let prize = (rewards.randomElement() ?? 6500) + extraBonus
            balance += prize
            totalProfit += (prize - cost)
            xp += 35
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Выигрыш", rewardText: "+\(prize) грн", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "🎉 Выигрыш (40%): +\(prize) грн!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
            return (true, "Выигрыш +\(prize) грн!", "Шанс выигрыша 40% — сегодня повезло!")
        } else {
            totalProfit -= cost
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Проигрыш", rewardText: "-\(cost) грн", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "😅 Проигрыш (60%): барабан не принёс приз (-2 000 грн)"
            persist()
            CartoonSoundEngine.shared.playSfx(.lose)
            return (false, "Проигрыш (-2 000 грн)", "Шанс выигрыша 40%, проигрыша 60% — попробуй в другой раз")
        }
    }

    public func rerollListingPriceTag(listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }) else { return }
        let all = PriceTagTheme.allCases
        let currentIdx = all.firstIndex(of: listings[idx].priceTagTheme) ?? 0
        let nextTheme = all[(currentIdx + 1) % all.count]
        listings[idx].priceTagTheme = nextTheme
        bannerMessage = "Ценник: \(nextTheme.rawValue)"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func setupDefaultBusiness() {
        businessBranches = [
            BusinessBranch(name: "Шоурум lvzh_shop #1", districtName: "Техно-квартал", whatItDoes: "Главный витринный магазин: приносит ежедневную кассу.", level: 1, staffCount: 1, adLevel: 1, dailyIncome: 2800, pendingCash: 2800, isOpen: true),
            BusinessBranch(name: "Авто-салон lvzh #2", districtName: "Авто-площадка", whatItDoes: "Точка по продаже и оформлению авто с высоким доходом.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 4200, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Чистый сервис lvzh #3", districtName: "Домашний район", whatItDoes: "Сервис чистки и настройки техники для дома.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2500, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "VIP-галерея lvzh #4", districtName: "VIP-галерея", whatItDoes: "Премиальный зал редких гаджетов.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 5500, pendingCash: 0, isOpen: false)
        ]
    }

    public func renameBusinessBranch(_ branchId: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let idx = businessBranches.firstIndex(where: { $0.id == branchId }) else { return }
        businessBranches[idx].name = cleaned
        bannerMessage = "Точка: «\(cleaned)»"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), !businessBranches[idx].isOpen else { return }
        let openCost = 15000
        guard balance >= openCost else { bannerMessage = "Нужно \(openCost) грн"; return }
        balance -= openCost; businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome; xp += 50
        bannerMessage = "Открыта точка «\(businessBranches[idx].name)»!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = businessBranches[idx].level * 8000
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; businessBranches[idx].level += 1; businessBranches[idx].dailyIncome += 1800; xp += 35
        bannerMessage = "Точка ур. \(businessBranches[idx].level)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func hireBranchStaff(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 4000
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; businessBranches[idx].staffCount += 1; businessBranches[idx].dailyIncome += 1000; xp += 25
        bannerMessage = "Нанят сотрудник (+1000/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func boostBranchAds(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 3500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; businessBranches[idx].adLevel += 1; businessBranches[idx].dailyIncome += 950; xp += 25
        bannerMessage = "Реклама запущена (+950/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else { bannerMessage = "В кассах пока 0 грн"; return }
        balance += total; totalProfit += total
        for i in businessBranches.indices { businessBranches[i].pendingCash = 0 }
        xp += 30
        bannerMessage = "Забрано +\(total) грн!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Совершить 2 покупки в lvzh_shop", hint: "Купи любые 2 товара в каталоге или на аукционе", rewardMoney: 3500, rewardXp: 40),
            ContractTask(title: "Забанить скамера по жалобе", hint: "Открой чат со скамером и нажми жалобу", rewardMoney: 4500, rewardXp: 50),
            ContractTask(title: "Заработать +25 000 грн чистого профита", hint: "Продавай товары дороже вложений и собирай кассу бизнеса", rewardMoney: 6500, rewardXp: 75),
            ContractTask(title: "Открыть 1 посылку lvzh", hint: "Нажми «Посылка (9500)» в ленте покупок", rewardMoney: 4000, rewardXp: 45),
            ContractTask(title: "Наклеить особый бейдж на товар", hint: "На складе выбери бейдж для лота", rewardMoney: 3800, rewardXp: 45)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0: if purchasesCount >= 2 { completeContract(at: i) }
            case 1: if bannedNicknames.count >= 1 { completeContract(at: i) }
            case 2: if totalProfit >= 25000 { completeContract(at: i) }
            case 3: if mysteryOpenedCount >= 1 { completeContract(at: i) }
            case 4: if customBadgeCount >= 1 { completeContract(at: i) }
            default: break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Контракт выполнен: +\(contracts[idx].rewardMoney) грн!"
    }

    public func upgradePerk(_ kind: String) {
        let cost = 2500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; xp += 20
        switch kind {
        case "eye": perkEye += 1; bannerMessage = "Осмотр ур. \(perkEye)!"
        case "talk": perkTalk += 1; bannerMessage = "Торг ур. \(perkTalk)!"
        default: perkRadar += 1; bannerMessage = "Доставка ур. \(perkRadar)!"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func resetFilters() {
        conditionFilter = .all; minPriceFilterText = ""; maxPriceFilterText = ""
        onlyProfitable = false; onlyHotDeals = false; onlyRareDeals = false; searchText = ""
        bannerMessage = "Фильтры сброшены"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func claimLvzhDrop() {
        guard !bonusClaimed else { bannerMessage = "Бонус уже получен"; return }
        bonusClaimed = true; balance += 8000; xp += 35
        bannerMessage = "Бонус от lvzh: +8 000 грн!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func moveToSafe(amount: Int) {
        let safe = min(balance, max(0, amount))
        guard safe > 0 else { return }
        balance -= safe; safeVault += safe
        bannerMessage = "В сейф убрано: \(safe) грн"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take; balance += take
        bannerMessage = "Снято из сейфа: \(take) грн"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func takeLoan(amount: Int = 15000) {
        guard debtAmount == 0 else { bannerMessage = "Сначала верни текущий займ"; return }
        balance += amount; debtAmount = Int(Double(amount) * 1.15)
        bannerMessage = "Взят займ \(amount) грн"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func repayLoan() {
        guard debtAmount > 0, balance >= debtAmount else { bannerMessage = "Не хватает средств"; return }
        balance -= debtAmount; debtAmount = 0; xp += 25
        bannerMessage = "Займ погашен!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeWorkshop() {
        let cost = workshopLevel * 4500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; workshopLevel += 1; xp += 50
        refreshContracts()
        bannerMessage = "Мастерская ур. \(workshopLevel)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: -10...18))
        for i in businessBranches.indices where businessBranches[i].isOpen {
            businessBranches[i].pendingCash += businessBranches[i].dailyIncome
        }
        if Bool.random() {
            let all = MarketEvent.allCases
            if let idx = all.firstIndex(of: marketEvent) {
                marketEvent = all[(idx + 1) % all.count]
            }
        }

        let cleanSellers = sellers.filter { !$0.isScammer && !bannedNicknames.contains($0.nickname) }
        let scamSellers = sellers.filter { $0.isScammer && !bannedNicknames.contains($0.nickname) }
        let fallbackClean = cleanSellers.isEmpty ? [sellers[0]] : cleanSellers
        let tagThemes = PriceTagTheme.allCases

        var generated: [MarketListing] = []
        for cat in BuyCategory.allCases {
            let pool = catalog.filter { $0.category == cat }
            for (idx, item) in pool.enumerated() {
                let isNew = (idx % 3 == 0)
                let cond: LotCondition = isNew ? .good : LotCondition.allCases[idx % LotCondition.allCases.count]
                let useScammer = !scamSellers.isEmpty && (idx % 9 == 0)
                let seller = useScammer ? scamSellers[idx % scamSellers.count] : fallbackClean[idx % fallbackClean.count]
                let isHot = (idx % 2 == 0)
                let isRare = (idx % 4 == 0)
                let factor = isHot ? 0.82 : 0.94
                let newMult = isNew ? 1.09 : 1.0
                let ask = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor / 100) * 100)
                let tagTheme = tagThemes[(idx + worldDay) % tagThemes.count]
                generated.append(MarketListing(
                    item: item, askPrice: ask, condition: cond, isNewItem: isNew, seller: seller,
                    storyDetail: "\(item.phoneStory) \(item.quickCheckNote) Код: \(item.uniqueCode).",
                    priceTagTheme: tagTheme, editionBadge: isRare ? .proVerified : .none,
                    isHotDeal: isHot, isRareEdition: isRare
                ))
            }
        }
        listings = generated

        auctionLots = catalog.shuffled().prefix(4).map { item in
            let cond: LotCondition = [.broken, .weakPart, .dirtyBug, .good].randomElement()!
            let startBid = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.72 / 100) * 100)
            let buyNow = max(startBid + 1500, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.94 / 100) * 100)
            return AuctionLot(item: item, condition: cond, currentBid: startBid, buyNowPrice: buyNow)
        }

        if showBanner {
            bannerMessage = "День \(worldDay) в lvzh_shop!"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
        }
    }

    public func placeAuctionBid(_ lotId: UUID, amount: Int) {
        guard let idx = auctionLots.firstIndex(where: { $0.id == lotId }), !auctionLots[idx].isClaimed else { return }
        let total = amount + currentDeliveryFee
        guard balance >= total else { bannerMessage = "Нужно \(total) грн"; return }
        balance -= total; purchasesCount += 1; auctionLots[idx].isClaimed = true; xp += 35
        inventory.insert(InventoryLot(item: auctionLots[idx].item, buyPrice: amount, spentOnPrep: currentDeliveryFee, condition: auctionLots[idx].condition, isNewItem: false, deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "Лот \(auctionLots[idx].item.title) взят!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; listings[idx].isChecked = true
        bannerMessage = "Осмотр пройден: \(listings[idx].item.uniqueCode)"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openSellerChat(for listing: MarketListing) {
        if let existing = chats.first(where: {
            if case .buyingFromSeller(let id) = $0.kind { return id == listing.id && !$0.isClosed }
            return false
        }) {
            bannerMessage = "Чат с @\(existing.partnerName) уже открыт"
            return
        }
        let style: NegotiatorStyle = listing.seller.isScammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let floorPrice = max(1000, Int(Double(listing.askPrice) * 0.86 / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title, category: listing.item.category,
            partnerName: listing.seller.nickname, partnerRating: listing.seller.rating,
            isScammer: listing.seller.isScammer, style: style,
            askingPrice: listing.askPrice, currentOffer: startOffer, priceLimit: floorPrice,
            patience: (style == .hurrier) ? 3 : 5,
            mood: listing.seller.isScammer ? "Мутный" : "На связи",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(isFromUser: true, text: "Привет от @\(activeDisplayName)! По \(listing.item.title) — оффер \(startOffer) грн.", time: nowString()),
                ChatMessage(isFromUser: false, text: "Здарова, @\(activeDisplayName)! Прошу \(listing.askPrice) грн, минимум \(floorPrice) грн.", time: nowString())
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Открыт чат с @\(listing.seller.nickname)"
        persist()
        CartoonSoundEngine.shared.playSfx(.chat)
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }), !listings[idx].isSold else { return }
        let totalCost = price + currentDeliveryFee
        guard balance >= totalCost else { bannerMessage = "Нужно \(totalCost) грн"; return }
        balance -= totalCost; purchasesCount += 1; listings[idx].isSold = true; xp += 25
        inventory.insert(InventoryLot(item: listing.item, buyPrice: price, spentOnPrep: currentDeliveryFee, condition: listing.condition, isNewItem: listing.isNewItem, editionBadge: listing.editionBadge, deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "Куплено \(listing.item.title)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func applyEditionBadge(_ badge: CustomEditionBadge, to lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = (badge == .none) ? 0 : 700
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        if cost > 0 { balance -= cost; inventory[idx].spentOnPrep += cost; customBadgeCount += 1; xp += 25 }
        inventory[idx].editionBadge = badge
        if badge == .megaGlare { inventory[idx].hasGlareWrap = true }
        refreshContracts()
        bannerMessage = "Бейдж «\(badge.rawValue)» применён!"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func toggleGlareWrap(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        if inventory[idx].hasGlareWrap {
            inventory[idx].hasGlareWrap = false
            bannerMessage = "Бликовая плёнка снята"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
            return
        }
        let cost = 400
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на блик"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlareWrap = true; xp += 15
        bannerMessage = "Блик нанесён (+5% к цене)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func repairLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = effectiveRepairCost(for: inventory[idx].condition)
        guard cost > 0 else { bannerMessage = "Ремонт не нужен"; return }
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].condition = .refurbished; xp += 35
        bannerMessage = "Отремонтировано за \(cost) грн!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func swapBattery(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId

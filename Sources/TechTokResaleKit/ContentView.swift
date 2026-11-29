import SwiftUI
import AVFoundation

// MARK: - 1. Cartoon Sound & Cheerful Background Music Engine

@MainActor
final class CartoonSoundEngine: ObservableObject {
    static let shared = CartoonSoundEngine()

    @Published var soundEffectsEnabled: Bool = true
    @Published var musicEnabled: Bool = true

    private var bgmPlayer: AVAudioPlayer?
    private var sfxPlayer: AVAudioPlayer?

    private init() {}

    func configureAudioSession() {
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Игнорируем ошибку сессии на симуляторе
        }
        #endif
    }

    func syncMusicState() {
        configureAudioSession()
        if musicEnabled {
            startCheerfulBackgroundMusic()
        } else {
            stopBackgroundMusic()
        }
    }

    func startCheerfulBackgroundMusic() {
        guard musicEnabled else { return }
        if bgmPlayer == nil {
            if let wavData = buildCheerfulLoopWavData() {
                bgmPlayer = try? AVAudioPlayer(data: wavData)
                bgmPlayer?.numberOfLoops = -1
                bgmPlayer?.volume = 0.22
            }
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
        case click
        case coin
        case spin
        case win
        case chat
        case repair
        case alert
    }

    // Генерируем весёлую 4-секундную мелодию в формате WAV (мажорный арпеджио-поп)
    private func buildCheerfulLoopWavData() -> Data? {
        let sampleRate = 22050
        let duration: Double = 4.0
        let totalSamples = Int(Double(sampleRate) * duration)
        let notes: [Double] = [
            523.25, 659.25, 783.99, 1046.50, // C5 E5 G5 C6
            587.33, 739.99, 880.00, 1174.66, // D5 F#5 A5 D6
            659.25, 783.99, 987.77, 1318.51, // E5 G5 B5 E6
            587.33, 783.99, 880.00, 1046.50  // D5 G5 A5 C6
        ]
        var samples = [Float](repeating: 0, count: totalSamples)
        let stepSamples = totalSamples / notes.count

        for i in 0..<totalSamples {
            let noteIdx = min(notes.count - 1, i / stepSamples)
            let localIdx = i % stepSamples
            let env = Float(exp(-Double(localIdx) / Double(stepSamples) * 3.2))
            let freq = notes[noteIdx]
            let t = Double(i) / Double(sampleRate)
            let wave = sin(2.0 * .pi * freq * t) + 0.35 * sin(2.0 * .pi * (freq * 2.0) * t)
            let bassFreq = freq * 0.25
            let bass = 0.28 * sin(2.0 * .pi * bassFreq * t)
            samples[i] = Float((wave * 0.25 + bass) * Double(env))
        }
        return encodeWav(samples: samples, sampleRate: sampleRate)
    }

    private func buildToneWavData(for kind: SfxKind) -> Data {
        let sampleRate = 22050
        let freqs: [Double]
        let noteLen: Double
        switch kind {
        case .click: freqs = [660]; noteLen = 0.06
        case .coin: freqs = [987.77, 1318.51]; noteLen = 0.08
        case .spin: freqs = [440, 554.37, 659.25, 880, 659.25, 880]; noteLen = 0.07
        case .win: freqs = [523.25, 659.25, 783.99, 1046.50]; noteLen = 0.11
        case .chat: freqs = [587.33, 783.99]; noteLen = 0.07
        case .repair: freqs = [392.0, 523.25, 659.25]; noteLen = 0.08
        case .alert: freqs = [330.0, 261.63]; noteLen = 0.12
        }

        let perNote = Int(Double(sampleRate) * noteLen)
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
        data.append(littleEndian: UInt16(1)) // PCM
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

// MARK: - 2. Enums & Cartoon Design Tokens (Zero Unwanted Motion)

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

    var hint: String { "Меняет главный мультяшный цвет кнопок и акцентов" }
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Мульти-поп"
    case neonCyber = "Неон-аркада"
    case cleanGlass = "Мягкий поп"

    var hint: String { "Стиль рамок и карточек в игре" }
}

public enum PriceTagTheme: String, CaseIterable, Codable, Sendable {
    case emerald = "Изумруд"
    case gold = "Золото"
    case violet = "Неон"
    case ruby = "Рубин"
    case sky = "Небо"
    case lime = "Лайм"
    case coral = "Коралл"
    case sunset = "Закат"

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

    var hint: String { "Особая наклейка или гравировка, которая поднимает ценность товара" }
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
        case .phones: return "Смартфоны — быстрая перепродажа и высокий спрос"
        case .computers: return "Ноутбуки и ПК — мощь, экран, охлаждение и крупный чек"
        case .consoles: return "Игровые приставки — стабильный спрос среди геймеров"
        case .cars: return "Автомобили — большие суммы и активный торг"
        case .vacuums: return "Пылесосы и роботы — чистота, фильтры и сезонность"
        case .tablets: return "Планшеты — стилус, яркий экран и работа/учёба"
        case .audio: return "Наушники, колонки и камеры — быстрые лоты"
        case .wearables: return "Смарт-часы, гаджеты и дроны — стильные трендовые вещи"
        }
    }
}

public enum ItemConditionState: String, CaseIterable, Codable, Sendable {
    case all = "Все"
    case used = "Б/у"
    case newItem = "Новый"
}

public enum WorldDistrict: String, CaseIterable, Codable, Sendable {
    case techHub = "Техно-квартал"
    case autoYard = "Авто-площадка"
    case homeDistrict = "Домашний район"
    case vipPlaza = "VIP-галерея"
}

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде"
    case priceLow = "Дешевле"
    case priceHigh = "Дороже"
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
    case phonePro
    case laptopPro
    case consolePad
    case sportCar
    case vacuumJet
    case tabletPro
    case audioGear
    case watchDrone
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
            self.accent = Color(red: 0.00, green: 0.70, blue: 0.58)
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
        }

        if mode == .dark {
            self.bg = Color(red: 0.05, green: 0.06, blue: 0.11)
            self.card = Color(red: 0.12, green: 0.14, blue: 0.22)
            self.elevatedCard = Color(red: 0.17, green: 0.20, blue: 0.29)
            self.headerTop = Color(red: 0.05, green: 0.07, blue: 0.14)
            self.headerBottom = Color(red: 0.12, green: 0.18, blue: 0.30)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.70, green: 0.75, blue: 0.84)
            self.border = Color.white.opacity(0.24)
        } else {
            self.bg = Color(red: 0.94, green: 0.96, blue: 1.00)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.97, green: 0.98, blue: 1.00)
            self.headerTop = Color(red: 0.07, green: 0.16, blue: 0.30)
            self.headerBottom = Color(red: 0.04, green: 0.48, blue: 0.56)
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
        case .broken: return "Есть поломка или трещина — можно починить и продать дороже"
        case .weakPart: return "Слабый аккумулятор или деталь — замена повысит цену"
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

// MARK: - 3. Models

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
    public var editionBadge: CustomEditionBadge = .none
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
        let badgeMult: Double
        switch editionBadge {
        case .none: badgeMult = 1.0
        case .lvzhGold: badgeMult = 1.07
        case .cyberWave: badgeMult = 1.06
        case .proVerified: badgeMult = 1.05
        case .turboSticker: badgeMult = 1.10
        }
        let extras = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extras * newMult * badgeMult)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
        let badgeMult: Double
        switch editionBadge {
        case .none: badgeMult = 1.0
        case .lvzhGold: badgeMult = 1.07
        case .cyberWave: badgeMult = 1.06
        case .proVerified: badgeMult = 1.05
        case .turboSticker: badgeMult = 1.10
        }
        let extras = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * extras * newMult * badgeMult)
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
    public var reaction: String? = nil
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

struct SaveSnapshot: Codable {
    var googleAccount: GoogleAccountProfile
    var themeMode: AppThemeMode
    var accentPreset: CartoonAccentPreset
    var designMode: DesignStyleMode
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

// MARK: - 4. Cartoon Term Helper & Completely Still Product Card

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
                .font(.system(.caption2, design: .rounded).weight(.medium))
                .foregroundColor(palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct StudioProductArtworkView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    var editionBadge: CustomEditionBadge = .none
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
                            item.accentColor.opacity(palette.isDark ? 0.48 : 0.28),
                            item.secondaryColor.opacity(palette.isDark ? 0.24 : 0.14),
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

            Group {
                switch item.artwork {
                case .phonePro:
                    phoneArtwork(scale: scale)
                case .laptopPro:
                    laptopArtwork(scale: scale)
                case .consolePad:
                    consoleArtwork(scale: scale)
                case .sportCar:
                    carArtwork(scale: scale)
                case .vacuumJet:
                    vacuumArtwork(scale: scale)
                case .tabletPro:
                    tabletArtwork(scale: scale)
                case .audioGear:
                    audioArtwork(scale: scale)
                case .watchDrone:
                    watchDroneArtwork(scale: scale)
                }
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
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.45), lineWidth: 1.5))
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
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.5), lineWidth: 1.5))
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
                .overlay(RoundedRectangle(cornerRadius: 6).fill(Color.cyan.opacity(0.45)).frame(width: w * 0.48, height: 10 * scale))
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
                Circle().fill(Color.black).frame(width: 12, height: 12).overlay(Circle().fill(Color.gray.opacity(0.8)).frame(width: 5, height: 5))
                Circle().fill(Color.black).frame(width: 12, height: 12).overlay(Circle().fill(Color.gray.opacity(0.8)).frame(width: 5, height: 5))
            }
        }
    }

    @ViewBuilder
    private func vacuumArtwork(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [item.accentColor, item.secondaryColor], center: .center, startRadius: 3, endRadius: 27 * scale))
                .frame(width: 50 * scale, height: 50 * scale)
                .overlay(Circle().stroke(Color.white.opacity(0.55), lineWidth: 1.5))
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
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color(red: 0.08, green: 0.12, blue: 0.22))
                .frame(width: w - 5, height: h - 5)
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
}import SwiftUI

// MARK: - 5. Daily Roulette & Bonus Tab (Before Settings)

struct DailyRouletteTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    private let wheelPrizes: [(title: String, desc: String, money: Int, xpGain: Int)] = [
        ("Мега-джекпот lvzh", "Крупный куш на баланс и опыт", 15000, 70),
        ("Скидка перекупа", "Бонус на закупку новых лотов", 7500, 35),
        ("Экспресс-доставка", "Возврат затрат на логистику", 4500, 25),
        ("Опыт мастера", "Быстрый рост уровня профиля", 3000, 60),
        ("Турбо-касса", "Усиление кассового потока", 9500, 40),
        ("Счастливый день", "Приятный бонус на старт", 6000, 30)
    ]

    @State private var lastResultTitle: String = "Готова к запуску"
    @State private var lastResultDesc: String = "Крути ежедневную рулетку или быстрый барабан"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Рулетка lvzh_shop")
                                    .font(.system(.title3, design: .rounded).weight(.black))
                                    .foregroundColor(.white)
                                Text("Серия дней: \(vm.rouletteStreak) • День \(vm.worldDay) • Баланс: \(vm.balance) грн")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .foregroundColor(palette.mint)
                            }
                            Spacer()
                            Text("Прокрутов: \(vm.spinsCount)")
                                .font(.system(.caption2, design: .rounded).weight(.black))
                                .padding(.horizontal, 8).padding(.vertical, 5)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(8)
                        }

                        CartoonTermLabel(
                            term: "Ежедневная рулетка (бесплатный шанс раз в игровой день)",
                            meaning: "Даёт бонус деньгами и опытом раз в день + можно крутить за монеты сколько угодно раз",
                            palette: palette
                        )
                    }
                    .padding(14)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .cornerRadius(16)

                    // Static Cartoon Wheel Display (No Jitter)
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    AngularGradient(
                                        colors: [palette.accent, palette.gold, palette.mint, Color.pink, Color.cyan, palette.accent],
                                        center: .center
                                    )
                                )
                                .frame(width: 148, height: 148)
                                .overlay(Circle().stroke(palette.textPrimary.opacity(0.35), lineWidth: 3))

                            Circle()
                                .fill(palette.card)
                                .frame(width: 78, height: 78)
                                .overlay(
                                    VStack(spacing: 1) {
                                        Text("LVZH")
                                            .font(.system(.caption, design: .rounded).weight(.black))
                                            .foregroundColor(palette.accent)
                                        Text("ПРИЗ")
                                            .font(.system(.caption2, design: .rounded).weight(.bold))
                                            .foregroundColor(palette.textSecondary)
                                    }
                                )
                        }

                        Text(lastResultTitle)
                            .font(.system(.headline, design: .rounded).weight(.black))
                            .foregroundColor(palette.textPrimary)
                        Text(lastResultDesc)
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                            .multilineTextAlignment(.center)

                        let canClaimDaily = vm.dailyRouletteClaimedDay != vm.worldDay

                        HStack(spacing: 10) {
                            Button {
                                CartoonSoundEngine.shared.playSfx(.spin)
                                let prize = wheelPrizes.randomElement()!
                                if canClaimDaily {
                                    vm.dailyRouletteClaimedDay = vm.worldDay
                                    vm.rouletteStreak += 1
                                    let dailyBonus = prize.money + 2500
                                    vm.balance += dailyBonus
                                    vm.xp += prize.xpGain + 20
                                    vm.spinsCount += 1
                                    vm.spinHistory.insert(
                                        SpinHistoryEntry(prizeTitle: "Ежедневный: \(prize.title)", rewardText: "+\(dailyBonus) грн", dayLabel: "День \(vm.worldDay)"),
                                        at: 0
                                    )
                                    lastResultTitle = "Ежедневный приз: \(prize.title)"
                                    lastResultDesc = "Получено +\(dailyBonus) грн и +\(prize.xpGain + 20) XP!"
                                    vm.bannerMessage = "Ежедневная рулетка: +\(dailyBonus) грн!"
                                    CartoonSoundEngine.shared.playSfx(.win)
                                } else {
                                    vm.spinLuckyWheel()
                                    lastResultTitle = "Бонусный прокрут"
                                    lastResultDesc = "Ежедневный приз уже забран — крути за 2 000 грн!"
                                }
                            } label: {
                                Text(canClaimDaily ? "Забрать ежедневный приз" : "Ежедневный взят ✓")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(canClaimDaily ? palette.mint : palette.elevatedCard)
                                    .foregroundColor(canClaimDaily ? .black : palette.textSecondary)
                                    .cornerRadius(12)
                            }

                            Button {
                                CartoonSoundEngine.shared.playSfx(.spin)
                                let before = vm.balance
                                vm.spinLuckyWheel()
                                if vm.balance != before {
                                    let prize = wheelPrizes.randomElement()!
                                    vm.spinHistory.insert(
                                        SpinHistoryEntry(prizeTitle: prize.title, rewardText: "Колесо удачи", dayLabel: "День \(vm.worldDay)"),
                                        at: 0
                                    )
                                    lastResultTitle = prize.title
                                    lastResultDesc = prize.desc
                                    CartoonSoundEngine.shared.playSfx(.coin)
                                }
                            } label: {
                                Text("Крутить (2 000)")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(14).background(palette.card)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.border, lineWidth: 2))
                    .cornerRadius(16)

                    // Sound & Cheerful Music Quick Controls
                    VStack(alignment: .leading, spacing: 8) {
                        CartoonTermLabel(
                            term: "Звуки и весёлая фоновая мелодия",
                            meaning: "Включает музыку в фоне и звуковые сигналы при кликах, сделках и рулетке",
                            palette: palette
                        )
                        Toggle("Весёлая фоновая мелодия", isOn: Binding(
                            get: { CartoonSoundEngine.shared.musicEnabled },
                            set: {
                                CartoonSoundEngine.shared.musicEnabled = $0
                                vm.musicEnabled = $0
                                CartoonSoundEngine.shared.syncMusicState()
                            }
                        ))
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(palette.textPrimary)

                        Toggle("Звуки кнопок и монет", isOn: Binding(
                            get: { CartoonSoundEngine.shared.soundEffectsEnabled },
                            set: {
                                CartoonSoundEngine.shared.soundEffectsEnabled = $0
                                vm.soundEffectsEnabled = $0
                                if $0 { CartoonSoundEngine.shared.playSfx(.click) }
                            }
                        ))
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(palette.textPrimary)
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    // Spin History
                    VStack(alignment: .leading, spacing: 8) {
                        CartoonTermLabel(
                            term: "История прокрутов",
                            meaning: "Последние выигрыши из рулетки и колеса удачи",
                            palette: palette
                        )
                        if vm.spinHistory.isEmpty {
                            Text("Прокрутов пока нет — нажми кнопку выше.")
                                .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                        } else {
                            ForEach(vm.spinHistory.prefix(8)) { entry in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entry.prizeTitle).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                        Text(entry.dayLabel).font(.system(.caption2, design: .rounded)).foregroundColor(palette.textSecondary)
                                    }
                                    Spacer()
                                    Text(entry.rewardText).font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.accent)
                                }
                                .padding(8).background(palette.bg).cornerRadius(10)
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)
                }
                .padding(14).padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Рулетка")
        }
    }
}

// MARK: - 6. Real Google Sign-In Sheet (Custom User Gmail + Profile)

struct RealGoogleSignInSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var realEmail: String = ""
    @State private var realName: String = ""
    @State private var realNick: String = ""
    @State private var validationError: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        CartoonTermLabel(
                            term: "Подключение своего Google-аккаунта",
                            meaning: "Введи свой реальный адрес Gmail, имя и ник — они сохранятся в твоём профиле lvzh_shop",
                            palette: palette
                        )
                        if vm.googleAccount.isSignedIn {
                            Text("Сейчас подключён: \(vm.googleAccount.email) (@\(vm.activeDisplayName))")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(palette.mint)
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Твой Gmail").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        TextField("например: ivan.petrov@gmail.com", text: $realEmail)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(palette.textPrimary)
                            .padding(10).background(palette.bg).cornerRadius(10)

                        Text("Твоё имя").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        TextField("Как тебя зовут", text: $realName)
                            .foregroundColor(palette.textPrimary)
                            .padding(10).background(palette.bg).cornerRadius(10)

                        Text("Твой ник в игре").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        TextField("например: lvzh_king", text: $realNick)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(palette.textPrimary)
                            .padding(10).background(palette.bg).cornerRadius(10)

                        if let err = validationError {
                            Text(err)
                                .font(.system(.caption2, design: .rounded).weight(.bold))
                                .foregroundColor(.red)
                        }

                        Button {
                            let cleanMail = realEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                            guard cleanMail.contains("@"), cleanMail.contains(".") else {
                                validationError = "Введи корректный адрес электронной почты (например, name@gmail.com)"
                                CartoonSoundEngine.shared.playSfx(.alert)
                                return
                            }
                            validationError = nil
                            let fallbackName = cleanMail.components(separatedBy: "@").first ?? "Игрок"
                            let finalName = realName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallbackName : realName.trimmingCharacters(in: .whitespacesAndNewlines)
                            let rawNick = realNick.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "@", with: "")
                            let finalNick = rawNick.isEmpty ? fallbackName.replacingOccurrences(of: ".", with: "_") : rawNick
                            let initials = String(finalName.prefix(2)).uppercased()

                            vm.googleAccount = GoogleAccountProfile(
                                isSignedIn: true,
                                fullName: finalName,
                                nickname: finalNick,
                                email: cleanMail,
                                avatarInitials: initials,
                                badgeColorHex: "blue",
                                cloudSyncEnabled: true,
                                isRealUserGoogle: true
                            )
                            if !vm.googleBonusClaimed {
                                vm.googleBonusClaimed = true
                                vm.balance += 10000
                                vm.xp += 50
                                vm.bannerMessage = "Аккаунт \(cleanMail) подключён! Бонус +10 000 грн!"
                            } else {
                                vm.bannerMessage = "Аккаунт \(cleanMail) сохранён (@\(finalNick))"
                            }
                            CartoonSoundEngine.shared.playSfx(.win)
                            dismiss()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "person.crop.circle.badge.checkmark")
                                Text("Сохранить мой Google-аккаунт")
                            }
                            .font(.system(.subheadline, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    if vm.googleAccount.isSignedIn {
                        Button(role: .destructive) {
                            vm.signOutGoogle()
                            CartoonSoundEngine.shared.playSfx(.click)
                            dismiss()
                        } label: {
                            Text("Отключить аккаунт")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(palette.card).cornerRadius(12)
                        }
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Мой Google")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

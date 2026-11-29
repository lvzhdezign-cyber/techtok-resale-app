import SwiftUI

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Чёрный"
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неон"
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case realisticStudio = "Реализм-студия"
    case neonCyber = "Неон-кибер"
    case cleanGlass = "Чистый минимал"
}

public enum ItemConditionState: String, CaseIterable, Codable, Sendable {
    case all = "Все"
    case used = "Б/у"
    case newItem = "Новый"
}

public enum ItemCategory: String, CaseIterable, Codable, Sendable {
    case tech = "Техника"
    case cars = "Машины"
    case vacuums = "Пылесосы"
}

public enum WorldDistrict: String, CaseIterable, Codable, Sendable {
    case techHub = "Техно-квартал"
    case autoYard = "Авто-площадка"
    case homeDistrict = "Домашний район"

    var tagline: String {
        switch self {
        case .techHub: return "Смартфоны, консоли и ноутбуки • быстрый спрос"
        case .autoYard: return "Тачки с пробегом и авто-торг • высокий чек"
        case .homeDistrict: return "Пылесосы и техника для дома • уютный район"
        }
    }
}

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде"
    case priceLow = "Дешевле"
    case priceHigh = "Дороже"
}

public enum MarketEvent: String, CaseIterable, Codable, Sendable {
    case techBoom = "Бум на технику (+12%)"
    case autoWave = "Ажиотаж на машины (+10%)"
    case cleanSeason = "Сезон чистоты: пылесосы в топе"
    case calmWorld = "Спокойный день в lvzh_shop"
}

struct ThemePalette {
    let isDark: Bool
    let designMode: DesignStyleMode
    let bg: Color
    let card: Color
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
            self.accent = Color(red: 0.00, green: 0.68, blue: 0.60)
            self.mint = Color(red: 0.20, green: 0.96, blue: 0.84)
            self.gold = Color(red: 1.00, green: 0.76, blue: 0.16)
        case .goldRush:
            self.accent = Color(red: 0.92, green: 0.52, blue: 0.05)
            self.mint = Color(red: 1.00, green: 0.84, blue: 0.28)
            self.gold = Color(red: 0.20, green: 0.92, blue: 0.78)
        case .neonViolet:
            self.accent = Color(red: 0.54, green: 0.25, blue: 0.95)
            self.mint = Color(red: 0.32, green: 0.94, blue: 0.92)
            self.gold = Color(red: 1.00, green: 0.72, blue: 0.22)
        }

        if mode == .dark {
            self.bg = Color(red: 0.06, green: 0.07, blue: 0.11)
            self.card = Color(red: 0.13, green: 0.15, blue: 0.21)
            self.headerTop = Color(red: 0.04, green: 0.05, blue: 0.09)
            self.headerBottom = Color(red: 0.12, green: 0.15, blue: 0.24)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.68, green: 0.73, blue: 0.80)
            self.border = Color.white.opacity(0.18)
        } else {
            self.bg = Color(red: 0.95, green: 0.96, blue: 0.99)
            self.card = Color.white
            self.headerTop = Color(red: 0.06, green: 0.14, blue: 0.25)
            self.headerBottom = Color(red: 0.04, green: 0.44, blue: 0.50)
            self.textPrimary = Color(red: 0.08, green: 0.11, blue: 0.18)
            self.textSecondary = Color(red: 0.42, green: 0.47, blue: 0.55)
            self.border = Color(red: 0.08, green: 0.11, blue: 0.18).opacity(0.16)
        }
    }
}

public enum LotCondition: String, CaseIterable, Codable, Sendable {
    case broken = "Битый / Ремонт"
    case weakPart = "Слабый узел"
    case dirtyBug = "Грязный / Сбой"
    case good = "Хорошее"
    case refurbished = "После ребилда"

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
        case .refurbished: return 1.16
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

    var wearPercent: Int {
        switch self {
        case .broken: return 42
        case .weakPart: return 64
        case .dirtyBug: return 76
        case .good: return 93
        case .refurbished: return 100
        }
    }

    var diagnosticsText: String {
        switch self {
        case .broken: return "Требуется серьёзный ремонт узла или экрана/кузова"
        case .weakPart: return "Изношен ключевой элемент, под нагрузкой проседает"
        case .dirtyBug: return "Загрязнения и сбои ПО/настроек, нужна чистка"
        case .good: return "Рабочий экземпляр без критичных дефектов"
        case .refurbished: return "Полный ребилд: чистка, тест модулей и настройка"
        }
    }
}

public enum NegotiatorStyle: String, CaseIterable, Codable, Sendable {
    case bargainHunter = "Жёсткий перекуп"
    case friendlyPupsik = "Душевный пупсик"
    case pickyBuyer = "Дотошный клиент"
    case hurrier = "Торопыга"
    case scammer = "Резкий скамер"
}

public struct CatalogLotItem: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let category: ItemCategory
    public let brand: String
    public let title: String
    public let spec: String
    public let marketPrice: Int
    public let demandLabel: String
    public let colorHex: String
    public let symbolName: String
    public let isPhoneShape: Bool
    public let minLevel: Int

    var accentColor: Color {
        Color.fromHex(colorHex)
    }
}

public struct SellerProfile: Codable, Sendable {
    public let nickname: String
    public let rating: Double
    public let reviewsCount: Int
    public let salesCount: Int
    public let city: String
    public let isScammer: Bool
}

public struct DeliveryInfo: Codable, Sendable {
    public let city: String
    public let streetAddress: String
    public let branchName: String
    public let deliveryFee: Int
    public let etaLabel: String
}

public struct MarketListing: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public var askPrice: Int
    public var condition: LotCondition
    public var isNewItem: Bool
    let seller: SellerProfile
    public var descriptionText: String
    public var isHotDeal: Bool = false
    public var isMysteryBox: Bool = false
    public var isChecked: Bool = false
    public var isSold: Bool = false
}

public struct AuctionLot: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public let condition: LotCondition
    public var currentBid: Int
    public let buyNowPrice: Int
    public var bidsCount: Int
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
    public var hasGlassOrProtect: Bool = false
    public var hasExtraKit: Bool = false
    public var isBoosted: Bool = false
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let newBonus = isNewItem ? 1.08 : 1.0
        let bonus = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
        return Int(Double(item.marketPrice) * condition.priceMultiplier * bonus * newBonus)
    }

    public var refurbishedValue: Int {
        let newBonus = isNewItem ? 1.08 : 1.0
        let bonus = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * bonus * newBonus)
    }
}

public struct DealRecord: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let title: String
    public let category: ItemCategory
    public let buyPrice: Int
    public let sellPrice: Int
    public let netProfit: Int
    public let partnerName: String
    public let deliveryBranch: String
}

public struct ContractTask: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let title: String
    public let rewardMoney: Int
    public let rewardXp: Int
    public var isCompleted: Bool = false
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
    public let category: ItemCategory
    public let subtitle: String
    public let partnerName: String
    public let partnerRating: Double
    public let isScammer: Bool
    public let style: NegotiatorStyle
    public var askingPrice: Int
    public var currentOffer: Int
    public var priceLimit: Int
    public var patience: Int = 4
    public var mood: String = "Спокоен"
    public var safeEscrowEnabled: Bool = true
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
}

struct SaveSnapshot: Codable {
    var themeMode: AppThemeMode
    var accentPreset: CartoonAccentPreset
    var designMode: DesignStyleMode
    var selectedDistrict: WorldDistrict
    var selectedCategory: ItemCategory
    var marketEvent: MarketEvent
    var balance: Int
    var safeVault: Int
    var debtAmount: Int
    var totalProfit: Int
    var bestDealProfit: Int
    var workshopLevel: Int
    var xp: Int
    var reputation: Double
    var worldDay: Int
    var bonusClaimed: Bool
    var aggressiveBargain: Bool
    var hapticsEnabled: Bool
    var selectedCity: String
    var selectedStreet: String
    var selectedBranch: String
    var bannedNicknames: [String]
    var inventory: [InventoryLot]
    var chats: [ChatSession]
    var dealsHistory: [DealRecord]
    var contracts: [ContractTask]
}

extension Color {
    static func fromHex(_ hex: String) -> Color {
        switch hex.lowercased() {
        case "purple": return .purple
        case "blue": return .blue
        case "teal": return .teal
        case "pink": return .pink
        case "indigo": return .indigo
        case "red": return .red
        case "green": return .green
        case "cyan": return .cyan
        case "orange": return .orange
        default: return .blue
        }
    }
}

struct RealisticPhotoStage: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    let palette: ThemePalette
    var width: CGFloat = 94
    var height: CGFloat = 108
    var zoomed: Bool = false

    var body: some View {
        let scale: CGFloat = zoomed ? 1.08 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 12 : 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            item.accentColor.opacity(palette.isDark ? 0.38 : 0.24),
                            palette.card,
                            palette.accent.opacity(0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 12 : 16, style: .continuous)
                        .stroke(
                            palette.designMode == .neonCyber
                                ? palette.mint.opacity(0.75)
                                : Color.black.opacity(palette.isDark ? 0.55 : 0.26),
                            lineWidth: palette.designMode == .neonCyber ? 2 : 1.5
                        )
                )
                .frame(width: width, height: height)

            // Студийный блик света
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: width * 0.52, y: 0))
                p.addLine(to: CGPoint(x: width * 0.24, y: height))
                p.addLine(to: CGPoint(x: 0, y: height))
                p.closeSubpath()
            }
            .fill(Color.white.opacity(palette.isDark ? 0.06 : 0.22))
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            if item.isPhoneShape {
                let w = min(width * 0.56, height * 0.76) * scale
                let h = height * 0.80 * scale

                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [item.accentColor, item.accentColor.opacity(0.68), Color.black.opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: w, height: h)
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(Color.white.opacity(0.45), lineWidth: 1.5)
                        )

                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.09, green: 0.13, blue: 0.22), item.accentColor.opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: w - 6, height: h - 6)

                    // Блок камер как на фото
                    HStack(spacing: 3) {
                        Circle().fill(Color.black).frame(width: 9, height: 9)
                            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                        Circle().fill(Color.black).frame(width: 9, height: 9)
                            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                    }
                    .padding(4)
                    .background(Color.black.opacity(0.45))
                    .cornerRadius(8)
                    .offset(x: -w * 0.16, y: -h * 0.24)

                    if condition == .broken {
                        Path { p in
                            p.move(to: CGPoint(x: w * 0.72, y: h * 0.12))
                            p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.38))
                            p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.56))
                            p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.86))
                        }
                        .stroke(Color.white.opacity(0.95), lineWidth: 2)
                        .frame(width: w - 6, height: h - 6)
                    } else if condition == .dirtyBug {
                        Circle()
                            .fill(Color.brown.opacity(0.45))
                            .frame(width: 14, height: 14)
                            .offset(x: w * 0.14, y: h * 0.15)
                    } else if condition == .refurbished || isNewItem {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(palette.mint)
                            .offset(x: w * 0.2, y: h * 0.25)
                    }
                }
            } else {
                VStack(spacing: 5) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [item.accentColor, item.accentColor.opacity(0.65)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44 * scale, height: 44 * scale)
                            .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1.5))

                        Image(systemName: item.symbolName)
                            .font(.system(size: 21 * scale, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text(item.spec)
                        .font(.system(size: 8, weight: .semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.75))
                        .foregroundColor(.white)
                        .cornerRadius(5)
                }
            }

            VStack {
                HStack {
                    Text(isNewItem ? "НОВЫЙ" : "Б/У")
                        .font(.system(size: 8, weight: .black))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(isNewItem ? palette.mint : Color.black.opacity(0.78))
                        .foregroundColor(isNewItem ? .black : .white)
                        .cornerRadius(5)
                    Spacer()
                }
                .padding(5)
                Spacer()
            }
            .frame(width: width, height: height)
        }
    }
}

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_save_v1"

    @Published public var themeMode: AppThemeMode = .light { didSet { saveState() } }
    @Published public var accentPreset: CartoonAccentPreset = .mintPop { didSet { saveState() } }
    @Published public var designMode: DesignStyleMode = .realisticStudio { didSet { saveState() } }
    @Published public var selectedDistrict: WorldDistrict = .techHub { didSet { saveState() } }
    @Published public var selectedCategory: ItemCategory = .tech
    @Published public var marketEvent: MarketEvent = .techBoom { didSet { saveState() } }

    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var conditionFilter: ItemConditionState = .all
    @Published public var minPriceFilterText: String = ""
    @Published public var maxPriceFilterText: String = ""

    @Published public var aggressiveBargain: Bool = false { didSet { saveState() } }
    @Published public var hapticsEnabled: Bool = true { didSet { saveState() } }

    @Published public var selectedCity: String = "Киев" { didSet { saveState() } }
    @Published public var selectedStreet: String = "ул. Саксаганского, 42" { didSet { saveState() } }
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop" { didSet { saveState() } }

    @Published public var balance: Int = 50000 { didSet { saveState() } }
    @Published public var safeVault: Int = 0 { didSet { saveState() } }
    @Published public var debtAmount: Int = 0 { didSet { saveState() } }
    @Published public var totalProfit: Int = 0 { didSet { saveState() } }
    @Published public var bestDealProfit: Int = 0 { didSet { saveState() } }
    @Published public var workshopLevel: Int = 1 { didSet { saveState() } }
    @Published public var xp: Int = 0 { didSet { saveState() } }
    @Published public var reputation: Double = 4.9 { didSet { saveState() } }
    @Published public var worldDay: Int = 1 { didSet { saveState() } }
    @Published public var bonusClaimed: Bool = false { didSet { saveState() } }

    @Published public var searchText: String = ""
    @Published public var bannedNicknames: [String] = [] { didSet { saveState() } }

    @Published public var listings: [MarketListing] = []
    @Published public var auctionLots: [AuctionLot] = []
    @Published public var inventory: [InventoryLot] = [] { didSet { saveState() } }
    @Published public var chats: [ChatSession] = [] { didSet { saveState() } }
    @Published public var dealsHistory: [DealRecord] = [] { didSet { saveState() } }
    @Published public var contracts: [ContractTask] = [] { didSet { saveState() } }
    @Published public var bannerMessage: String? = nil

    public let cities = ["Киев", "Львов", "Одесса", "Днепр", "Харьков"]
    public let streets = ["ул. Саксаганского, 42", "пр. Победы, 18", "ул. Большая Васильковская, 91", "ул. Дерибасовская, 12"]
    public let branches = [
        "Отделение №14 • lvzh_shop (350 грн)",
        "Почтомат №7 • Центральный (200 грн)",
        "Авто-бокс №3 • Складской (600 грн)",
        "Точка выдачи lvzh_hub (250 грн)"
    ]

    public var level: Int { 1 + (xp / 150) }
    public var levelTitle: String {
        switch level {
        case 1: return "Житель lvzh_shop"
        case 2: return "Делец района"
        case 3: return "Мастер торга"
        case 4: return "Король мастерской"
        default: return "Босс мира lvzh_shop"
        }
    }

    public var currentDeliveryFee: Int {
        if selectedBranch.contains("600") { return 600 }
        if selectedBranch.contains("350") { return 350 }
        if selectedBranch.contains("250") { return 250 }
        return 200
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue - debtAmount
    }

    public var avgDealProfit: Int {
        guard !dealsHistory.isEmpty else { return 0 }
        return totalProfit / dealsHistory.count
    }

    private func eventMultiplier(for item: CatalogLotItem) -> Double {
        switch marketEvent {
        case .techBoom: return item.category == .tech ? 1.12 : 1.0
        case .autoWave: return item.category == .cars ? 1.10 : 1.0
        case .cleanSeason: return item.category == .vacuums ? 1.12 : 1.0
        case .calmWorld: return 1.0
        }
    }

    public func adjustedMarketPrice(for item: CatalogLotItem) -> Int {
        Int(Double(item.marketPrice) * eventMultiplier(for: item))
    }

    public func effectiveRepairCost(for condition: LotCondition) -> Int {
        guard condition.baseRepairCost > 0 else { return 0 }
        let discount = max(0.55, 1.0 - Double(workshopLevel - 1) * 0.10)
        return max(250, Int(Double(condition.baseRepairCost) * discount / 50) * 50)
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let topPrice = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.refurbished.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition) - currentDeliveryFee
    }

    public let catalog: [CatalogLotItem] = [
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 11", spec: "128 ГБ • OLED", marketPrice: 12500, demandLabel: "Хит lvzh_shop", colorHex: "purple", symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 12", spec: "128 ГБ • 5G", marketPrice: 16500, demandLabel: "Топ спрос", colorHex: "blue", symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Samsung", title: "Galaxy A54", spec: "128 ГБ • 120Hz", marketPrice: 10500, demandLabel: "Бодрый", colorHex: "teal", symbolName: "apps.iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 14", spec: "128 ГБ • DualCam", marketPrice: 24000, demandLabel: "Хит продаж", colorHex: "pink", symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "MacBook Air M2", spec: "16/256 ГБ • Retina", marketPrice: 38000, demandLabel: "Флагман", colorHex: "indigo", symbolName: "laptopcomputer", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Sony", title: "PlayStation 5 Slim", spec: "1 ТБ • 4K HDR", marketPrice: 21000, demandLabel: "Консоль", colorHex: "purple", symbolName: "gamecontroller.fill", isPhoneShape: false, minLevel: 1),

        CatalogLotItem(category: .cars, brand: "BMW", title: "BMW E46 320i", spec: "2.2 • Механика", marketPrice: 185000, demandLabel: "Драйв", colorHex: "blue", symbolName: "car.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Volkswagen", title: "Golf Mk5 GTI", spec: "2.0 Turbo • DSG", marketPrice: 210000, demandLabel: "Хот-хэтч", colorHex: "red", symbolName: "car.side.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Toyota", title: "Prius Hybrid", spec: "1.8 • Автомат", marketPrice: 195000, demandLabel: "Надёжный", colorHex: "teal", symbolName: "car.2.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Audi", title: "A4 B7 Avant", spec: "2.0 TDI • Wagon", marketPrice: 165000, demandLabel: "Универсал", colorHex: "indigo", symbolName: "car.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Skoda", title: "Octavia A5", spec: "1.6 MPI • Седан", marketPrice: 150000, demandLabel: "Классика", colorHex: "green", symbolName: "car.side.fill", isPhoneShape: false, minLevel: 1),

        CatalogLotItem(category: .vacuums, brand: "Dyson", title: "Dyson V11 Detect", spec: "Беспроводной", marketPrice: 18500, demandLabel: "Топ чистка", colorHex: "purple", symbolName: "wind", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Xiaomi", title: "Robot Vacuum X20", spec: "Робот + база", marketPrice: 16000, demandLabel: "Умный дом", colorHex: "cyan", symbolName: "circle.grid.cross.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Karcher", title: "WD 3 Wet & Dry", spec: "Сухой / Влажный", marketPrice: 6200, demandLabel: "Мощный", colorHex: "orange", symbolName: "sparkles", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Dreame", title: "Dreame L20 Ultra", spec: "Лазер + мытьё", marketPrice: 24500, demandLabel: "Премиум", colorHex: "teal", symbolName: "tornado", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Philips", title: "SpeedPro Max", spec: "Циклонный", marketPrice: 9800, demandLabel: "Лёгкий", colorHex: "blue", symbolName: "fanblades.fill", isPhoneShape: false, minLevel: 1)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, reviewsCount: 34, salesCount: 29, city: "Мир lvzh_shop • Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, reviewsCount: 21, salesCount: 18, city: "Мир lvzh_shop • Парк", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.7, reviewsCount: 19, salesCount: 4, city: "Мир lvzh_shop • Тёмный угол", isScammer: true),
        SellerProfile(nickname: "fake_pay_lvzh", rating: 3.1, reviewsCount: 12, salesCount: 3, city: "Мир lvzh_shop • Барахолка", isScammer: true),
        SellerProfile(nickname: "clean_master", rating: 5.0, reviewsCount: 52, salesCount: 61, city: "Мир lvzh_shop • Дом-квартал", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.6, reviewsCount: 88, salesCount: 112, city: "Мир lvzh_shop • Автозона", isScammer: false)
    ]

    private let buyerPool: [(name: String, scammer: Bool, rating: Double)] = [
        ("pupsik_buyer", false, 4.9),
        ("kira_lvzh", false, 4.8),
        ("scam_kid_007", true, 2.5),
        ("no_prepay_scam", true, 2.9),
        ("roman_torg", false, 4.7),
        ("vika_plus", false, 5.0)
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
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.item.title.lowercased().contains(q)
                || item.item.brand.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)

            return matchesCond && matchesPrice && matchesProfit && matchesHot && matchesQuery
        }

        switch sortMode {
        case .smart: return base.sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
        case .priceLow: return base.sorted { $0.askPrice < $1.askPrice }
        case .priceHigh: return base.sorted { $0.askPrice > $1.askPrice }
        }
    }

    public init() {
        if !loadState() {
            setupContracts()
            refreshWorld(showBanner: false)
            saveState()
        } else if listings.isEmpty {
            refreshWorld(showBanner: false)
        }
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Закрыть первую сделку в lvzh_shop", rewardMoney: 3000, rewardXp: 40),
            ContractTask(title: "Забанить скамера по жалобе", rewardMoney: 3500, rewardXp: 45),
            ContractTask(title: "Заработать +15 000 грн чистого профита", rewardMoney: 5000, rewardXp: 65),
            ContractTask(title: "Прокачать мастерскую до 2 уровня", rewardMoney: 4000, rewardXp: 50)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0: if dealsHistory.count >= 1 { completeContract(at: i) }
            case 1: if bannedNicknames.count >= 1 { completeContract(at: i) }
            case 2: if totalProfit >= 15000 { completeContract(at: i) }
            case 3: if workshopLevel >= 2 { completeContract(at: i) }
            default: break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Контракт готов: +\(contracts[idx].rewardMoney) грн и +\(contracts[idx].rewardXp) XP!"
    }

    public func resetFilters() {
        conditionFilter = .all
        minPriceFilterText = ""
        maxPriceFilterText = ""
        onlyProfitable = false
        onlyHotDeals = false
        searchText = ""
        bannerMessage = "Фильтры сброшены"
    }

    public func switchDistrict(_ district: WorldDistrict) {
        selectedDistrict = district
        switch district {
        case .techHub: selectedCategory = .tech
        case .autoYard: selectedCategory = .cars
        case .homeDistrict: selectedCategory = .vacuums
        }
        refreshWorld(showBanner: false)
        bannerMessage = "Локация мира: \(district.rawValue)"
    }

    public func cycleMarketEvent() {
        let all = MarketEvent.allCases
        if let idx = all.firstIndex(of: marketEvent) {
            marketEvent = all[(idx + 1) % all.count]
            bannerMessage = "Событие мира: \(marketEvent.rawValue)"
        }
    }

    public func claimLvzhDrop() {
        guard !bonusClaimed else {
            bannerMessage = "Бонус от lvzh уже получен"
            return
        }
        bonusClaimed = true
        balance += 6000
        xp += 25
        bannerMessage = "Бонус от lvzh: +6 000 грн на баланс!"
    }

    public func moveToSafe(amount: Int) {
        let safe = min(balance, max(0, amount))
        guard safe > 0 else { return }
        balance -= safe
        safeVault += safe
        bannerMessage = "В сейф отложено: \(safe) грн"
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take
        balance += take
        bannerMessage = "Снято из сейфа: \(take) грн"
    }

    public func takeLoan(amount: Int = 10000) {
        guard debtAmount == 0 else {
            bannerMessage = "Сначала верни текущий займ (\(debtAmount) грн)"
            return
        }
        balance += amount
        debtAmount = Int(Double(amount) * 1.15)
        bannerMessage = "Взят займ \(amount) грн (возврат \(debtAmount) грн)"
    }

    public func repayLoan() {
        guard debtAmount > 0, balance >= debtAmount else {
            bannerMessage = "Недостаточно средств для возврата займа"
            return
        }
        balance -= debtAmount
        debtAmount = 0
        xp += 25
        bannerMessage = "Займ погашен! (+25 XP)"
    }

    public func upgradeWorkshop() {
        let cost = workshopLevel * 4500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на прокачку мастерской"
            return
        }
        balance -= cost
        workshopLevel += 1
        xp += 50
        refreshContracts()
        bannerMessage = "Мастерская прокачана до ур. \(workshopLevel)!"
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        if Bool.random() {
            let all = MarketEvent.allCases
            if let idx = all.firstIndex(of: marketEvent) {
                marketEvent = all[(idx + 1) % all.count]
            }
        }

        let availableSellers = sellers.filter { !bannedNicknames.contains($0.nickname) }
        let poolSellers = availableSellers.isEmpty ? [sellers[0]] : availableSellers

        var generated: [MarketListing] = []
        for cat in ItemCategory.allCases {
            let pool = catalog.filter { $0.category == cat && $0.minLevel <= level + 1 }.shuffled()
            for (index, item) in pool.prefix(5).enumerated() {
                let isNew = Bool.random()
                let isMystery = (index == 4 && Bool.random())
                let cond: LotCondition = isNew ? .good : (isMystery ? .dirtyBug : LotCondition.allCases.randomElement()!)
                let seller = poolSellers.randomElement()!
                let isHot = Bool.random()
                let factor = isHot ? Double.random(in: 0.78...0.89) : Double.random(in: 0.86...1.02)
                let newMult = isNew ? 1.08 : 1.0
                let ask = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor / 100) * 100)
                generated.append(MarketListing(
                    item: item,
                    askPrice: ask,
                    condition: cond,
                    isNewItem: isNew,
                    seller: seller,
                    descriptionText: isMystery
                        ? "Тайный лот lvzh_shop: \(item.brand) \(item.title) (\(item.spec)). Внутри может быть удача или косяк."
                        : "\(item.brand) \(item.title) (\(item.spec)). \(isNew ? "Новый товар" : "Б/у товар"), состояние: \(cond.rawValue). Локация: \(seller.city).",
                    isHotDeal: isHot,
                    isMysteryBox: isMystery
                ))
            }
        }
        listings = generated

        auctionLots = catalog.shuffled().prefix(4).map { item in
            let cond: LotCondition = [.broken, .weakPart, .dirtyBug, .good].randomElement()!
            let startBid = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.72 / 100) * 100)
            let buyNow = max(startBid + 1500, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.94 / 100) * 100)
            return AuctionLot(item: item, condition: cond, currentBid: startBid, buyNowPrice: buyNow, bidsCount: Int.random(in: 1...5))
        }

        if showBanner {
            bannerMessage = "День \(worldDay) в мире lvzh_shop — новые лоты!"
        }
    }

    public func placeAuctionBid(_ lotId: UUID, amount: Int) {
        guard let idx = auctionLots.firstIndex(where: { $0.id == lotId }), !auctionLots[idx].isClaimed else { return }
        let total = amount + currentDeliveryFee
        guard balance >= total else {
            bannerMessage = "Нужно \(total) грн (с доставкой \(currentDeliveryFee) грн)"
            return
        }
        balance -= total
        auctionLots[idx].currentBid = amount
        auctionLots[idx].bidsCount += 1
        auctionLots[idx].isClaimed = true
        xp += 35
        inventory.insert(
            InventoryLot(
                item: auctionLots[idx].item,
                buyPrice: amount,
                spentOnPrep: currentDeliveryFee,
                condition: auctionLots[idx].condition,
                isNewItem: false,
                deliveryInfo: currentDeliveryInfo()
            ),
            at: 0
        )
        bannerMessage = "Лот \(auctionLots[idx].item.title) забран и едет в \(selectedBranch)!"
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let cost = 250
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на осмотр"
            return
        }
        balance -= cost
        listings[idx].isChecked = true

        if listings[idx].isMysteryBox {
            if Bool.random() {
                listings[idx].condition = .good
                listings[idx].descriptionText = "Удача! Внутри оказался живой \(listings[idx].item.title)!"
                bannerMessage = "В тайном лоте оказался хороший экземпляр!"
            } else {
                listings[idx].condition = .broken
                bannerMessage = "В тайном лоте найден серьёзный дефект"
            }
            return
        }

        if listings[idx].seller.rating < 4.5 && Bool.random() {
            let extra: LotCondition = [.broken, .weakPart, .dirtyBug].randomElement()!
            listings[idx].condition = extra
            listings[idx].descriptionText += " [Осмотр выявил: \(extra.rawValue.lowercased())]"
            bannerMessage = "Нашли скрытый косяк: \(extra.rawValue)!"
        } else {
            bannerMessage = "Осмотр пройден: фото и состояние подтверждены"
        }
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
        let floorFactor: Double = (style == .bargainHunter) ? 0.85 : (style == .friendlyPupsik ? 0.89 : 0.91)
        let floorPrice = max(1000, Int(Double(listing.askPrice) * floorFactor / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title,
            category: listing.item.category,
            subtitle: "Покупка • \(listing.item.category.rawValue)",
            partnerName: listing.seller.nickname,
            partnerRating: listing.seller.rating,
            isScammer: listing.seller.isScammer,
            style: style,
            askingPrice: listing.askPrice,
            currentOffer: startOffer,
            priceLimit: floorPrice,
            patience: (style == .hurrier) ? 2 : 4,
            mood: listing.seller.isScammer ? "Мутный" : "Торгуется",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(
                    isFromUser: true,
                    text: "Привет! \(listing.item.title) актуально? Доставка в \(selectedCity), \(selectedBranch). Оффер: \(startOffer) грн.",
                    time: nowString()
                ),
                ChatMessage(
                    isFromUser: false,
                    text: listing.seller.isScammer
                        ? "Здарова! Забирай за \(listing.askPrice) грн, только без всяких проверок, го сразу!"
                        : "Здарова! Прошу \(listing.askPrice) грн, дешевле \(floorPrice) грн не отдам. Напиши, что думаешь!",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Открыт чат с @\(listing.seller.nickname)"
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }), !listings[idx].isSold else { return }
        let totalCost = price + currentDeliveryFee
        guard balance >= totalCost else {
            bannerMessage = "Нужно \(totalCost) грн (цена + доставка \(currentDeliveryFee) грн)"
            return
        }
        balance -= totalCost
        listings[idx].isSold = true
        xp += 25
        inventory.insert(
            InventoryLot(
                item: listing.item,
                buyPrice: price,
                spentOnPrep: currentDeliveryFee,
                condition: listing.condition,
                isNewItem: listing.isNewItem,
                deliveryInfo: currentDeliveryInfo()
            ),
            at: 0
        )
        bannerMessage = "Куплено \(listing.item.title)! Доставка в \(selectedBranch)"
    }

    public func repairLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = effectiveRepairCost(for: inventory[idx].condition)
        guard cost > 0 else {
            bannerMessage = "Этот лот уже в хорошем состоянии"
            return
        }
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на ремонт"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].condition = .refurbished
        xp += 35
        bannerMessage = "Отремонтировано за \(cost) грн (+35 XP)"
    }

    public func polishLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isPolished else { return }
        let cost = 350
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на чистку"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isPolished = true
        xp += 15
        bannerMessage = "Чистка готова (+6% к оценке)"
    }

    public func addProtection(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasGlassOrProtect else { return }
        let cost = 250
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на защиту"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasGlassOrProtect = true
        xp += 10
        bannerMessage = "Защита добавлена (+4% к оценке)"
    }

    public func addKit(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasExtraKit else { return }
        let cost = 450
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на комплект"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasExtraKit = true
        xp += 15
        bannerMessage = "Комплект собран (+5% к оценке)"
    }

    public func boostLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isBoosted else { return }
        let cost = 500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на ТОП"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isBoosted = true
        xp += 15
        bannerMessage = "Лот поднят в ТОП (+4% к оценке)"
    }

    public func quickFlipLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let quickPrice = max(1000, Int(Double(lot.currentValue) * 0.88 / 100) * 100)
        let profit = quickPrice - lot.totalInvested
        balance += quickPrice
        totalProfit += profit
        if profit > bestDealProfit { bestDealProfit = profit }
        xp += 20
        dealsHistory.insert(
            DealRecord(
                title: "\(lot.item.title) (опт)",
                category: lot.item.category,
                buyPrice: lot.totalInvested,
                sellPrice: quickPrice,
                netProfit: profit,
                partnerName: "lvzh_opt",
                deliveryBranch: lot.deliveryInfo?.branchName ?? selectedBranch
            ),
            at: 0
        )
        inventory.remove(at: idx)
        refreshContracts()
        bannerMessage = "Оптовый сбыт за \(quickPrice) грн (\(profit >= 0 ? "+\(profit)" : "\(profit)") грн)"
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        inventory[idx].listedPrice = price
        let lot = inventory[idx]

        let availableBuyers = buyerPool.filter { !bannedNicknames.contains($0.name) }
        let buyer = (availableBuyers.isEmpty ? buyerPool[0] : availableBuyers.randomElement()!)
        let style: NegotiatorStyle = buyer.scammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let ceilingMult: Double = (style == .bargainHunter) ? 0.93 : 1.03
        let ceiling = max(1200, Int(Double(price) * ceilingMult / 100) * 100)
        let initial = max(1000, Int(Double(price) * 0.80 / 100) * 100)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id),
            title: lot.item.title,
            category: lot.item.category,
            subtitle: "Продажа • \(lot.item.category.rawValue)",
            partnerName: buyer.name,
            partnerRating: buyer.rating,
            isScammer: buyer.scammer,
            style: style,
            askingPrice: price,
            currentOffer: initial,
            priceLimit: ceiling,
            patience: (style == .hurrier) ? 2 : 4,
            mood: buyer.scammer ? "Давит на предоплату" : "Присматривается",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: buyer.scammer
                        ? "Привет! Беру \(lot.item.title) за \(price) грн, но скинь сначала товар без оплаты, потом переведу!"
                        : "Привет! Смотрю \(lot.item.title) за \(price) грн. Доставка в \(selectedCity), \(selectedBranch). Оффер: \(initial) грн.",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Выставлено за \(price) грн! Написал @\(buyer.name)"
    }

    public func reportScammer(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }
        let targetName = chats[idx].partnerName
        let isRealScammer = chats[idx].isScammer || chats[idx].style == .scammer

        if !bannedNicknames.contains(targetName) {
            bannedNicknames.append(targetName)
        }
        chats[idx].isClosed = true
        chats[idx].mood = "Забанен"
        listings.removeAll { $0.seller.nickname == targetName }
        chats.removeAll { $0.partnerName == targetName && $0.id != chatId }

        if isRealScammer {
            balance += 1500
            xp += 40
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "🚨 Система lvzh_shop забанила @\(targetName) за скам! Награда +1 500 грн.", time: nowString()))
            bannerMessage = "Скамер @\(targetName) забанен! +1 500 грн и +40 XP"
        } else {
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Модерация lvzh_shop заблокировала аккаунт @\(targetName) по жалобе.", time: nowString()))
            bannerMessage = "Аккаунт @\(targetName) заблокирован по жалобе"
        }
        refreshContracts()
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }

        chats[idx].messages.append(ChatMessage(isFromUser: true, text: trimmed, time: nowString()))
        if chats[idx].isClosed {
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Чат закрыт, но спасибо за сообщение!", time: nowString()))
            return
        }

        let reply = smartReply(for: &chats[idx], message: trimmed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: nowString()))
    }

    public func adjustOffer(in chatId: UUID, delta: Int) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let stepDelta = aggressiveBargain ? Int(Double(delta) * 1.3) : delta
        let proposed = max(1000, chats[idx].currentOffer + stepDelta)
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: "Предлагаю цену \(proposed) грн.", time: nowString()))
        let reply = evaluatePrice(&chats[idx], proposed: proposed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: nowString()))
    }

    private func evaluatePrice(_ session: inout ChatSession, proposed: Int) -> String {
        switch session.kind {
        case .buyingFromSeller:
            let floor = session.priceLimit
            if proposed >= floor {
                session.currentOffer = proposed
                session.mood = "Доволен"
                return "Красава, \(proposed) грн по рукам! Жми кнопку сделки, оформляем в \(selectedBranch)."
            } else {
                session.patience -= 1
                session.mood = "Спорит"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
                    reputation = max(1.0, (reputation - 0.1).rounded(toPlaces: 1))
                    return "Не, \(proposed) грн вообще не вариант. Я пас, удачи в поиске!"
                }
                let counter = max(floor, Int(Double(proposed + floor) / 2.0 / 100) * 100)
                session.currentOffer = counter
                return "Спорим: за \(proposed) грн не отдам, минимум \(counter) грн. Ниже никак!"
            }

        case .sellingToBuyer:
            let ceiling = session.priceLimit
            if proposed <= ceiling {
                session.currentOffer = proposed
                session.mood = "Готов брать"
                return "Договорились! За \(proposed) грн забираю \(session.title). Жми кнопку сделки!"
            } else {
                session.patience -= 1
                session.mood = "Спор"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
                    reputation = max(1.0, (reputation - 0.1).rounded(toPlaces: 1))
                    return "Слишком задираешь (\(proposed) грн). Пойду поищу другой вариант, пока!"
                }
                let counter = min(ceiling, Int(Double(proposed + session.currentOffer) / 2.0 / 100) * 100)
                session.currentOffer = max(session.currentOffer, counter)
                return "Не, \(proposed) грн для меня дорого! Мой потолок \(ceiling) грн — сойдёмся на \(session.currentOffer) грн?"
            }
        }
    }

    private func smartReply(for session: inout ChatSession, message: String) -> String {
        let lower = message.lowercased()
        let nums = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let n = nums.first {
            return evaluatePrice(&session, proposed: n)
        }

        if session.isScammer && (lower.contains("предоплат") || lower.contains("оплат") || lower.contains("безопасн")) {
            session.mood = "Паникует"
            return "Э, зачем проверки и предоплаты?! Кидай так, я же свой чел из lvzh_shop!"
        }
        if lower.contains("пупсик") || lower.contains("как дела") || lower.contains("дела") {
            session.mood = "На позитиве"
            return "Хаха, дела огонь, пупсик! В мире lvzh_shop кипит движ. По \(session.title) сейчас \(session.currentOffer) грн — берём или ещё поспорим?"
        }
        if lower.contains("привет") || lower.contains("здаров") || lower.contains("ку") || lower.contains("хай") {
            return "Привет! Рад, что написал. Обсуждаем \(session.title) — текущая цена \(session.currentOffer) грн. Как тебе?"
        }
        if lower.contains("дорого") || lower.contains("скин") || lower.contains("торг") {
            let step = isBuying(session) ? -400 : 400
            session.currentOffer = max(1000, session.currentOffer + step)
            session.mood = "Торгуется"
            return "Ладно, поторгуемся! Сделаю \(session.currentOffer) грн за \(session.title). Идёт?"
        }
        if lower.contains("почему") || lower.contains("состоян") || lower.contains("как он") {
            return "Лот \(session.title) в разделе «\(session.category.rawValue)». Сейчас держу \(session.currentOffer) грн — предлагай свой вариант!"
        }
        if lower.contains("ок") || lower.contains("соглас") || lower.contains("беру") || lower.contains("забирай") {
            return "Отлично, фиксируем \(session.currentOffer) грн! Жми кнопку сделки вверху чата."
        }

        let fallbackReplies = [
            "Принял сообщение «\(message)»! По \(session.title) сейчас \(session.currentOffer) грн — что решаем?",
            "Интересно пишешь 😄 А по делу: за \(session.title) держим \(session.currentOffer) грн. По рукам?",
            "Понял тебя! В lvzh_shop всегда можно договориться. Сейчас оффер \(session.currentOffer) грн — двигаемся дальше?"
        ]
        return fallbackReplies.randomElement()!
    }

    private func isBuying(_ session: ChatSession) -> Bool {
        if case .buyingFromSeller = session.kind { return true }
        return false
    }

    public func completeDeal(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let price = chats[idx].currentOffer
        let title = chats[idx].title
        let cat = chats[idx].category
        let partner = chats[idx].partnerName
        let isScammer = chats[idx].isScammer

        switch chats[idx].kind {
        case .buyingFromSeller(let listingId):
            let total = price + currentDeliveryFee
            guard balance >= total else {
                bannerMessage = "Нужно \(total) грн (с доставкой \(currentDeliveryFee) грн)"
                return
            }
            balance -= total
            xp += 30
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                let finalCond: LotCondition = (isScammer && !chats[idx].safeEscrowEnabled) ? .broken : listings[lIdx].condition
                inventory.insert(
                    InventoryLot(
                        item: listings[lIdx].item,
                        buyPrice: price,
                        spentOnPrep: currentDeliveryFee,
                        condition: finalCond,
                        isNewItem: listings[lIdx].isNewItem,
                        deliveryInfo: currentDeliveryInfo()
                    ),
                    at: 0
                )
            }
            chats[idx].isClosed = true
            chats[idx].messages.append(
                ChatMessage(
                    isFromUser: false,
                    text: isScammer && !chats[idx].safeEscrowEnabled
                        ? "Хаха, я тебя заскамил! В посылке вместо нормального товара битый хлам. Можешь кинуть жалобу!"
                        : "Сделка закрыта за \(price) грн! Посылка едет в \(selectedBranch).",
                    time: nowString()
                )
            )
            bannerMessage = isScammer && !chats[idx].safeEscrowEnabled
                ? "Внимание! @\(partner) заскамил — нажми «Жалоба»!"
                : "Куплено за \(price) грн! Отправлено в \(selectedBranch)"

        case .sellingToBuyer(let lotId):
            let lot = inventory.first(where: { $0.id == lotId })
            let invested = lot?.totalInvested ?? 0
            let branchLabel = lot?.deliveryInfo?.branchName ?? selectedBranch

            if isScammer && !chats[idx].safeEscrowEnabled {
                chats[idx].isClosed = true
                chats[idx].messages.append(
                    ChatMessage(
                        isFromUser: false,
                        text: "Забрал товар бесплатно и слился! Кидай жалобу на @\(partner) в чате!",
                        time: nowString()
                    )
                )
                inventory.removeAll { $0.id == lotId }
                bannerMessage = "Скамер @\(partner) кинул без оплаты! Жми «Жалоба»!"
                return
            }

            let profit = price - invested
            balance += price
            totalProfit += profit
            if profit > bestDealProfit { bestDealProfit = profit }
            xp += 60
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Оплатил \(price) грн! Посылка принята в \(branchLabel).", time: nowString()))
            dealsHistory.insert(
                DealRecord(
                    title: title,
                    category: cat,
                    buyPrice: invested,
                    sellPrice: price,
                    netProfit: profit,
                    partnerName: partner,
                    deliveryBranch: branchLabel
                ),
                at: 0
            )
            inventory.removeAll { $0.id == lotId }
            refreshContracts()
            bannerMessage = "Продано за \(price) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн"
        }
    }

    public func clearClosedChats() {
        chats.removeAll { $0.isClosed }
        bannerMessage = "Закрытые чаты очищены"
    }

    private func currentDeliveryInfo() -> DeliveryInfo {
        DeliveryInfo(
            city: selectedCity,
            streetAddress: selectedStreet,
            branchName: selectedBranch,
            deliveryFee: currentDeliveryFee,
            etaLabel: "В пути • 1–2 дня"
        )
    }

    private func saveState() {
        let snapshot = SaveSnapshot(
            themeMode: themeMode,
            accentPreset: accentPreset,
            designMode: designMode,
            selectedDistrict: selectedDistrict,
            selectedCategory: selectedCategory,
            marketEvent: marketEvent,
            balance: balance,
            safeVault: safeVault,
            debtAmount: debtAmount,
            totalProfit: totalProfit,
            bestDealProfit: bestDealProfit,
            workshopLevel: workshopLevel,
            xp: xp,
            reputation: reputation,
            worldDay: worldDay,
            bonusClaimed: bonusClaimed,
            aggressiveBargain: aggressiveBargain,
            hapticsEnabled: hapticsEnabled,
            selectedCity: selectedCity,
            selectedStreet: selectedStreet,
            selectedBranch: selectedBranch,
            bannedNicknames: bannedNicknames,
            inventory: inventory,
            chats: chats,
            dealsHistory: dealsHistory,
            contracts: contracts
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadState() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let snap = try? JSONDecoder().decode(SaveSnapshot.self, from: data) else {
            return false
        }
        themeMode = snap.themeMode
        accentPreset = snap.accentPreset
        designMode = snap.designMode
        selectedDistrict = snap.selectedDistrict
        selectedCategory = snap.selectedCategory
        marketEvent = snap.marketEvent
        balance = snap.balance
        safeVault = snap.safeVault
        debtAmount = snap.debtAmount
        totalProfit = snap.totalProfit
        bestDealProfit = snap.bestDealProfit
        workshopLevel = snap.workshopLevel
        xp = snap.xp
        reputation = snap.reputation
        worldDay = snap.worldDay
        bonusClaimed = snap.bonusClaimed
        aggressiveBargain = snap.aggressiveBargain
        hapticsEnabled = snap.hapticsEnabled
        selectedCity = snap.selectedCity
        selectedStreet = snap.selectedStreet
        selectedBranch = snap.selectedBranch
        bannedNicknames = snap.bannedNicknames
        inventory = snap.inventory
        chats = snap.chats
        dealsHistory = snap.dealsHistory
        contracts = snap.contracts
        return true
    }

    public func resetGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        balance = 50000
        safeVault = 0
        debtAmount = 0
        totalProfit = 0
        bestDealProfit = 0
        workshopLevel = 1
        xp = 0
        reputation = 4.9
        worldDay = 1
        bonusClaimed = false
        bannedNicknames.removeAll()
        inventory.removeAll()
        chats.removeAll()
        dealsHistory.removeAll()
        setupContracts()
        refreshWorld(showBanner: false)
        saveState()
        bannerMessage = "Сохранение сброшено. Мир lvzh_shop запущен заново!"
    }

    private func nowString() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: Date())
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let d = pow(10.0, Double(places))
        return (self * d).rounded() / d
    }
}

public struct ContentView: View {
    @StateObject private var vm = LvzhShopViewModel()

    public init() {}

    public var body: some View {
        let palette = ThemePalette(mode: vm.themeMode, preset: vm.accentPreset, design: vm.designMode)

        ZStack(alignment: .bottom) {
            TabView {
                MarketTabView(vm: vm, palette: palette)
                    .tabItem { Label("Мир", systemImage: "globe.europe.africa.fill") }

                StockTabView(vm: vm, palette: palette)
                    .tabItem { Label("Склад", systemImage: "wrench.and.screwdriver.fill") }

                ChatsTabView(vm: vm, palette: palette)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                AuctionContractsTabView(vm: vm, palette: palette)
                    .tabItem { Label("Аукцион", systemImage: "flame.fill") }

                SettingsTabView(vm: vm, palette: palette)
                    .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
            }
            .tint(palette.accent)
            .preferredColorScheme(palette.isDark ? .dark : .light)

            if let msg = vm.bannerMessage {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill").foregroundColor(palette.gold)
                    Text(msg)
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    Spacer()
                    Button {
                        withAnimation { vm.bannerMessage = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.black.opacity(0.92))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.mint.opacity(0.55), lineWidth: 1.5))
                .cornerRadius(14)
                .padding(.horizontal, 12)
                .padding(.bottom, 58)
            }
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
    }
}

struct MarketTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @State private var selectedListing: MarketListing? = nil
    @State private var showFilterSheet: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Text("lvzh_shop")
                            .font(.title3.weight(.black))
                            .foregroundColor(palette.mint)
                            .fixedSize()
                        Text("День \(vm.worldDay)")
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(palette.gold)
                            .foregroundColor(.black)
                            .cornerRadius(6)
                            .fixedSize()

                        VStack(alignment: .leading, spacing: 1) {
                            Text(vm.selectedDistrict.rawValue)
                                .font(.caption2.weight(.bold))
                                .foregroundColor(palette.mint)
                                .lineLimit(1)
                            Text("Ур. \(vm.level) • \(vm.levelTitle)")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(1)
                        }

                        Spacer()

                        Text("\(vm.balance) грн")
                            .font(.footnote.weight(.black))
                            .foregroundColor(.white)
                            .fixedSize()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.14))
                            .cornerRadius(12)

                        Button {
                            vm.refreshWorld()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.footnote.weight(.bold))
                                .foregroundColor(.black)
                                .padding(8)
                                .background(palette.mint)
                                .clipShape(Circle())
                        }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundColor(palette.accent)
                        TextField("Поиск в lvzh_shop...", text: $vm.searchText)
                            .foregroundColor(palette.textPrimary)

                        Button {
                            showFilterSheet = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                Text("Фильтр")
                            }
                            .font(.caption.weight(.black))
                            .fixedSize()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(palette.accent)
                            .foregroundColor(.white)
                            .cornerRadius(9)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(palette.card)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ItemCategory.allCases, id: \.self) { cat in
                            let active = (vm.selectedCategory == cat)
                            Button {
                                vm.selectedCategory = cat
                            } label: {
                                Text(cat.rawValue)
                                    .font(.caption.weight(.black))
                                    .fixedSize()
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(active ? palette.accent : palette.card)
                                    .foregroundColor(active ? .white : palette.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(0.35), lineWidth: 1.5))
                                    .cornerRadius(16)
                            }
                        }

                        Button {
                            vm.cycleMarketEvent()
                        } label: {
                            Text(vm.marketEvent.rawValue)
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(palette.gold)
                                .foregroundColor(.black)
                                .cornerRadius(14)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                }
                .background(palette.bg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button {
                            showFilterSheet = true
                        } label: {
                            Text("Фильтр: \(vm.conditionFilter.rawValue)")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(palette.mint)
                                .foregroundColor(.black)
                                .cornerRadius(14)
                        }

                        Button {
                            vm.onlyProfitable.toggle()
                        } label: {
                            Text(vm.onlyProfitable ? "Только профит ✓" : "Выгодные")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(vm.onlyProfitable ? palette.gold : palette.card)
                                .foregroundColor(vm.onlyProfitable ? .black : palette.textPrimary)
                                .cornerRadius(14)
                        }

                        ForEach(FeedSortMode.allCases, id: \.self) { mode in
                            let active = (vm.sortMode == mode)
                            Button {
                                vm.sortMode = mode
                            } label: {
                                Text(mode.rawValue)
                                    .font(.caption2.weight(.bold))
                                    .fixedSize()
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(active ? palette.accent : palette.card)
                                    .foregroundColor(active ? .white : palette.textPrimary)
                                    .cornerRadius(14)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
                .background(palette.bg)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(vm.filteredListings) { listing in
                            Button {
                                selectedListing = listing
                            } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    RealisticPhotoStage(
                                        item: listing.item,
                                        condition: listing.condition,
                                        isNewItem: listing.isNewItem,
                                        palette: palette
                                    )
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text("\(listing.item.title) • \(listing.item.spec)")
                                                .font(.subheadline.weight(.black))
                                                .foregroundColor(palette.textPrimary)
                                                .lineLimit(1)
                                            if listing.isHotDeal {
                                                Text("ТОП ЦЕНА")
                                                    .font(.system(size: 8, weight: .black))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(palette.gold)
                                                    .foregroundColor(.black)
                                                    .cornerRadius(5)
                                            }
                                        }

                                        HStack(spacing: 6) {
                                            Text("\(listing.askPrice) грн")
                                                .font(.headline.weight(.black))
                                                .foregroundColor(palette.textPrimary)
                                                .fixedSize()
                                            let p = vm.estimatedNetProfit(for: listing)
                                            if p > 0 {
                                                Text("+\(p)")
                                                    .font(.caption2.weight(.black))
                                                    .fixedSize()
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Color.green.opacity(0.18))
                                                    .foregroundColor(Color(red: 0.04, green: 0.65, blue: 0.32))
                                                    .cornerRadius(6)
                                            }
                                        }

                                        Text("\(listing.isNewItem ? "Новый" : "Б/у") • \(listing.condition.rawValue)")
                                            .font(.caption2.weight(.bold))
                                            .foregroundColor(listing.condition.badgeColor)

                                        Text("@\(listing.seller.nickname) ★ \(String(format: "%.1f", listing.seller.rating))")
                                            .font(.caption2)
                                            .foregroundColor(palette.textSecondary)
                                    }
                                    Spacer()
                                }
                                .padding(12)
                                .background(palette.card)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.border, lineWidth: 1.5))
                                .cornerRadius(16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
                .background(palette.bg)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedListing) { listing in
                ListingDetailSheet(vm: vm, listing: listing, palette: palette)
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheetView(vm: vm, palette: palette)
            }
        }
    }
}

struct FilterSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Состояние товара").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                    Picker("Состояние", selection: $vm.conditionFilter) {
                        ForEach(ItemConditionState.allCases, id: \.self) { st in
                            Text(st.rawValue).tag(st)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Цена от и до (грн)").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                    HStack(spacing: 10) {
                        TextField("Цена от", text: $vm.minPriceFilterText)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.card)
                            .cornerRadius(10)
                        TextField("Цена до", text: $vm.maxPriceFilterText)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.card)
                            .cornerRadius(10)
                    }

                    HStack(spacing: 8) {
                        Button("До 15 000") {
                            vm.minPriceFilterText = ""
                            vm.maxPriceFilterText = "15000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("15 000 – 45 000") {
                            vm.minPriceFilterText = "15000"
                            vm.maxPriceFilterText = "45000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("От 45 000") {
                            vm.minPriceFilterText = "45000"
                            vm.maxPriceFilterText = ""
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)
                    }

                    HStack(spacing: 10) {
                        Button("Сбросить") {
                            vm.resetFilters()
                        }
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(palette.card)
                        .cornerRadius(12)

                        Button("Применить") {
                            dismiss()
                        }
                        .font(.subheadline.weight(.black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(palette.accent)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Фильтры lvzh_shop")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ListingDetailSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let listing: MarketListing
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss
    @State private var zoomPhoto: Bool = false

    private var current: MarketListing {
        vm.listings.first(where: { $0.id == listing.id }) ?? listing
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        RealisticPhotoStage(
                            item: current.item,
                            condition: current.condition,
                            isNewItem: current.isNewItem,
                            palette: palette,
                            width: 112,
                            height: 128,
                            zoomed: zoomPhoto
                        )
                        VStack(alignment: .leading, spacing: 5) {
                            Text(current.item.title)
                                .font(.title3.weight(.black))
                                .foregroundColor(palette.textPrimary)
                            Text("\(current.item.category.rawValue) • \(current.isNewItem ? "Новый" : "Б/у")")
                                .font(.caption)
                                .foregroundColor(palette.textSecondary)
                            Text("Цена лота: \(current.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(palette.accent)
                            Text("Доставка: +\(vm.currentDeliveryFee) грн")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(palette.textSecondary)
                            Button(zoomPhoto ? "Обычный ракурс" : "Приблизить фото") {
                                withAnimation { zoomPhoto.toggle() }
                            }
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(palette.card)
                            .cornerRadius(8)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Адрес и отделение доставки").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Picker("Город", selection: $vm.selectedCity) {
                            ForEach(vm.cities, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.segmented)

                        Picker("Улица", selection: $vm.selectedStreet) {
                            ForEach(vm.streets, id: \.self) { Text($0).tag($0) }
                        }

                        Picker("Отделение", selection: $vm.selectedBranch) {
                            ForEach(vm.branches, id: \.self) { Text($0).tag($0) }
                        }
                    }
                    .padding(12).background(palette.card).cornerRadius(14)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Диагностика").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("• Состояние: \(current.condition.rawValue)").font(.caption.weight(.bold)).foregroundColor(current.condition.badgeColor)
                        Text("• Ресурс: \(current.condition.wearPercent)% • Ремонт: \(vm.effectiveRepairCost(for: current.condition)) грн").font(.caption).foregroundColor(palette.textPrimary)
                        Text("• \(current.condition.diagnosticsText)").font(.caption).foregroundColor(palette.textSecondary)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(14)

                    Text(current.descriptionText)
                        .font(.subheadline).foregroundColor(palette.textPrimary)
                        .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(14)

                    HStack(spacing: 10) {
                        Button {
                            vm.inspectListing(current.id)
                        } label: {
                            Text(current.isChecked ? "Осмотрено ✓" : "Осмотр (250)")
                                .font(.caption.weight(.black))
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                        }

                        Button {
                            vm.openSellerChat(for: current)
                            dismiss()
                        } label: {
                            Text("Торг в чате")
                                .font(.caption.weight(.black))
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                        }
                    }

                    Button {
                        vm.buyListing(current, price: current.askPrice)
                        dismiss()
                    } label: {
                        Text("Купить за \(current.askPrice + vm.currentDeliveryFee) грн (с доставкой)")
                            .font(.subheadline.weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(Color.black).foregroundColor(palette.mint).cornerRadius(14)
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Осмотр лота lvzh_shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
            }
        }
    }
}

struct StockTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Баланс: \(vm.balance) грн • Мастерская ур. \(vm.workshopLevel)")
                                .font(.subheadline.weight(.bold)).foregroundColor(.white)
                            Text("Склад: \(vm.stockEstimatedValue) грн • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                                .font(.caption).foregroundColor(palette.mint)
                        }
                        Spacer()
                        Button {
                            vm.upgradeWorkshop()
                        } label: {
                            Text("Апгрейд (\(vm.workshopLevel * 4500))")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(10)
                        }
                    }
                    .padding(14)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(16)

                    if vm.inventory.isEmpty {
                        Text("На складе пока пусто. Купи лот во вкладке «Мир» или в «Аукционе».")
                            .font(.subheadline).foregroundColor(palette.textSecondary)
                            .padding(24).frame(maxWidth: .infinity).background(palette.card).cornerRadius(16)
                    } else {
                        ForEach(vm.inventory) { lot in
                            StockLotCard(vm: vm, lot: lot, palette: palette)
                        }
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Склад и сервис")
        }
    }
}

struct StockLotCard: View {
    @ObservedObject var vm: LvzhShopViewModel
    let lot: InventoryLot
    let palette: ThemePalette
    @State private var priceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                RealisticPhotoStage(item: lot.item, condition: lot.condition, isNewItem: lot.isNewItem, palette: palette, width: 80, height: 92)
                VStack(alignment: .leading, spacing: 3) {
                    Text(lot.item.title).font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                    Text("\(lot.item.category.rawValue) • Вложено: \(lot.totalInvested) грн").font(.caption).foregroundColor(palette.textSecondary)
                    if let d = lot.deliveryInfo {
                        Text("Доставка: \(d.city), \(d.branchName)").font(.caption2).foregroundColor(palette.textSecondary).lineLimit(1)
                    }
                    Text("Оценка: ~\(lot.currentValue) грн • Топ: ~\(lot.refurbishedValue) грн").font(.caption.weight(.bold)).foregroundColor(palette.accent)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    let rep = vm.effectiveRepairCost(for: lot.condition)
                    if rep > 0 {
                        Button { vm.repairLot(lot.id) } label: {
                            Text("Ремонт (\(rep))").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isPolished {
                        Button { vm.polishLot(lot.id) } label: {
                            Text("Чистка (350)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
                        }
                    }
                    if !lot.hasGlassOrProtect {
                        Button { vm.addProtection(lot.id) } label: {
                            Text("Защита (250)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.hasExtraKit {
                        Button { vm.addKit(lot.id) } label: {
                            Text("Комплект (450)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isBoosted {
                        Button { vm.boostLot(lot.id) } label: {
                            Text("ТОП (500)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                        }
                    }
                    Button { vm.quickFlipLot(lot.id) } label: {
                        Text("Опт сбыт").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Цена продажи", text: $priceText)
                    .foregroundColor(palette.textPrimary).padding(10).background(palette.bg).cornerRadius(10)
                    .onAppear { if priceText.isEmpty { priceText = "\(lot.currentValue)" } }

                Button("В чат на продажу") {
                    let p = Int(priceText) ?? lot.currentValue
                    vm.listLotForSale(lot.id, price: max(1000, p))
                }
                .font(.caption.weight(.black)).padding(.horizontal, 12).padding(.vertical, 10).background(palette.accent).foregroundColor(.white).cornerRadius(10)
            }
        }
        .padding(12).background(palette.card)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.border, lineWidth: 1.5))
        .cornerRadius(16)
    }
}

struct ChatsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            List {
                if vm.chats.isEmpty {
                    Text("Чатов пока нет. Напиши продавцу в «Мире» или выставь лот со «Склада».")
                        .foregroundColor(palette.textSecondary)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            ChatRoomView(vm: vm, chatId: session.id, palette: palette)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("@\(session.partnerName)").font(.headline.weight(.bold))
                                    if session.isScammer {
                                        Text("РИСК СКАМА")
                                            .font(.system(size: 8, weight: .black))
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.2))
                                            .foregroundColor(.red)
                                            .cornerRadius(5)
                                    }
                                    Spacer()
                                    Text(session.isWalkedAway ? "Ушёл" : (session.isClosed ? "Закрыто" : "\(session.currentOffer) грн"))
                                        .font(.caption.weight(.black)).foregroundColor(session.isClosed ? .gray : palette.accent)
                                }
                                Text("\(session.title) • \(session.style.rawValue) • \(session.mood)")
                                    .font(.caption2).foregroundColor(palette.textSecondary)
                                Text(session.messages.last?.text ?? "").font(.caption).lineLimit(1)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Чаты (\(vm.chats.filter { !$0.isClosed }.count))")
            .toolbar {
                if vm.chats.contains(where: { $0.isClosed }) {
                    ToolbarItem(placement: .topBarTrailing) { Button("Очистить") { vm.clearClosedChats() } }
                }
            }
        }
    }
}

struct ChatRoomView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let chatId: UUID
    let palette: ThemePalette
    @State private var draft: String = ""

    private var chat: ChatSession? { vm.chats.first(where: { $0.id == chatId }) }

    var body: some View {
        VStack(spacing: 0) {
            if let chat = chat {
                VStack(spacing: 6) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("@\(chat.partnerName) • \(chat.style.rawValue)").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary).lineLimit(1)
                            Text("Оффер: \(chat.currentOffer) грн • \(chat.mood) • Ходов: \(max(0, chat.patience))/4").font(.caption).foregroundColor(palette.accent)
                        }
                        Spacer()
                        if !chat.isClosed {
                            Button("Сделка \(chat.currentOffer)") { vm.completeDeal(in: chatId) }
                                .font(.caption.weight(.black)).fixedSize().padding(.horizontal, 10).padding(.vertical, 8).background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
                        }
                    }

                    if !chat.isClosed {
                        HStack(spacing: 8) {
                            Button {
                                vm.reportScammer(in: chatId)
                            } label: {
                                Text("🚨 Жалоба на скам (бан)")
                                    .font(.caption2.weight(.black))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(Color.red.opacity(0.16))
                                    .foregroundColor(.red)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding(10).background(palette.card)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chat.messages) { msg in
                            HStack {
                                if msg.isFromUser { Spacer() }
                                VStack(alignment: msg.isFromUser ? .trailing : .leading, spacing: 2) {
                                    Text(msg.text).font(.subheadline).foregroundColor(msg.isFromUser ? .white : palette.textPrimary)
                                    Text(msg.time).font(.system(size: 10)).foregroundColor(msg.isFromUser ? .white.opacity(0.75) : palette.textSecondary)
                                }
                                .padding(10).background(msg.isFromUser ? palette.accent : palette.card).cornerRadius(14)
                                if !msg.isFromUser { Spacer() }
                            }
                        }
                    }
                    .padding(12)
                }
                .background(palette.bg)

                if !chat.isClosed {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach([
                                ("-1000 грн", { vm.adjustOffer(in: chatId, delta: -1000) }),
                                ("-500 грн", { vm.adjustOffer(in: chatId, delta: -500) }),
                                ("+500 грн", { vm.adjustOffer(in: chatId, delta: 500) }),
                                ("Как дела пупсик?", { vm.sendMessage(in: chatId, text: "Как дела пупсик?") }),
                                ("Согласен на твою", { vm.completeDeal(in: chatId) })
                            ], id: \.0) { label, action in
                                Button(action: action) {
                                    Text(label).font(.caption.weight(.black)).padding(.horizontal, 10).padding(.vertical, 7).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                    }
                    .background(palette.bg)
                }

                HStack(spacing: 8) {
                    TextField("Напиши любое сообщение...", text: $draft)
                        .foregroundColor(palette.textPrimary).padding(10).background(palette.bg).cornerRadius(12)
                    Button {
                        vm.sendMessage(in: chatId, text: draft)
                        draft = ""
                    } label: {
                        Image(systemName: "paperplane.fill").foregroundColor(.white).padding(10).background(palette.accent).clipShape(Circle())
                    }
                }
                .padding(10).background(palette.card)
            }
        }
        .navigationTitle(chat?.title ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AuctionContractsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Локации мира lvzh_shop").font(.headline.weight(.bold)).foregroundColor(.white)
                        Text(vm.selectedDistrict.tagline).font(.caption).foregroundColor(palette.mint)
                        HStack(spacing: 6) {
                            ForEach(WorldDistrict.allCases, id: \.self) { d in
                                Button { vm.switchDistrict(d) } label: {
                                    Text(d.rawValue).font(.caption2.weight(.black)).lineLimit(1).frame(maxWidth: .infinity).padding(.vertical, 8)
                                        .background(vm.selectedDistrict == d ? palette.mint : palette.card)
                                        .foregroundColor(vm.selectedDistrict == d ? .black : palette.textPrimary).cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(14).background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing)).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сейф и займы").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("В сейфе: \(vm.safeVault) грн • Долг: \(vm.debtAmount) грн • Забанено скамеров: \(vm.bannedNicknames.count)").font(.caption).foregroundColor(palette.textSecondary)
                        HStack(spacing: 8) {
                            Button { vm.moveToSafe(amount: 5000) } label: {
                                Text("В сейф 5 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                            }
                            Button { vm.withdrawFromSafe(amount: 5000) } label: {
                                Text("Из сейфа 5 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.bg).foregroundColor(palette.textPrimary).cornerRadius(10)
                            }
                            if vm.debtAmount == 0 {
                                Button { vm.takeLoan() } label: {
                                    Text("Займ +10 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                }
                            } else {
                                Button { vm.repayLoan() } label: {
                                    Text("Вернуть \(vm.debtAmount)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    ForEach(vm.auctionLots) { lot in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                RealisticPhotoStage(item: lot.item, condition: lot.condition, isNewItem: false, palette: palette, width: 74, height: 86)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(lot.item.title) • \(lot.condition.rawValue)").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text("Ставка: \(lot.currentBid) грн • Блиц: \(lot.buyNowPrice) грн").font(.caption.weight(.bold)).foregroundColor(palette.accent)
                                }
                            }
                            if !lot.isClaimed {
                                HStack(spacing: 8) {
                                    Button { vm.placeAuctionBid(lot.id, amount: lot.currentBid + 500) } label: {
                                        Text("Ставка \(lot.currentBid + 500)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                    }
                                    Button { vm.placeAuctionBid(lot.id, amount: lot.buyNowPrice) } label: {
                                        Text("Блиц \(lot.buyNowPrice)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                    }
                                }
                            } else {
                                Text("Выкуплено ✓").font(.caption.weight(.bold)).foregroundColor(palette.textSecondary)
                            }
                        }
                        .padding(12).background(palette.card).cornerRadius(16)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Контракты и журнал сделок").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        ForEach(vm.contracts) { task in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(task.title).font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text("+\(task.rewardMoney) грн • +\(task.rewardXp) XP").font(.caption2).foregroundColor(palette.accent)
                                }
                                Spacer()
                                Text(task.isCompleted ? "Готово ✓" : "Активен").font(.caption2.weight(.black)).foregroundColor(task.isCompleted ? .green : palette.textSecondary)
                            }
                            .padding(8).background(palette.bg).cornerRadius(10)
                        }

                        ForEach(vm.dealsHistory) { deal in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(deal.title).font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text("\(deal.deliveryBranch) • @\(deal.partnerName)").font(.caption2).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                Text(deal.netProfit >= 0 ? "+\(deal.netProfit) грн" : "\(deal.netProfit) грн")
                                    .font(.caption.weight(.black)).foregroundColor(deal.netProfit >= 0 ? .green : .red)
                            }
                            .padding(8).background(palette.bg).cornerRadius(10)
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)
                }
                .padding(14).padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Аукцион и мир")
        }
    }
}

struct SettingsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Режим дизайна и оформления").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)

                        Picker("Режим дизайна", selection: $vm.designMode) {
                            ForEach(DesignStyleMode.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)

                        Picker("Тема", selection: $vm.themeMode) {
                            ForEach(AppThemeMode.allCases, id: \.self) { m in Text(m.rawValue).tag(m) }
                        }.pickerStyle(.segmented)

                        Picker("Акцент", selection: $vm.accentPreset) {
                            ForEach(CartoonAccentPreset.allCases, id: \.self) { p in Text(p.rawValue).tag(p) }
                        }.pickerStyle(.segmented)

                        Toggle("Агрессивный торг (крупный шаг)", isOn: $vm.aggressiveBargain)
                            .font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)

                        Toggle("Виброотклик", isOn: $vm.hapticsEnabled)
                            .font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)

                        if !vm.bonusClaimed {
                            Button { vm.claimLvzhDrop() } label: {
                                Text("Забрать бонус от lvzh (+6 000 грн)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Адрес доставки по умолчанию").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Picker("Город", selection: $vm.selectedCity) {
                            ForEach(vm.cities, id: \.self) { Text($0).tag($0) }
                        }.pickerStyle(.segmented)
                        Text("\(vm.selectedCity), \(vm.selectedStreet)").font(.caption).foregroundColor(palette.textSecondary)
                        Text(vm.selectedBranch).font(.caption.weight(.bold)).foregroundColor(palette.accent)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Статистика и сохранение").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Автосохранение активно • Забанено скамеров: \(vm.bannedNicknames.count)").font(.caption).foregroundColor(palette.mint)
                        Text("Капитал: \(vm.netWorth) грн • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн").font(.caption).foregroundColor(palette.textSecondary)
                        Text("Сделок: \(vm.dealsHistory.count) • Средний профит: \(vm.avgDealProfit) грн • Репутация: ★ \(String(format: "%.1f", vm.reputation))").font(.caption).foregroundColor(palette.textSecondary)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("О приложении").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Создатель: lvzh").font(.subheadline.weight(.bold)).foregroundColor(palette.accent)
                        Text("Версия 1.0").font(.caption.weight(.semibold)).foregroundColor(palette.textSecondary)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    Button(role: .destructive) { vm.resetGame() } label: {
                        Text("Сбросить прогресс").font(.caption.weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.card).cornerRadius(12)
                    }
                }
                .padding(14).padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Настройки")
        }
    }
}

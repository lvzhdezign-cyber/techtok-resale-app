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
    case realisticStudio = "Фото-студия"
    case neonCyber = "Неон-кибер"
    case cleanGlass = "Чистый стиль"
}

public enum BuyCategory: String, CaseIterable, Codable, Sendable {
    case phones = "Телефоны"
    case computers = "Компьютеры"
    case consoles = "Консоли"
    case cars = "Машины"
    case vacuums = "Пылесосы"

    var icon: String {
        switch self {
        case .phones: return "iphone"
        case .computers: return "laptopcomputer"
        case .consoles: return "gamecontroller.fill"
        case .cars: return "car.fill"
        case .vacuums: return "wind"
        }
    }

    var shortHint: String {
        switch self {
        case .phones: return "Смартфоны — история владельцев, экран, батарея и тест"
        case .computers: return "Ноутбуки и ПК — память, охлаждение, дисплей и скорость"
        case .consoles: return "Игровые консоли — геймпады, привод и тишина кулеров"
        case .cars: return "Машины — кузов, мотор, торг и быстрый оборот"
        case .vacuums: return "Пылесосы — тяга, фильтры, роботы и бытовая чистота"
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

    var tagline: String {
        switch self {
        case .techHub: return "Смартфоны, компы и консоли • высокий оборот"
        case .autoYard: return "Машины и авто-торг • крупные суммы"
        case .homeDistrict: return "Пылесосы и бытовая техника • стабильный спрос"
        }
    }
}

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде"
    case priceLow = "Дешевле"
    case priceHigh = "Дороже"
}

public enum MarketEvent: String, CaseIterable, Codable, Sendable {
    case phoneRush = "Ажиотаж на телефоны (+12%)"
    case pcBoom = "Бум на компы и консоли (+11%)"
    case autoWave = "Движ на машины (+10%)"
    case cleanSeason = "Сезон чистоты: пылесосы (+12%)"
    case calmWorld = "Ровный день в lvzh_shop"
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
    case weakPart = "Села батарея / Узел"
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

    var healthPercent: Int {
        switch self {
        case .broken: return 44
        case .weakPart: return 68
        case .dirtyBug: return 79
        case .good: return 94
        case .refurbished: return 100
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
}

public struct BusinessBranch: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let name: String
    public let districtName: String
    public var level: Int
    public var staffCount: Int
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
    public let symbolName: String
    public let isPhoneShape: Bool
    public let phoneStory: String
    public let quickCheckNote: String

    var accentColor: Color { Color.fromHex(colorHex) }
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
    public var isHotDeal: Bool = false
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
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.08 : 1.0
        let extras = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extras * newMult)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.08 : 1.0
        let extras = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * extras * newMult)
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
    var selectedCategory: BuyCategory
    var marketEvent: MarketEvent
    var balance: Int
    var safeVault: Int
    var debtAmount: Int
    var totalProfit: Int
    var bestDealProfit: Int
    var purchasesCount: Int
    var workshopLevel: Int
    var perkEye: Int
    var perkTalk: Int
    var perkRadar: Int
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
    var businessBranches: [BusinessBranch]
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

struct RealisticPhotoView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    let palette: ThemePalette
    var width: CGFloat = 96
    var height: CGFloat = 112
    var zoomed: Bool = false

    var body: some View {
        let scale: CGFloat = zoomed ? 1.08 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 12 : 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            item.accentColor.opacity(palette.isDark ? 0.40 : 0.24),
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

            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: width * 0.50, y: 0))
                p.addLine(to: CGPoint(x: width * 0.22, y: height))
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
                        .font(.system(size: 7.5, weight: .semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 5)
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
    private let saveKey = "lvzh_shop_save_v3"

    @Published public var themeMode: AppThemeMode = .light { didSet { saveState() } }
    @Published public var accentPreset: CartoonAccentPreset = .mintPop { didSet { saveState() } }
    @Published public var designMode: DesignStyleMode = .realisticStudio { didSet { saveState() } }
    @Published public var selectedDistrict: WorldDistrict = .techHub { didSet { saveState() } }
    @Published public var selectedCategory: BuyCategory = .phones
    @Published public var marketEvent: MarketEvent = .phoneRush { didSet { saveState() } }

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
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (350 грн)" { didSet { saveState() } }

    @Published public var balance: Int = 60000 { didSet { saveState() } }
    @Published public var safeVault: Int = 0 { didSet { saveState() } }
    @Published public var debtAmount: Int = 0 { didSet { saveState() } }
    @Published public var totalProfit: Int = 0 { didSet { saveState() } }
    @Published public var bestDealProfit: Int = 0 { didSet { saveState() } }
    @Published public var purchasesCount: Int = 0 { didSet { saveState() } }
    @Published public var workshopLevel: Int = 1 { didSet { saveState() } }
    @Published public var perkEye: Int = 1 { didSet { saveState() } }
    @Published public var perkTalk: Int = 1 { didSet { saveState() } }
    @Published public var perkRadar: Int = 1 { didSet { saveState() } }
    @Published public var xp: Int = 0 { didSet { saveState() } }
    @Published public var reputation: Double = 4.9 { didSet { saveState() } }
    @Published public var worldDay: Int = 1 { didSet { saveState() } }
    @Published public var bonusClaimed: Bool = false { didSet { saveState() } }

    @Published public var searchText: String = ""
    @Published public var bannedNicknames: [String] = [] { didSet { saveState() } }

    @Published public var businessBranches: [BusinessBranch] = [] { didSet { saveState() } }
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
        case 1: return "Новичок lvzh_shop"
        case 2: return "Районный предприниматель"
        case 3: return "Мастер торга и бизнеса"
        case 4: return "Акула lvzh_shop"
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
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + ($1.level * 18000) }
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue + businessValuation + businessPendingTotal - debtAmount
    }

    public var leaderboard: [LeaderboardEntry] {
        let rivals: [(String, String, Int, Int)] = [
            ("lvzh_prime", "Создатель империи", 165000 + worldDay * 5000, 15 + worldDay),
            ("kira_pro", "Сеть гаджетов", 104000 + worldDay * 3200, 10 + worldDay),
            ("auto_max", "Авто-бизнес", 128000 + worldDay * 3600, 8 + worldDay),
            ("pupsik_torg", "Точка у парка", 58000 + worldDay * 1800, 6 + worldDay),
            ("clean_boss", "Сервис чистоты", 44000 + worldDay * 1400, 5 + worldDay),
            ("denis_start", "Первый ларёк", 30000 + worldDay * 900, 3 + worldDay)
        ]

        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append(("Вы (lvzh_shop)", levelTitle, netWorth, purchasesCount, true))

        let sorted = all.sorted {
            let s0 = $0.2 + ($0.3 * 4500)
            let s1 = $1.2 + ($1.3 * 4500)
            return s0 > s1
        }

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
        case .phoneRush: return item.category == .phones ? 1.12 : 1.0
        case .pcBoom: return (item.category == .computers || item.category == .consoles) ? 1.11 : 1.0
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
        let discount = max(0.50, 1.0 - Double(workshopLevel - 1) * 0.10)
        return max(250, Int(Double(condition.baseRepairCost) * discount / 50) * 50)
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let topPrice = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.refurbished.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition) - currentDeliveryFee
    }

    public let catalog: [CatalogLotItem] = [
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 13 Pro", spec: "256 ГБ • 120Hz", marketPrice: 27500,
            colorHex: "indigo", symbolName: "iphone", isPhoneShape: true,
            phoneStory: "История: владелец обновился на новый айфон и сдал этот 13 Pro. Корпус в чехле с первого дня, True Tone и Face ID работают чётко, камеры снимают чисто.",
            quickCheckNote: "Проверка: экран без выгораний, микрофоны и динамики громкие."
        ),
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 12", spec: "128 ГБ • OLED", marketPrice: 16500,
            colorHex: "blue", symbolName: "iphone", isPhoneShape: true,
            phoneStory: "История: телефон работал как второй аппарат для звонков и навигатора. Пару раз скользил по столу, но iCloud чистый, связь ловит отлично.",
            quickCheckNote: "Проверка: сеть, Wi-Fi, Face ID и кнопки в норме."
        ),
        CatalogLotItem(
            category: .phones, brand: "Samsung", title: "Galaxy S23 Ultra", spec: "256 ГБ • S-Pen", marketPrice: 34000,
            colorHex: "teal", symbolName: "apps.iphone", isPhoneShape: true,
            phoneStory: "История: привезён с обмена, стилус на месте, зум-камеры шикарные. Отличный вариант под перепродажу в Техно-квартале.",
            quickCheckNote: "Проверка: S-Pen пишет, сканер отпечатка быстрый."
        ),
        CatalogLotItem(
            category: .phones, brand: "Google", title: "Pixel 7 Pro", spec: "128 ГБ • 50MP", marketPrice: 21500,
            colorHex: "purple", symbolName: "iphone", isPhoneShape: true,
            phoneStory: "История: хозяин брал ради ночной съёмки и чистого Android. Аппарат шустрый, но требует бережного обращения с разъёмом зарядки.",
            quickCheckNote: "Проверка: камера, экран и плавность системы проверены."
        ),

        CatalogLotItem(
            category: .computers, brand: "Apple", title: "MacBook Air M2", spec: "16/256 ГБ • Retina", marketPrice: 39000,
            colorHex: "blue", symbolName: "laptopcomputer", isPhoneShape: false,
            phoneStory: "История: использовался для монтажа и учёбы. Тихий, холодный, батарея держит долго, на крышке лёгкий след от наклейки.",
            quickCheckNote: "Проверка: клавиатура, трекпад и порты без сбоев."
        ),
        CatalogLotItem(
            category: .computers, brand: "ASUS", title: "ROG Strix G16", spec: "RTX 4060 • 16 ГБ", marketPrice: 46000,
            colorHex: "red", symbolName: "desktopcomputer", isPhoneShape: false,
            phoneStory: "История: игровой ноут после активных каток — стоит продуть пыль и освежить термопасту, тогда вытянет максимум FPS.",
            quickCheckNote: "Проверка: видеокарта и экран 165 Гц запускаются без артефактов."
        ),
        CatalogLotItem(
            category: .computers, brand: "Lenovo", title: "ThinkPad X1 Carbon", spec: "i7 • 16/512 ГБ", marketPrice: 29000,
            colorHex: "indigo", symbolName: "laptopcomputer", isPhoneShape: false,
            phoneStory: "История: офисный бизнес-ультрабук из корпоративного парка. Лёгкий, прочный корпус, отлично уходит тем, кто ценит надёжность.",
            quickCheckNote: "Проверка: петли крышки тугие, зарядка идёт стабильно."
        ),

        CatalogLotItem(
            category: .consoles, brand: "Sony", title: "PlayStation 5 Slim", spec: "1 ТБ • Диск", marketPrice: 22000,
            colorHex: "blue", symbolName: "gamecontroller.fill", isPhoneShape: false,
            phoneStory: "История: консоль из домашней коллекции, играли по вечерам. В комплекте геймпад, кулеры не воют при нагрузке.",
            quickCheckNote: "Проверка: HDMI-выход, сеть и стики геймпада исправны."
        ),
        CatalogLotItem(
            category: .consoles, brand: "Valve", title: "Steam Deck OLED", spec: "512 ГБ • HDR", marketPrice: 25500,
            colorHex: "purple", symbolName: "gamecontroller", isPhoneShape: false,
            phoneStory: "История: портативка для поездок. Яркий OLED-экран, игры запускаются бодро, на корпусе пару мелких потёртостей.",
            quickCheckNote: "Проверка: кнопки, тачпады и слот карты памяти работают."
        ),

        CatalogLotItem(
            category: .cars, brand: "BMW", title: "BMW E46 320i", spec: "2.2 • Механика", marketPrice: 185000,
            colorHex: "blue", symbolName: "car.fill", isPhoneShape: false,
            phoneStory: "История: культовая тройка с живым звуком мотора. Любители марки охотно торгуются за ухоженный салон и бодрый разгон.",
            quickCheckNote: "Проверка: двигатель запускается ровно, ходовая обслужена."
        ),
        CatalogLotItem(
            category: .cars, brand: "Toyota", title: "Prius Hybrid", spec: "1.8 • Автомат", marketPrice: 195000,
            colorHex: "teal", symbolName: "car.2.fill", isPhoneShape: false,
            phoneStory: "История: машина с небольшим расходом топлива для города и доставки. Отлично подходит для быстрой перепродажи.",
            quickCheckNote: "Проверка: гибридная установка и коробка переключают плавно."
        ),

        CatalogLotItem(
            category: .vacuums, brand: "Dyson", title: "Dyson V11 Detect", spec: "Беспроводной", marketPrice: 18500,
            colorHex: "purple", symbolName: "wind", isPhoneShape: false,
            phoneStory: "История: мощный беспроводной пылесос с лазерной подсветкой пыли. После чистки фильтра тянет как новый.",
            quickCheckNote: "Проверка: турбо-режим и насадки работают без провалов."
        ),
        CatalogLotItem(
            category: .vacuums, brand: "Xiaomi", title: "Robot Vacuum X20", spec: "Робот + станция", marketPrice: 16000,
            colorHex: "cyan", symbolName: "circle.grid.cross.fill", isPhoneShape: false,
            phoneStory: "История: умный робот с базой самообслуживания. Хозяева переехали и выставили по хорошей цене.",
            quickCheckNote: "Проверка: лидар строит карту, док-станция заряжает."
        )
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, salesCount: 29, city: "Мир lvzh_shop • Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, salesCount: 18, city: "Мир lvzh_shop • Парк", isScammer: false),
        SellerProfile(nickname: "clean_master", rating: 5.0, salesCount: 61, city: "Мир lvzh_shop • Дом-квартал", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.7, salesCount: 84, city: "Мир lvzh_shop • Автозона", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.6, salesCount: 3, city: "Мир lvzh_shop • Тёмный угол", isScammer: true),
        SellerProfile(nickname: "fake_pay_lvzh", rating: 2.9, salesCount: 2, city: "Мир lvzh_shop • Барахолка", isScammer: true)
    ]

    private let buyerPool: [(name: String, scammer: Bool, rating: Double)] = [
        ("pupsik_buyer", false, 4.9),
        ("kira_lvzh", false, 4.8),
        ("roman_torg", false, 4.7),
        ("vika_plus", false, 5.0),
        ("scam_kid_007", true, 2.5)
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
            setupDefaultBusiness()
            setupContracts()
            refreshWorld(showBanner: false)
            saveState()
        } else {
            if businessBranches.isEmpty { setupDefaultBusiness() }
            if listings.isEmpty { refreshWorld(showBanner: false) }
        }
    }

    private func setupDefaultBusiness() {
        businessBranches = [
            BusinessBranch(
                name: "Шоурум lvzh_shop #1",
                districtName: "Техно-квартал",
                level: 1,
                staffCount: 1,
                dailyIncome: 2400,
                pendingCash: 2400,
                isOpen: true
            ),
            BusinessBranch(
                name: "Авто-точка lvzh #2",
                districtName: "Авто-площадка",
                level: 1,
                staffCount: 0,
                dailyIncome: 3200,
                pendingCash: 0,
                isOpen: false
            ),
            BusinessBranch(
                name: "Чистый сервис lvzh #3",
                districtName: "Домашний район",
                level: 1,
                staffCount: 0,
                dailyIncome: 2100,
                pendingCash: 0,
                isOpen: false
            )
        ]
    }

    public func openBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), !businessBranches[idx].isOpen else { return }
        let openCost = 15000
        guard balance >= openCost else {
            bannerMessage = "Нужно \(openCost) грн на открытие точки"
            return
        }
        balance -= openCost
        businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome
        xp += 45
        bannerMessage = "Открыта точка «\(businessBranches[idx].name)»!"
    }

    public func upgradeBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = businessBranches[idx].level * 8000
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на развитие точки"
            return
        }
        balance -= cost
        businessBranches[idx].level += 1
        businessBranches[idx].dailyIncome += 1600
        xp += 35
        bannerMessage = "Точка «\(businessBranches[idx].name)» прокачана до ур. \(businessBranches[idx].level)!"
    }

    public func hireBranchStaff(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 4000
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на найм сотрудника"
            return
        }
        balance -= cost
        businessBranches[idx].staffCount += 1
        businessBranches[idx].dailyIncome += 900
        xp += 25
        bannerMessage = "Нанят сотрудник в «\(businessBranches[idx].name)» (+900/день)"
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else {
            bannerMessage = "В кассах точек пока 0 грн"
            return
        }
        balance += total
        totalProfit += total
        for i in businessBranches.indices {
            businessBranches[i].pendingCash = 0
        }
        xp += 25
        bannerMessage = "Собрана выручка с бизнеса: +\(total) грн!"
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Совершить 2 покупки в lvzh_shop", rewardMoney: 3500, rewardXp: 40),
            ContractTask(title: "Забанить скамера по жалобе", rewardMoney: 4000, rewardXp: 45),
            ContractTask(title: "Заработать +20 000 грн чистого профита", rewardMoney: 6000, rewardXp: 70),
            ContractTask(title: "Прокачать мастерскую до 2 уровня", rewardMoney: 4500, rewardXp: 50)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0: if purchasesCount >= 2 { completeContract(at: i) }
            case 1: if bannedNicknames.count >= 1 { completeContract(at: i) }
            case 2: if totalProfit >= 20000 { completeContract(at: i) }
            case 3: if workshopLevel >= 2 { completeContract(at: i) }
            default: break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Контракт выполнен: +\(contracts[idx].rewardMoney) грн и +\(contracts[idx].rewardXp) XP!"
    }

    public func upgradePerk(_ kind: String) {
        let cost = 2500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на прокачку навыка"
            return
        }
        balance -= cost
        xp += 20
        switch kind {
        case "eye":
            perkEye += 1
            bannerMessage = "Навык «Осмотр» ур. \(perkEye)!"
        case "talk":
            perkTalk += 1
            bannerMessage = "Навык «Торг» ур. \(perkTalk)!"
        default:
            perkRadar += 1
            bannerMessage = "Навык «Логистика» ур. \(perkRadar)!"
        }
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
        case .techHub: selectedCategory = .phones
        case .autoYard: selectedCategory = .cars
        case .homeDistrict: selectedCategory = .vacuums
        }
        refreshWorld(showBanner: false)
        bannerMessage = "Район мира: \(district.rawValue)"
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
            bannerMessage = "Стартовый бонус от lvzh уже получен"
            return
        }
        bonusClaimed = true
        balance += 7000
        xp += 30
        bannerMessage = "Бонус от lvzh: +7 000 грн и +30 XP!"
    }

    public func moveToSafe(amount: Int) {
        let safe = min(balance, max(0, amount))
        guard safe > 0 else { return }
        balance -= safe
        safeVault += safe
        bannerMessage = "В сейф убрано: \(safe) грн"
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take
        balance += take
        bannerMessage = "Снято из сейфа: \(take) грн"
    }

    public func takeLoan(amount: Int = 12000) {
        guard debtAmount == 0 else {
            bannerMessage = "Сначала верни текущий займ (\(debtAmount) грн)"
            return
        }
        balance += amount
        debtAmount = Int(Double(amount) * 1.15)
        bannerMessage = "Взят займ \(amount) грн (к возврату \(debtAmount) грн)"
    }

    public func repayLoan() {
        guard debtAmount > 0, balance >= debtAmount else {
            bannerMessage = "Не хватает средств для возврата займа"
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

        var generated: [MarketListing] = []
        for cat in BuyCategory.allCases {
            let pool = catalog.filter { $0.category == cat }.shuffled()
            for item in pool {
                let isNew = Bool.random()
                let cond: LotCondition = isNew ? .good : LotCondition.allCases.randomElement()!
                let useScammer = !scamSellers.isEmpty && (Int.random(in: 1...100) <= 16)
                let seller = useScammer ? scamSellers.randomElement()! : fallbackClean.randomElement()!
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
                    storyDetail: "\(item.phoneStory) \(item.quickCheckNote)",
                    isHotDeal: isHot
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
            bannerMessage = "День \(worldDay) в мире lvzh_shop — кассы точек пополнились!"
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
        purchasesCount += 1
        auctionLots[idx].currentBid = amount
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
        refreshContracts()
        bannerMessage = "Лот \(auctionLots[idx].item.title) взят на аукционе!"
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
        if listings[idx].seller.rating < 4.7 && Bool.random() {
            let extra: LotCondition = [.broken, .weakPart, .dirtyBug].randomElement()!
            listings[idx].condition = extra
            listings[idx].storyDetail += " [Осмотр: выявлено состояние «\(extra.rawValue)»]"
            bannerMessage = "Осмотр выявил нюанс: \(extra.rawValue)"
        } else {
            bannerMessage = "Осмотр пройден: история и состояние подтверждены"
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
        let floorFactor: Double = max(0.78, (style == .bargainHunter ? 0.85 : 0.90) - Double(perkTalk - 1) * 0.02)
        let floorPrice = max(1000, Int(Double(listing.askPrice) * floorFactor / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title,
            category: listing.item.category,
            partnerName: listing.seller.nickname,
            partnerRating: listing.seller.rating,
            isScammer: listing.seller.isScammer,
            style: style,
            askingPrice: listing.askPrice,
            currentOffer: startOffer,
            priceLimit: floorPrice,
            patience: (style == .hurrier) ? 2 : 4,
            mood: listing.seller.isScammer ? "Мутный" : "На связи",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(
                    isFromUser: true,
                    text: "Привет! Расскажешь по \(listing.item.title)? Беру с доставкой в \(selectedCity) (\(selectedBranch)). Оффер: \(startOffer) грн.",
                    time: nowString()
                ),
                ChatMessage(
                    isFromUser: false,
                    text: listing.seller.isScammer
                        ? "Здарова! Забирай \(listing.item.title) за \(listing.askPrice) грн, только без проверок и предоплат — го сразу!"
                        : "Здарова! \(listing.item.phoneStory) Прошу \(listing.askPrice) грн, дешевле \(floorPrice) грн не отдам. Поторгуемся?",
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
        purchasesCount += 1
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
        refreshContracts()
        bannerMessage = "Куплено \(listing.item.title)! Доставка в \(selectedBranch)"
    }

    public func repairLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = effectiveRepairCost(for: inventory[idx].condition)
        guard cost > 0 else {
            bannerMessage = "Лот уже в хорошем состоянии"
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

    public func swapBattery(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasBatterySwap else { return }
        let cost = 600
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на батарею"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasBatterySwap = true
        xp += 20
        bannerMessage = "Батарея заменена (+8% к оценке)"
    }

    public func polishLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isPolished else { return }
        let cost = 350
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на чистку"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isPolished = true
        xp += 15
        bannerMessage = "Чистка выполнена (+6% к оценке)"
    }

    public func addProtection(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasGlassOrProtect else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на защиту"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasGlassOrProtect = true
        xp += 10
        bannerMessage = "Защита добавлена (+4% к оценке)"
    }

    public func addKit(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasExtraKit else { return }
        let cost = 450
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на комплект"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasExtraKit = true
        xp += 15
        bannerMessage = "Комплект собран (+5% к оценке)"
    }

    public func boostLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isBoosted else { return }
        let cost = 500
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на ТОП"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isBoosted = true
        xp += 15
        bannerMessage = "Лот в ТОПе (+4% к оценке)"
    }

    public func insureLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isInsured else { return }
        let cost = 300
        guard balance >= cost else { bannerMessage = "Нужно \(cost) грн на страховку"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isInsured = true
        xp += 10
        bannerMessage = "Страховка подключена (+3% к оценке)"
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
        bannerMessage = "Быстрый выкуп за \(quickPrice) грн (\(profit >= 0 ? "+\(profit)" : "\(profit)") грн)"
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        inventory[idx].listedPrice = price
        let lot = inventory[idx]

        let cleanBuyers = buyerPool.filter { !$0.scammer && !bannedNicknames.contains($0.name) }
        let scamBuyers = buyerPool.filter { $0.scammer && !bannedNicknames.contains($0.name) }
        let useScammer = !scamBuyers.isEmpty && (Int.random(in: 1...100) <= 16)
        let buyer = useScammer ? scamBuyers.randomElement()! : (cleanBuyers.isEmpty ? buyerPool[0] : cleanBuyers.randomElement()!)
        let style: NegotiatorStyle = buyer.scammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let ceilingMult: Double = (style == .bargainHunter) ? 0.94 : 1.04
        let ceiling = max(1200, Int(Double(price) * ceilingMult / 100) * 100)
        let initial = max(1000, Int(Double(price) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id),
            title: lot.item.title,
            category: lot.item.category,
            partnerName: buyer.name,
            partnerRating: buyer.rating,
            isScammer: buyer.scammer,
            style: style,
            askingPrice: price,
            currentOffer: initial,
            priceLimit: ceiling,
            patience: (style == .hurrier) ? 2 : 4,
            mood: buyer.scammer ? "Давит без оплаты" : "Интересуется",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: buyer.scammer
                        ? "Привет! Возьму \(lot.item.title) за \(price) грн, только отправь первым без предоплаты, потом скину!"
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
            balance += 1800
            xp += 45
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "🚨 Скамер @\(targetName) забанен в lvzh_shop! Награда +1 800 грн.", time: nowString()))
            bannerMessage = "Скамер @\(targetName) забанен! +1 800 грн и +45 XP"
        } else {
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Жалоба отправлена, аккаунт @\(targetName) заблокирован.", time: nowString()))
            bannerMessage = "Аккаунт @\(targetName) заблокирован"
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
                session.mood = "Согласен"
                return "Красава, \(proposed) грн по рукам! Жми кнопку сделки, оформляем в \(selectedBranch)."
            } else {
                session.patience -= 1
                session.mood = "Спорит"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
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
                session.mood = "Берёт"
                return "Договорились! За \(proposed) грн забираю \(session.title). Жми кнопку сделки!"
            } else {
                session.patience -= 1
                session.mood = "Торгуется"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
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
            session.mood = "Нервничает"
            return "Э, зачем проверки и предоплаты?! Кидай так, я же свой чел из lvzh_shop!"
        }
        if lower.contains("пупсик") || lower.contains("как дела") || lower.contains("дела") {
            session.mood = "На позитиве"
            return "Хаха, дела огонь, пупсик! В мире lvzh_shop кипит движ. По \(session.title) сейчас \(session.currentOffer) грн — берём или ещё поспорим?"
        }
        if lower.contains("привет") || lower.contains("здаров") || lower.contains("ку") || lower.contains("хай") {
            return "Привет! Рад, что написал. Обсуждаем \(session.title) — текущая цена \(session.currentOffer) грн. Как тебе?"
        }
        if lower.contains("истор") || lower.contains("почему") || lower.contains("состоян") || lower.contains("батаре") {
            return "По \(session.title): аппарат в разделе «\(session.category.rawValue)», сейчас держим \(session.currentOffer) грн. Предлагай свой вариант!"
        }
        if lower.contains("дорого") || lower.contains("скин") || lower.contains("торг") {
            let step = isBuying(session) ? -400 : 400
            session.currentOffer = max(1000, session.currentOffer + step)
            session.mood = "Уступает"
            return "Ладно, поторгуемся! Сделаю \(session.currentOffer) грн за \(session.title). Идёт?"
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
                bannerMessage = "Нужно \(total) грн (цена + доставка \(currentDeliveryFee) грн)"
                return
            }
            balance -= total
            purchasesCount += 1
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
                        : "Сделка закрыта за \(price) грн! Посылка отправлена в \(selectedBranch).",
                    time: nowString()
                )
            )
            refreshContracts()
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
            statusText: "В пути • Отделение \(selectedCity)"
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
            purchasesCount: purchasesCount,
            workshopLevel: workshopLevel,
            perkEye: perkEye,
            perkTalk: perkTalk,
            perkRadar: perkRadar,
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
            businessBranches: businessBranches,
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
        purchasesCount = snap.purchasesCount
        workshopLevel = snap.workshopLevel
        perkEye = snap.perkEye
        perkTalk = snap.perkTalk
        perkRadar = snap.perkRadar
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
        businessBranches = snap.businessBranches
        inventory = snap.inventory
        chats = snap.chats
        dealsHistory = snap.dealsHistory
        contracts = snap.contracts
        return true
    }

    public func resetGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        balance = 60000
        safeVault = 0
        debtAmount = 0
        totalProfit = 0
        bestDealProfit = 0
        purchasesCount = 0
        workshopLevel = 1
        perkEye = 1
        perkTalk = 1
        perkRadar = 1
        xp = 0
        reputation = 4.9
        worldDay = 1
        bonusClaimed = false
        bannedNicknames.removeAll()
        inventory.removeAll()
        chats.removeAll()
        dealsHistory.removeAll()
        setupDefaultBusiness()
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
                    .tabItem { Label("Покупки", systemImage: "bag.fill") }

                StockTabView(vm: vm, palette: palette)
                    .tabItem { Label("Склад", systemImage: "wrench.and.screwdriver.fill") }

                ChatsTabView(vm: vm, palette: palette)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                BusinessAndLeadersTabView(vm: vm, palette: palette)
                    .tabItem { Label("Бизнес и топ", systemImage: "building.2.fill") }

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
                            Text("Ур. \(vm.level) • \(vm.levelTitle)")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(palette.mint)
                                .lineLimit(1)
                            Text("Покупок: \(vm.purchasesCount) • \(vm.selectedDistrict.rawValue)")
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
                        TextField("Поиск по моделям и брендам...", text: $vm.searchText)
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

                VStack(alignment: .leading, spacing: 6) {
                    Text("Что покупаем сейчас:")
                        .font(.caption.weight(.black))
                        .foregroundColor(palette.textSecondary)
                        .padding(.horizontal, 14)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(BuyCategory.allCases, id: \.self) { cat in
                                let active = (vm.selectedCategory == cat)
                                Button {
                                    vm.selectedCategory = cat
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: cat.icon)
                                        Text(cat.rawValue)
                                    }
                                    .font(.caption.weight(.black))
                                    .fixedSize()
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 8)
                                    .background(active ? palette.accent : palette.card)
                                    .foregroundColor(active ? .white : palette.textPrimary)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.border, lineWidth: 1.5))
                                    .cornerRadius(14)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                    }

                    Text(vm.selectedCategory.shortHint)
                        .font(.caption2)
                        .foregroundColor(palette.textSecondary)
                        .padding(.horizontal, 14)
                }
                .padding(.top, 8)
                .background(palette.bg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button {
                            showFilterSheet = true
                        } label: {
                            Text("Цена / Б/у / Новый")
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
                                    RealisticPhotoView(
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
                                                Text("ВЫГОДА")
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

                                        Text(listing.item.phoneStory)
                                            .font(.caption2)
                                            .foregroundColor(palette.textSecondary)
                                            .lineLimit(2)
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
                    Text("Состояние: новый или б/у").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                    Picker("Состояние", selection: $vm.conditionFilter) {
                        ForEach(ItemConditionState.allCases, id: \.self) { st in
                            Text(st.rawValue).tag(st)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Цена от и до (грн)").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                    HStack(spacing: 10) {
                        TextField("От какой цены", text: $vm.minPriceFilterText)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.card)
                            .cornerRadius(10)
                        TextField("До какой цены", text: $vm.maxPriceFilterText)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.card)
                            .cornerRadius(10)
                    }

                    HStack(spacing: 8) {
                        Button("До 20 000") {
                            vm.minPriceFilterText = ""
                            vm.maxPriceFilterText = "20000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("20 000 – 50 000") {
                            vm.minPriceFilterText = "20000"
                            vm.maxPriceFilterText = "50000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("От 50 000") {
                            vm.minPriceFilterText = "50000"
                            vm.maxPriceFilterText = ""
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)
                    }

                    HStack(spacing: 10) {
                        Button("Сбросить") { vm.resetFilters() }
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(palette.card)
                            .cornerRadius(12)

                        Button("Применить") { dismiss() }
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
            .navigationTitle("Фильтр товаров")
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
                        RealisticPhotoView(
                            item: current.item,
                            condition: current.condition,
                            isNewItem: current.isNewItem,
                            palette: palette,
                            width: 114,
                            height: 130,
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
                            Button(zoomPhoto ? "Обычный ракурс" : "Осмотреть крупно") {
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
                        Text("История и проверка").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text(current.storyDetail).font(.caption).foregroundColor(palette.textPrimary)
                        Text("• Состояние: \(current.condition.rawValue) • Исправность \(current.condition.healthPercent)%")
                            .font(.caption.weight(.bold)).foregroundColor(current.condition.badgeColor)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(14)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Адрес и отделение доставки").font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Picker("Город", selection: $vm.selectedCity) {
                            ForEach(vm.cities, id: \.self) { Text($0).tag($0) }
                        }.pickerStyle(.segmented)

                        Picker("Улица", selection: $vm.selectedStreet) {
                            ForEach(vm.streets, id: \.self) { Text($0).tag($0) }
                        }

                        Picker("Отделение", selection: $vm.selectedBranch) {
                            ForEach(vm.branches, id: \.self) { Text($0).tag($0) }
                        }
                    }
                    .padding(12).background(palette.card).cornerRadius(14)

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
            .navigationTitle("Карточка товара")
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
                        Text("На складе пока пусто. Выбери товар во вкладке «Покупки» и оформи сделку.")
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
                RealisticPhotoView(item: lot.item, condition: lot.condition, isNewItem: lot.isNewItem, palette: palette, width: 80, height: 92)
                VStack(alignment: .leading, spacing: 3) {
                    Text(lot.item.title).font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                    Text("\(lot.item.category.rawValue) • Вложено: \(lot.totalInvested) грн").font(.caption).foregroundColor(palette.textSecondary)
                    if let d = lot.deliveryInfo {
                        Text("\(d.statusText) • \(d.branchName)").font(.caption2).foregroundColor(palette.textSecondary).lineLimit(1)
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
                    if !lot.hasBatterySwap {
                        Button { vm.swapBattery(lot.id) } label: {
                            Text("Батарея (600)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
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
                    if !lot.isInsured {
                        Button { vm.insureLot(lot.id) } label: {
                            Text("Страховка (300)").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                        }
                    }
                    Button { vm.quickFlipLot(lot.id) } label: {
                        Text("Экспресс-сбыт").font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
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
                    Text("Чатов пока нет. Открой товар в «Покупках» для торга или выставь лот со «Склада».")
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
                                        Text("ПОДОЗРИТЕЛЬНЫЙ")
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
                        Button {
                            vm.reportScammer(in: chatId)
                        } label: {
                            Text("🚨 Пожаловаться и забанить скамера")
                                .font(.caption2.weight(.black))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(Color.red.opacity(0.16))
                                .foregroundColor(.red)
                                .cornerRadius(8)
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
                                ("Расскажи историю", { vm.sendMessage(in: chatId, text: "Расскажи поподробнее про историю?") })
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

struct BusinessAndLeadersTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Блок своего бизнеса lvzh_shop
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Мой бизнес lvzh_shop").font(.headline.weight(.black)).foregroundColor(.white)
                                Text("В кассах: \(vm.businessPendingTotal) грн • Оценка сети: \(vm.businessValuation) грн").font(.caption).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button {
                                vm.collectBusinessCash()
                            } label: {
                                Text("Забрать \(vm.businessPendingTotal)")
                                    .font(.caption.weight(.black))
                                    .padding(.horizontal, 10).padding(.vertical, 8)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(10)
                            }
                        }

                        ForEach(vm.businessBranches) { branch in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(branch.name).font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                                    Spacer()
                                    Text(branch.isOpen ? "Ур. \(branch.level) • +\(branch.dailyIncome)/день" : "Закрыто")
                                        .font(.caption2.weight(.black))
                                        .foregroundColor(branch.isOpen ? palette.accent : palette.textSecondary)
                                }
                                Text("\(branch.districtName) • Персонал: \(branch.staffCount) чел. • В кассе: \(branch.pendingCash) грн")
                                    .font(.caption2).foregroundColor(palette.textSecondary)

                                if branch.isOpen {
                                    HStack(spacing: 8) {
                                        Button { vm.upgradeBusinessBranch(branch.id) } label: {
                                            Text("Апгрейд (\(branch.level * 8000))")
                                                .font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 7)
                                                .background(palette.accent).foregroundColor(.white).cornerRadius(8)
                                        }
                                        Button { vm.hireBranchStaff(branch.id) } label: {
                                            Text("Нанять (4000)")
                                                .font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 7)
                                                .background(palette.mint).foregroundColor(.black).cornerRadius(8)
                                        }
                                    }
                                } else {
                                    Button { vm.openBusinessBranch(branch.id) } label: {
                                        Text("Открыть точку (15 000 грн)")
                                            .font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 8)
                                            .background(palette.gold).foregroundColor(.black).cornerRadius(8)
                                    }
                                }
                            }
                            .padding(10).background(palette.card).cornerRadius(12)
                        }
                    }
                    .padding(14)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .cornerRadius(16)

                    // Динамическая таблица лидеров
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Таблица лидеров lvzh_shop").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Капитал: \(vm.netWorth) грн • Покупок: \(vm.purchasesCount) шт.")
                            .font(.caption).foregroundColor(palette.textSecondary)

                        ForEach(vm.leaderboard) { entry in
                            HStack(spacing: 10) {
                                Text("#\(entry.rank)")
                                    .font(.headline.weight(.black))
                                    .foregroundColor(entry.rank <= 3 ? palette.gold : palette.textSecondary)
                                    .frame(width: 32)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.nickname)
                                        .font(.subheadline.weight(.black))
                                        .foregroundColor(entry.isPlayer ? palette.accent : palette.textPrimary)
                                    Text("\(entry.roleTitle) • Покупок: \(entry.purchasesCount)")
                                        .font(.caption2).foregroundColor(palette.textSecondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(entry.capital) грн")
                                        .font(.caption.weight(.black)).foregroundColor(palette.textPrimary)
                                    Text("Очки: \(entry.score)")
                                        .font(.caption2).foregroundColor(palette.textSecondary)
                                }
                            }
                            .padding(10)
                            .background(entry.isPlayer ? palette.accent.opacity(0.14) : palette.bg)
                            .cornerRadius(12)
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    // Сейф, займы и навыки
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сейф, займы и навыки").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Сейф: \(vm.safeVault) грн • Долг: \(vm.debtAmount) грн").font(.caption).foregroundColor(palette.textSecondary)
                        HStack(spacing: 8) {
                            Button { vm.moveToSafe(amount: 5000) } label: {
                                Text("В сейф 5 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                            }
                            Button { vm.withdrawFromSafe(amount: 5000) } label: {
                                Text("Из сейфа 5 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.bg).foregroundColor(palette.textPrimary).cornerRadius(10)
                            }
                            if vm.debtAmount == 0 {
                                Button { vm.takeLoan() } label: {
                                    Text("Займ +12 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                }
                            } else {
                                Button { vm.repayLoan() } label: {
                                    Text("Вернуть \(vm.debtAmount)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }

                        HStack(spacing: 8) {
                            Button { vm.upgradePerk("eye") } label: {
                                Text("Осмотр ур.\(vm.perkEye)").font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 8).background(palette.bg).cornerRadius(10)
                            }
                            Button { vm.upgradePerk("talk") } label: {
                                Text("Торг ур.\(vm.perkTalk)").font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 8).background(palette.bg).cornerRadius(10)
                            }
                            Button { vm.upgradePerk("radar") } label: {
                                Text("Логистика ур.\(vm.perkRadar)").font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 8).background(palette.bg).cornerRadius(10)
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    // Контракты и аукцион
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Контракты и аукцион").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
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
                    }
                    .padding(14).background(palette.card).cornerRadius(16)
                }
                .padding(14).padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Бизнес и лидеры")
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
                        Text("Дизайн и оформление").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)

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
                                Text("Забрать бонус от lvzh (+7 000 грн)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Район и адрес доставки").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Picker("Район мира", selection: $vm.selectedDistrict) {
                            ForEach(WorldDistrict.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)
                        Text("\(vm.selectedCity), \(vm.selectedStreet)").font(.caption).foregroundColor(palette.textSecondary)
                        Text(vm.selectedBranch).font(.caption.weight(.bold)).foregroundColor(palette.accent)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Сохранение и статистика").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Автосохранение включено • Забанено скамеров: \(vm.bannedNicknames.count)").font(.caption).foregroundColor(palette.mint)
                        Text("Капитал: \(vm.netWorth) грн • Покупок: \(vm.purchasesCount) • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн").font(.caption).foregroundColor(palette.textSecondary)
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

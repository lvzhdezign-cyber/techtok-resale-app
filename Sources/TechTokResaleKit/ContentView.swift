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

public enum ItemCategory: String, CaseIterable, Codable, Sendable {
    case tech = "Техника"
    case cars = "Машины"
    case vacuums = "Пылесосы"
}

public enum WorldDistrict: String, CaseIterable, Sendable {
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

public enum MarketEvent: String, CaseIterable, Sendable {
    case techBoom = "Бум на технику (+12%)"
    case autoWave = "Ажиотаж на машины (+10%)"
    case cleanSeason = "Сезон чистоты: пылесосы в топе"
    case calmWorld = "Спокойный день в lvzh_shop"
}

struct ThemePalette {
    let isDark: Bool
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

    init(mode: AppThemeMode, preset: CartoonAccentPreset) {
        self.isDark = (mode == .dark)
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

public enum NegotiatorStyle: String, CaseIterable, Sendable {
    case bargainHunter = "Жёсткий перекуп"
    case friendlyPupsik = "Душевный пупсик"
    case pickyBuyer = "Дотошный клиент"
    case hurrier = "Торопыга"
    case bargainKid = "Любитель халявы"
    case collector = "Коллекционер"
}

public struct CatalogLotItem: Identifiable, Sendable {
    public let id = UUID()
    public let category: ItemCategory
    public let brand: String
    public let title: String
    public let spec: String
    public let marketPrice: Int
    public let demandLabel: String
    public let accentColor: Color
    public let symbolName: String
    public let isPhoneShape: Bool
    public let minLevel: Int
}

public struct SellerProfile: Codable, Sendable {
    public let nickname: String
    public let rating: Double
    public let reviewsCount: Int
    public let salesCount: Int
    public let city: String
}

public struct MarketListing: Identifiable, Sendable {
    public let id = UUID()
    public let item: CatalogLotItem
    public var askPrice: Int
    public var condition: LotCondition
    let seller: SellerProfile
    public var descriptionText: String
    public var isHotDeal: Bool = false
    public var isMysteryBox: Bool = false
    public var isChecked: Bool = false
    public var isSold: Bool = false
}

public struct AuctionLot: Identifiable, Sendable {
    public let id = UUID()
    public let item: CatalogLotItem
    public let condition: LotCondition
    public var currentBid: Int
    public let buyNowPrice: Int
    public var bidsCount: Int
    public var isClaimed: Bool = false
}

public struct InventoryLot: Identifiable, Sendable {
    public let id = UUID()
    public let item: CatalogLotItem
    public let buyPrice: Int
    public var spentOnPrep: Int = 0
    public var condition: LotCondition
    public var isPolished: Bool = false
    public var hasGlassOrProtect: Bool = false
    public var hasExtraKit: Bool = false
    public var isBoosted: Bool = false
    public var listedPrice: Int? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let bonus = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
        return Int(Double(item.marketPrice) * condition.priceMultiplier * bonus)
    }

    public var refurbishedValue: Int {
        let bonus = 1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * bonus)
    }
}

public struct DealRecord: Identifiable, Sendable {
    public let id = UUID()
    public let title: String
    public let category: ItemCategory
    public let buyPrice: Int
    public let sellPrice: Int
    public let netProfit: Int
    public let partnerName: String
}

public struct ContractTask: Identifiable, Sendable {
    public let id = UUID()
    public let title: String
    public let rewardMoney: Int
    public let rewardXp: Int
    public var isCompleted: Bool = false
}

public struct ChatMessage: Identifiable, Sendable {
    public let id = UUID()
    public let isFromUser: Bool
    public let text: String
    public let time: String
}

public enum ChatKind: Sendable {
    case buyingFromSeller(listingId: UUID)
    case sellingToBuyer(lotId: UUID)
}

public struct ChatSession: Identifiable, Sendable {
    public let id = UUID()
    public let kind: ChatKind
    public let title: String
    public let category: ItemCategory
    public let subtitle: String
    public let partnerName: String
    public let partnerRating: Double
    public let style: NegotiatorStyle
    public var askingPrice: Int
    public var currentOffer: Int
    public var priceLimit: Int
    public var patience: Int = 3
    public var mood: String = "Спокоен"
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
}

struct CartoonLotPreview: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let palette: ThemePalette
    var width: CGFloat = 84
    var height: CGFloat = 98

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.34), palette.accent.opacity(0.14)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(palette.isDark ? 0.55 : 0.28), lineWidth: 1.5)
                )
                .frame(width: width, height: height)

            if item.isPhoneShape {
                let w = min(width * 0.58, height * 0.78)
                let h = height * 0.84

                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [item.accentColor, item.accentColor.opacity(0.65)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: w, height: h)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.black.opacity(0.8), lineWidth: 2)
                        )

                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.11, green: 0.15, blue: 0.24), item.accentColor.opacity(0.42)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: w - 6, height: h - 6)

                    Capsule()
                        .fill(Color.black)
                        .frame(width: w * 0.36, height: 5)
                        .offset(y: -h * 0.33)

                    if condition == .broken {
                        Path { p in
                            p.move(to: CGPoint(x: w * 0.65, y: h * 0.15))
                            p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.40))
                            p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.58))
                            p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.82))
                        }
                        .stroke(Color.white.opacity(0.95), lineWidth: 1.8)
                        .frame(width: w - 6, height: h - 6)
                    } else if condition == .weakPart {
                        Image(systemName: "battery.0")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(.red)
                            .padding(4)
                            .background(Color.black.opacity(0.72))
                            .cornerRadius(6)
                    } else if condition == .dirtyBug {
                        Image(systemName: "ant.fill")
                            .font(.system(size: 12))
                            .foregroundColor(palette.gold)
                            .padding(4)
                            .background(Color.black.opacity(0.72))
                            .clipShape(Circle())
                    } else if condition == .refurbished {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 13))
                            .foregroundColor(palette.mint)
                            .padding(3)
                            .background(Color.black.opacity(0.65))
                            .clipShape(Circle())
                            .offset(x: w * 0.24, y: h * 0.24)
                    }
                }
            } else {
                VStack(spacing: 5) {
                    Image(systemName: item.symbolName)
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(
                            Circle()
                                .fill(item.accentColor)
                                .overlay(Circle().stroke(Color.black.opacity(0.78), lineWidth: 1.5))
                        )
                    Text(item.category.rawValue.uppercased())
                        .font(.system(size: 7.5, weight: .black))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.84))
                        .foregroundColor(palette.mint)
                        .cornerRadius(5)
                }
            }

            VStack {
                HStack {
                    Text(item.brand.uppercased())
                        .font(.system(size: 8, weight: .black))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.84))
                        .foregroundColor(palette.mint)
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
    @Published public var themeMode: AppThemeMode = .light
    @Published public var accentPreset: CartoonAccentPreset = .mintPop
    @Published public var selectedDistrict: WorldDistrict = .techHub
    @Published public var selectedCategory: ItemCategory = .tech
    @Published public var marketEvent: MarketEvent = .techBoom

    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var aggressiveBargain: Bool = false
    @Published public var hapticsEnabled: Bool = true

    @Published public var balance: Int = 50000
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var totalProfit: Int = 0
    @Published public var bestDealProfit: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var xp: Int = 0
    @Published public var reputation: Double = 4.9
    @Published public var worldDay: Int = 1
    @Published public var bonusClaimed: Bool = false

    @Published public var searchText: String = ""
    @Published public var selectedConditionFilter: String = "Все"

    @Published public var listings: [MarketListing] = []
    @Published public var auctionLots: [AuctionLot] = []
    @Published public var inventory: [InventoryLot] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var contracts: [ContractTask] = []
    @Published public var bannerMessage: String? = nil

    public var level: Int { 1 + (xp / 150) }
    public var xpInCurrentLevel: Int { xp % 150 }

    public var levelTitle: String {
        switch level {
        case 1: return "Житель lvzh_shop"
        case 2: return "Делец района"
        case 3: return "Мастер торга"
        case 4: return "Король мастерской"
        default: return "Босс мира lvzh_shop"
        }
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
        let topPrice = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.restored.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition)
    }

    public let catalog: [CatalogLotItem] = [
        // Техника
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 11", spec: "128 ГБ", marketPrice: 12500, demandLabel: "Хит lvzh_shop", accentColor: .purple, symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 12", spec: "128 ГБ", marketPrice: 16500, demandLabel: "Топ спрос", accentColor: .blue, symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Samsung", title: "Galaxy A54", spec: "128 ГБ", marketPrice: 10500, demandLabel: "Бодрый", accentColor: .teal, symbolName: "smartphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "iPhone 14", spec: "128 ГБ", marketPrice: 24000, demandLabel: "Хит продаж", accentColor: .pink, symbolName: "iphone", isPhoneShape: true, minLevel: 1),
        CatalogLotItem(category: .tech, brand: "Apple", title: "MacBook Air M2", spec: "16/256 ГБ", marketPrice: 38000, demandLabel: "Флагман", accentColor: .indigo, symbolName: "laptopcomputer", isPhoneShape: false, minLevel: 2),
        CatalogLotItem(category: .tech, brand: "Sony", title: "PlayStation 5 Slim", spec: "1 ТБ", marketPrice: 21000, demandLabel: "Консоль", accentColor: .purple, symbolName: "gamecontroller.fill", isPhoneShape: false, minLevel: 1),

        // Машины
        CatalogLotItem(category: .cars, brand: "BMW", title: "BMW E46 320i", spec: "2.2 • Механика", marketPrice: 185000, demandLabel: "Драйв", accentColor: .blue, symbolName: "car.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Volkswagen", title: "Golf Mk5 GTI", spec: "2.0 Turbo", marketPrice: 210000, demandLabel: "Хот-хэтч", accentColor: .red, symbolName: "car.side.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Toyota", title: "Prius Hybrid", spec: "1.8 Автомат", marketPrice: 195000, demandLabel: "Надёжный", accentColor: .teal, symbolName: "car.2.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Audi", title: "A4 B7 Avant", spec: "2.0 TDI", marketPrice: 165000, demandLabel: "Универсал", accentColor: .indigo, symbolName: "car.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .cars, brand: "Skoda", title: "Octavia A5", spec: "1.6 MPI", marketPrice: 150000, demandLabel: "Классика", accentColor: .green, symbolName: "car.side.fill", isPhoneShape: false, minLevel: 1),

        // Пылесосы
        CatalogLotItem(category: .vacuums, brand: "Dyson", title: "Dyson V11 Detect", spec: "Беспроводной", marketPrice: 18500, demandLabel: "Топ чистка", accentColor: .purple, symbolName: "wind", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Xiaomi", title: "Robot Vacuum X20", spec: "Робот + станция", marketPrice: 16000, demandLabel: "Умный дом", accentColor: .cyan, symbolName: "circle.grid.cross.fill", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Karcher", title: "WD 3 Wet & Dry", spec: "Сухой / Влажный", marketPrice: 6200, demandLabel: "Мощный", accentColor: .orange, symbolName: "sparkles", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Dreame", title: "Dreame L20 Ultra", spec: "Лазер + мытьё", marketPrice: 24500, demandLabel: "Премиум", accentColor: .teal, symbolName: "tornado", isPhoneShape: false, minLevel: 1),
        CatalogLotItem(category: .vacuums, brand: "Philips", title: "SpeedPro Max", spec: "Циклонный", marketPrice: 9800, demandLabel: "Лёгкий", accentColor: .blue, symbolName: "fanblades.fill", isPhoneShape: false, minLevel: 1)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, reviewsCount: 34, salesCount: 29, city: "Мир lvzh_shop • Центр"),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, reviewsCount: 21, salesCount: 18, city: "Мир lvzh_shop • Парк"),
        SellerProfile(nickname: "auto_boss", rating: 4.5, reviewsCount: 88, salesCount: 112, city: "Мир lvzh_shop • Автозона"),
        SellerProfile(nickname: "clean_master", rating: 5.0, reviewsCount: 52, salesCount: 61, city: "Мир lvzh_shop • Дом-квартал"),
        SellerProfile(nickname: "denis_ua", rating: 4.2, reviewsCount: 17, salesCount: 8, city: "Мир lvzh_shop • Барахолка")
    ]

    private let buyerNames = ["pupsik_buyer", "kira_lvzh", "roman_torg", "vika_plus", "serg_pro", "nazar_shop"]

    public var conditionFilterOptions: [String] {
        ["Все"] + LotCondition.allCases.map { $0.rawValue }
    }

    public var filteredListings: [MarketListing] {
        let base = listings.filter { item in
            guard !item.isSold && item.item.category == selectedCategory else { return false }
            let matchesCond = (selectedConditionFilter == "Все") || (item.condition.rawValue == selectedConditionFilter)
            let matchesProfit = !onlyProfitable || (estimatedNetProfit(for: item) > 0)
            let matchesHot = !onlyHotDeals || item.isHotDeal
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.item.title.lowercased().contains(q)
                || item.item.brand.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)
            return matchesCond && matchesProfit && matchesHot && matchesQuery
        }

        switch sortMode {
        case .smart: return base.sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
        case .priceLow: return base.sorted { $0.askPrice < $1.askPrice }
        case .priceHigh: return base.sorted { $0.askPrice > $1.askPrice }
        }
    }

    public init() {
        setupContracts()
        refreshWorld(showBanner: false)
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Закрыть первую сделку в lvzh_shop", rewardMoney: 3000, rewardXp: 40),
            ContractTask(title: "Заработать +15 000 грн чистого профита", rewardMoney: 5000, rewardXp: 65),
            ContractTask(title: "Прокачать мастерскую до 2 уровня", rewardMoney: 4000, rewardXp: 50),
            ContractTask(title: "Собрать +40 000 грн чистого профита", rewardMoney: 9000, rewardXp: 100)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0: if dealsHistory.count >= 1 { completeContract(at: i) }
            case 1: if totalProfit >= 15000 { completeContract(at: i) }
            case 2: if workshopLevel >= 2 { completeContract(at: i) }
            case 3: if totalProfit >= 40000 { completeContract(at: i) }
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
            bannerMessage = "Бонус от lvzh уже получен сегодня"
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

        var generated: [MarketListing] = []
        for cat in ItemCategory.allCases {
            let pool = catalog.filter { $0.category == cat && $0.minLevel <= level + 1 }.shuffled()
            for (index, item) in pool.prefix(5).enumerated() {
                let isMystery = (index == 4 && Bool.random())
                let cond: LotCondition = isMystery ? .dirtyBug : LotCondition.allCases.randomElement()!
                let seller = sellers.randomElement()!
                let isHot = Bool.random()
                let factor = isHot ? Double.random(in: 0.78...0.89) : Double.random(in: 0.86...1.02)
                let ask = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * factor / 100) * 100)
                generated.append(MarketListing(
                    item: item,
                    askPrice: ask,
                    condition: cond,
                    seller: seller,
                    descriptionText: isMystery
                        ? "Тайный лот lvzh_shop: \(item.brand) \(item.title) (\(item.spec)). Внутри может быть удача или косяк."
                        : "\(item.brand) \(item.title) (\(item.spec)). Состояние: \(cond.rawValue). Район: \(seller.city).",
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
        guard balance >= amount else {
            bannerMessage = "Не хватает средств: нужно \(amount) грн"
            return
        }
        balance -= amount
        auctionLots[idx].currentBid = amount
        auctionLots[idx].bidsCount += 1
        auctionLots[idx].isClaimed = true
        xp += 35
        inventory.insert(InventoryLot(item: auctionLots[idx].item, buyPrice: amount, condition: auctionLots[idx].condition), at: 0)
        bannerMessage = "Лот \(auctionLots[idx].item.title) забран за \(amount) грн!"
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
            bannerMessage = "Осмотр пройден: состояние подтверждено"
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

        let style = NegotiatorStyle.allCases.randomElement()!
        let floorFactor: Double = (style == .bargainHunter || style == .bargainKid) ? 0.85 : (style == .friendlyPupsik ? 0.89 : 0.91)
        let floorPrice = max(1000, Int(Double(listing.askPrice) * floorFactor / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title,
            category: listing.item.category,
            subtitle: "Покупка • \(listing.item.category.rawValue)",
            partnerName: listing.seller.nickname,
            partnerRating: listing.seller.rating,
            style: style,
            askingPrice: listing.askPrice,
            currentOffer: startOffer,
            priceLimit: floorPrice,
            patience: (style == .hurrier) ? 2 : 4,
            mood: "Торгуется",
            messages: [
                ChatMessage(
                    isFromUser: true,
                    text: "Привет! \(listing.item.title) ещё актуально? Предлагаю \(startOffer) грн.",
                    time: nowString()
                ),
                ChatMessage(
                    isFromUser: false,
                    text: "Здарова! Прошу \(listing.askPrice) грн, дешевле \(floorPrice) грн не смогу отдать. Напиши, что думаешь!",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Открыт чат с @\(listing.seller.nickname)"
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }), !listings[idx].isSold else { return }
        guard balance >= price else {
            bannerMessage = "Недостаточно средств: нужно \(price) грн"
            return
        }
        balance -= price
        listings[idx].isSold = true
        xp += 25
        inventory.insert(InventoryLot(item: listing.item, buyPrice: price, condition: listing.condition), at: 0)
        bannerMessage = "Куплено: \(listing.item.title) за \(price) грн (+25 XP)"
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
        dealsHistory.insert(DealRecord(title: "\(lot.item.title) (опт)", category: lot.item.category, buyPrice: lot.totalInvested, sellPrice: quickPrice, netProfit: profit, partnerName: "lvzh_opt"), at: 0)
        inventory.remove(at: idx)
        refreshContracts()
        bannerMessage = "Оптовый сбыт за \(quickPrice) грн (\(profit >= 0 ? "+\(profit)" : "\(profit)") грн)"
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        inventory[idx].listedPrice = price
        let lot = inventory[idx]

        let buyer = buyerNames.randomElement()!
        let rating = Double.random(in: 4.3...5.0).rounded(toPlaces: 1)
        let style = NegotiatorStyle.allCases.randomElement()!
        let ceilingMult: Double = (style == .bargainHunter || style == .bargainKid) ? 0.93 : 1.03
        let ceiling = max(1200, Int(Double(price) * ceilingMult / 100) * 100)
        let initial = max(1000, Int(Double(price) * 0.80 / 100) * 100)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id),
            title: lot.item.title,
            category: lot.item.category,
            subtitle: "Продажа • \(lot.item.category.rawValue)",
            partnerName: buyer,
            partnerRating: rating,
            style: style,
            askingPrice: price,
            currentOffer: initial,
            priceLimit: ceiling,
            patience: (style == .hurrier) ? 2 : 4,
            mood: "Присматривается",
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! Смотрю \(lot.item.title) за \(price) грн. Пока готов предложить \(initial) грн — поторгуемся?",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Выставлено за \(price) грн! Написал @\(buyer)"
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }

        chats[idx].messages.append(ChatMessage(isFromUser: true, text: trimmed, time: nowString()))
        if chats[idx].isClosed {
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Сделка уже завершена, но спасибо за сообщение!", time: nowString()))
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
                return "Красава, \(proposed) грн по рукам! Жми кнопку сделки, забирай \(session.title)."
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
            return "Аппарат \(session.title) в разделе «\(session.category.rawValue)». Сейчас держу \(session.currentOffer) грн — предлагай свой вариант!"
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

        switch chats[idx].kind {
        case .buyingFromSeller(let listingId):
            guard balance >= price else {
                bannerMessage = "Не хватает денег: нужно \(price) грн"
                return
            }
            balance -= price
            xp += 30
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                inventory.insert(InventoryLot(item: listings[lIdx].item, buyPrice: price, condition: listings[lIdx].condition), at: 0)
            }
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Сделка закрыта за \(price) грн! Лот у тебя на складе.", time: nowString()))
            bannerMessage = "Куплено за \(price) грн (+30 XP)"

        case .sellingToBuyer(let lotId):
            let invested = inventory.first(where: { $0.id == lotId })?.totalInvested ?? 0
            let profit = price - invested
            balance += price
            totalProfit += profit
            if profit > bestDealProfit { bestDealProfit = profit }
            xp += 60
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Оплатил \(price) грн! Отличная сделка в lvzh_shop.", time: nowString()))
            dealsHistory.insert(DealRecord(title: title, category: cat, buyPrice: invested, sellPrice: price, netProfit: profit, partnerName: partner), at: 0)
            inventory.removeAll { $0.id == lotId }
            refreshContracts()
            bannerMessage = "Продано за \(price) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн"
        }
    }

    public func clearClosedChats() {
        chats.removeAll { $0.isClosed }
        bannerMessage = "Закрытые чаты очищены"
    }

    public func resetGame() {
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
        inventory.removeAll()
        chats.removeAll()
        dealsHistory.removeAll()
        setupContracts()
        refreshWorld(showBanner: false)
        bannerMessage = "Мир lvzh_shop перезапущен с 50 000 грн"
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
        let palette = ThemePalette(mode: vm.themeMode, preset: vm.accentPreset)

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
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(palette.card)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))

                // Категории: Техника / Машины / Пылесосы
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

                // Фильтры и сортировка
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button {
                            vm.onlyProfitable.toggle()
                        } label: {
                            Text(vm.onlyProfitable ? "Только профит ✓" : "Выгодные")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(vm.onlyProfitable ? palette.mint : palette.card)
                                .foregroundColor(vm.onlyProfitable ? .black : palette.textPrimary)
                                .cornerRadius(14)
                        }

                        Button {
                            vm.onlyHotDeals.toggle()
                        } label: {
                            Text(vm.onlyHotDeals ? "Скидки ✓" : "Скидки")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(vm.onlyHotDeals ? palette.accent : palette.card)
                                .foregroundColor(vm.onlyHotDeals ? .white : palette.textPrimary)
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
                                    CartoonLotPreview(item: listing.item, condition: listing.condition, palette: palette)
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text("\(listing.item.title) • \(listing.item.spec)")
                                                .font(.subheadline.weight(.black))
                                                .foregroundColor(palette.textPrimary)
                                                .lineLimit(1)
                                            if listing.isMysteryBox {
                                                Text("ТАЙНА")
                                                    .font(.system(size: 8, weight: .black))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(palette.accent)
                                                    .foregroundColor(.white)
                                                    .cornerRadius(5)
                                            } else if listing.isHotDeal {
                                                Text("СКИДКА")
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

                                        Text("\(listing.condition.rawValue) • Ресурс \(listing.condition.wearPercent)%")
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
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(palette.isDark ? 0.45 : 0.25), lineWidth: 1.5))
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
        }
    }
}

struct ListingDetailSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let listing: MarketListing
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    private var current: MarketListing {
        vm.listings.first(where: { $0.id == listing.id }) ?? listing
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        CartoonLotPreview(item: current.item, condition: current.condition, palette: palette, width: 102, height: 120)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(current.item.title)
                                .font(.title3.weight(.black))
                                .foregroundColor(palette.textPrimary)
                            Text("\(current.item.category.rawValue) • \(current.item.spec)")
                                .font(.caption)
                                .foregroundColor(palette.textSecondary)
                            Text("Цена лота: \(current.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(palette.accent)
                            Text("После ребилда: ~\(Int(Double(vm.adjustedMarketPrice(for: current.item)) * LotCondition.refurbished.priceMultiplier)) грн")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color(red: 0.04, green: 0.65, blue: 0.32))
                        }
                    }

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
                        Text("Купить за \(current.askPrice) грн")
                            .font(.headline.weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(Color.black).foregroundColor(palette.mint).cornerRadius(14)
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Лот lvzh_shop")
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
                CartoonLotPreview(item: lot.item, condition: lot.condition, palette: palette, width: 76, height: 88)
                VStack(alignment: .leading, spacing: 3) {
                    Text(lot.item.title).font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                    Text("\(lot.item.category.rawValue) • Вложено: \(lot.totalInvested) грн").font(.caption).foregroundColor(palette.textSecondary)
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
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(palette.isDark ? 0.45 : 0.25), lineWidth: 1.5))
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
                        Text("В сейфе: \(vm.safeVault) грн • Долг: \(vm.debtAmount) грн").font(.caption).foregroundColor(palette.textSecondary)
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
                                CartoonLotPreview(item: lot.item, condition: lot.condition, palette: palette, width: 70, height: 82)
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
                        Text("Контракты").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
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
                        Text("Настройки lvzh_shop").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)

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
                        Text("Статистика").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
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

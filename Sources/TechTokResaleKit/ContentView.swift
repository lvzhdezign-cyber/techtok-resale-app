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

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде"
    case priceLow = "Дешевле"
    case priceHigh = "Дороже"
}

public enum MarketTrend: String, CaseIterable, Sendable {
    case appleBoom = "Бум на Apple (+12%)"
    case androidSurge = "Спрос на Android (+10%)"
    case repairRush = "Дефицит деталей (+20% ремонт)"
    case calmMarket = "Спокойный рынок"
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

public enum PhoneCondition: String, CaseIterable, Codable, Sendable {
    case brokenScreen = "Битый экран"
    case weakBattery = "Севший АКБ"
    case dirtyOrBug = "Грязный / Лагает"
    case good = "Хорошее"
    case refurbished = "После ремонта"

    public var baseRepairCost: Int {
        switch self {
        case .brokenScreen: return 2200
        case .weakBattery: return 1100
        case .dirtyOrBug: return 600
        case .good, .refurbished: return 0
        }
    }

    public var priceMultiplier: Double {
        switch self {
        case .brokenScreen: return 0.52
        case .weakBattery: return 0.72
        case .dirtyOrBug: return 0.76
        case .good: return 0.95
        case .refurbished: return 1.15
        }
    }

    var badgeColor: Color {
        switch self {
        case .brokenScreen: return Color(red: 0.95, green: 0.22, blue: 0.28)
        case .weakBattery: return Color(red: 0.98, green: 0.54, blue: 0.10)
        case .dirtyOrBug: return Color(red: 0.62, green: 0.30, blue: 0.96)
        case .good: return Color(red: 0.14, green: 0.58, blue: 0.98)
        case .refurbished: return Color(red: 0.05, green: 0.72, blue: 0.46)
        }
    }

    var batteryHealth: Int {
        switch self {
        case .brokenScreen: return 84
        case .weakBattery: return 61
        case .dirtyOrBug: return 78
        case .good: return 92
        case .refurbished: return 100
        }
    }

    var diagnosticsText: String {
        switch self {
        case .brokenScreen: return "Стекло в трещинах, сенсор и биометрия откликаются"
        case .weakBattery: return "Батарея просела, быстро садится под нагрузкой"
        case .dirtyOrBug: return "Забиты сетки динамиков, система просит сброс/чистку"
        case .good: return "Рабочий смартфон без критичных поломок"
        case .refurbished: return "Полный ребилд: чистка, тест узлов, свежий АКБ"
        }
    }
}

public enum NegotiatorStyle: String, CaseIterable, Sendable {
    case bargainHunter = "Жёсткий перекуп"
    case pickyBuyer = "Дотошный клиент"
    case fairTrader = "Обычный игрок"
    case hurrier = "Торопыга"
    case bargainKid = "Любитель халявы"
    case collector = "Коллекционер"
}

public struct PhoneCatalogItem: Identifiable, Sendable {
    public let id = UUID()
    public let brand: String
    public let model: String
    public let storage: String
    public let marketPrice: Int
    public let demandLabel: String
    public let accentColor: Color
    public let isApple: Bool
    public let minLevel: Int
}

public struct SellerProfile: Codable, Sendable {
    public let nickname: String
    public let rating: Double
    public let reviewsCount: Int
    public let salesCount: Int
    public let purchasesCount: Int
    public let city: String
}

public struct MarketListing: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public var askPrice: Int
    public var condition: PhoneCondition
    let seller: SellerProfile
    public var descriptionText: String
    public var isHotDeal: Bool = false
    public var isMysteryBox: Bool = false
    public var isChecked: Bool = false
    public var isSold: Bool = false
}

public struct InventoryPhone: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public let buyPrice: Int
    public var spentOnPrep: Int = 0
    public var condition: PhoneCondition
    public var isPolished: Bool = false
    public var hasGlass: Bool = false
    public var hasKit: Bool = false
    public var isBoosted: Bool = false
    public var listedPrice: Int? = nil

    public var totalInvested: Int {
        buyPrice + spentOnPrep
    }

    public var currentValue: Int {
        let base = Double(catalogItem.marketPrice) * condition.priceMultiplier
        let bonus = 1.0 + (isPolished ? 0.06 : 0.0) + (hasGlass ? 0.04 : 0.0) + (hasKit ? 0.05 : 0.0) + (isBoosted ? 0.04 : 0.0)
        return Int(base * bonus)
    }

    public var refurbishedValue: Int {
        let base = Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier
        let bonus = 1.0 + (isPolished ? 0.06 : 0.0) + (hasGlass ? 0.04 : 0.0) + (hasKit ? 0.05 : 0.0) + (isBoosted ? 0.04 : 0.0)
        return Int(base * bonus)
    }
}

public struct DealRecord: Identifiable, Sendable {
    public let id = UUID()
    public let title: String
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
    case sellingToBuyer(phoneId: UUID)
}

public struct ChatSession: Identifiable, Sendable {
    public let id = UUID()
    public let kind: ChatKind
    public let title: String
    public let subtitle: String
    public let partnerName: String
    public let partnerRating: Double
    public let style: NegotiatorStyle
    public var askingPrice: Int
    public var currentOffer: Int
    public var priceCeilingOrFloor: Int
    public var patience: Int = 3
    public var mood: String = "Спокоен"
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
}

struct CartoonPhoneView: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    let palette: ThemePalette
    var width: CGFloat = 82
    var height: CGFloat = 96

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

                if item.isApple {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: w * 0.36, height: 5)
                        .offset(y: -h * 0.33)
                } else {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 6, height: 6)
                        .offset(y: -h * 0.33)
                }

                if condition == .brokenScreen {
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.65, y: h * 0.15))
                        p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.40))
                        p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.58))
                        p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.82))
                    }
                    .stroke(Color.white.opacity(0.95), lineWidth: 1.8)
                    .frame(width: w - 6, height: h - 6)
                } else if condition == .weakBattery {
                    Image(systemName: "battery.0")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.red)
                        .padding(4)
                        .background(Color.black.opacity(0.72))
                        .cornerRadius(6)
                } else if condition == .dirtyOrBug {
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
    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var hapticsEnabled: Bool = true
    @Published public var marketTrend: MarketTrend = .appleBoom

    @Published public var balance: Int = 25000
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var totalProfit: Int = 0
    @Published public var bestDealProfit: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var xp: Int = 0
    @Published public var reputation: Double = 4.8
    @Published public var bonusClaimed: Bool = false

    @Published public var searchText: String = ""
    @Published public var selectedModelFilter: String = "Все"
    @Published public var selectedConditionFilter: String = "Все"

    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryPhone] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var contracts: [ContractTask] = []
    @Published public var bannerMessage: String? = nil

    public var level: Int {
        1 + (xp / 150)
    }

    public var xpInCurrentLevel: Int {
        xp % 150
    }

    public var levelTitle: String {
        switch level {
        case 1: return "Новичок lvzh_shop"
        case 2: return "Хантер лотов"
        case 3: return "Мастер торга"
        case 4: return "Король мастерской"
        default: return "Босс реселла"
        }
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue - debtAmount
    }

    private func trendMultiplier(for item: PhoneCatalogItem) -> Double {
        switch marketTrend {
        case .appleBoom:
            return item.isApple ? 1.12 : 1.0
        case .androidSurge:
            return item.isApple ? 1.0 : 1.10
        case .repairRush, .calmMarket:
            return 1.0
        }
    }

    public func adjustedMarketPrice(for item: PhoneCatalogItem) -> Int {
        Int(Double(item.marketPrice) * trendMultiplier(for: item))
    }

    public func effectiveRepairCost(for condition: PhoneCondition) -> Int {
        guard condition.baseRepairCost > 0 else { return 0 }
        let levelDiscount = max(0.58, 1.0 - Double(workshopLevel - 1) * 0.10)
        let trendMult = (marketTrend == .repairRush) ? 1.20 : 1.0
        return max(250, Int(Double(condition.baseRepairCost) * levelDiscount * trendMult / 50) * 50)
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let topPrice = Int(Double(adjustedMarketPrice(for: listing.catalogItem)) * PhoneCondition.refurbished.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition)
    }

    public let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, demandLabel: "Хит lvzh_shop", accentColor: .purple, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, demandLabel: "Топ спрос", accentColor: .blue, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, demandLabel: "Бодрый", accentColor: .teal, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, demandLabel: "Быстрый сбыт", accentColor: .cyan, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, demandLabel: "Редкий", accentColor: .green, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, demandLabel: "Высокая маржа", accentColor: .indigo, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, demandLabel: "Хит lvzh_shop", accentColor: .pink, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, demandLabel: "Стабильный", accentColor: .green, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, demandLabel: "Быстрый сбыт", accentColor: .orange, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, demandLabel: "Стиль", accentColor: .indigo, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, demandLabel: "Флагман", accentColor: Color(red: 0.45, green: 0.25, blue: 0.12), isApple: true, minLevel: 3),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, demandLabel: "Флагман", accentColor: .cyan, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, demandLabel: "Высокая маржа", accentColor: .blue, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "OnePlus", model: "12", storage: "256 ГБ", marketPrice: 25000, demandLabel: "Топ спрос", accentColor: .red, isApple: false, minLevel: 3)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_tech99", rating: 4.9, reviewsCount: 34, salesCount: 29, purchasesCount: 12, city: "Киев, Оболонь"),
        SellerProfile(nickname: "sasha_skupka", rating: 4.4, reviewsCount: 88, salesCount: 112, purchasesCount: 45, city: "Львов, Центр"),
        SellerProfile(nickname: "marina_k", rating: 5.0, reviewsCount: 11, salesCount: 4, purchasesCount: 19, city: "Днепр, Центр"),
        SellerProfile(nickname: "max_remsrv", rating: 4.8, reviewsCount: 52, salesCount: 61, purchasesCount: 9, city: "Одесса, Таирова"),
        SellerProfile(nickname: "denis_ua", rating: 4.1, reviewsCount: 17, salesCount: 8, purchasesCount: 23, city: "Харьков, Алексеевка"),
        SellerProfile(nickname: "katya_shop", rating: 4.9, reviewsCount: 64, salesCount: 73, purchasesCount: 15, city: "Киев, Позняки")
    ]

    private let buyerNames = ["artem_buyer", "olga_2001", "roman_torg", "vika_plus", "serg_pro", "nazar_mobile", "dima_flip", "kira_store"]

    public var modelFilterOptions: [String] {
        ["Все"] + catalog.map { $0.model }
    }

    public var conditionFilterOptions: [String] {
        ["Все"] + PhoneCondition.allCases.map { $0.rawValue }
    }

    public var filteredListings: [MarketListing] {
        let base = listings.filter { item in
            guard !item.isSold else { return false }
            let matchesModel = (selectedModelFilter == "Все") || (item.catalogItem.model == selectedModelFilter)
            let matchesCond = (selectedConditionFilter == "Все") || (item.condition.rawValue == selectedConditionFilter)
            let matchesProfit = !onlyProfitable || (estimatedNetProfit(for: item) > 0)
            let matchesHot = !onlyHotDeals || item.isHotDeal
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.catalogItem.model.lowercased().contains(q)
                || item.catalogItem.brand.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)
            return matchesModel && matchesCond && matchesProfit && matchesHot && matchesQuery
        }

        switch sortMode {
        case .smart:
            return base.sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
        case .priceLow:
            return base.sorted { $0.askPrice < $1.askPrice }
        case .priceHigh:
            return base.sorted { $0.askPrice > $1.askPrice }
        }
    }

    public init() {
        setupContracts()
        refreshMarket(showBanner: false)
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Закрыть первую сделку в lvzh_shop", rewardMoney: 2500, rewardXp: 40),
            ContractTask(title: "Заработать +12 000 грн чистого профита", rewardMoney: 4000, rewardXp: 60),
            ContractTask(title: "Прокачать мастерскую до 2 уровня", rewardMoney: 3500, rewardXp: 50),
            ContractTask(title: "Собрать +35 000 грн чистого профита", rewardMoney: 8000, rewardXp: 100)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0:
                if dealsHistory.count >= 1 { completeContract(at: i) }
            case 1:
                if totalProfit >= 12000 { completeContract(at: i) }
            case 2:
                if workshopLevel >= 2 { completeContract(at: i) }
            case 3:
                if totalProfit >= 35000 { completeContract(at: i) }
            default:
                break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Контракт выполнен: +\(contracts[idx].rewardMoney) грн и +\(contracts[idx].rewardXp) XP!"
    }

    public func cycleMarketTrend() {
        let all = MarketTrend.allCases
        if let idx = all.firstIndex(of: marketTrend) {
            marketTrend = all[(idx + 1) % all.count]
            bannerMessage = "Новый тренд: \(marketTrend.rawValue)"
        }
    }

    public func claimLvzhDrop() {
        guard !bonusClaimed else {
            bannerMessage = "Дроп от lvzh уже получен в этом раунде"
            return
        }
        bonusClaimed = true
        balance += 5000
        xp += 20
        bannerMessage = "Дроп от lvzh: +5 000 грн на баланс!"
    }

    public func moveToSafe(amount: Int) {
        let safe = min(balance, max(0, amount))
        guard safe > 0 else { return }
        balance -= safe
        safeVault += safe
        bannerMessage = "Переведено в сейф: \(safe) грн"
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take
        balance += take
        bannerMessage = "Снято из сейфа: \(take) грн"
    }

    public func takeLoan(amount: Int = 8000) {
        guard debtAmount == 0 else {
            bannerMessage = "Сначала закрой текущий займ (\(debtAmount) грн)"
            return
        }
        balance += amount
        debtAmount = Int(Double(amount) * 1.15)
        bannerMessage = "Взят займ \(amount) грн (к возврату \(debtAmount) грн)"
    }

    public func repayLoan() {
        guard debtAmount > 0 else { return }
        guard balance >= debtAmount else {
            bannerMessage = "Нужно \(debtAmount) грн на балансе для погашения"
            return
        }
        balance -= debtAmount
        debtAmount = 0
        xp += 25
        bannerMessage = "Займ полностью закрыт! (+25 XP)"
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

    public func refreshMarket(showBanner: Bool = true) {
        if Bool.random() {
            let all = MarketTrend.allCases
            if let idx = all.firstIndex(of: marketTrend) {
                marketTrend = all[(idx + 1) % all.count]
            }
        }

        let available = catalog.filter { $0.minLevel <= level + 1 }.shuffled()
        var generated: [MarketListing] = []
        for (index, item) in available.prefix(12).enumerated() {
            let isMystery = (index == 11 && Bool.random())
            let cond: PhoneCondition = isMystery ? .dirtyOrBug : PhoneCondition.allCases.randomElement()!
            let seller = sellers.randomElement()!
            let isHot = Bool.random()
            let discountFactor = isHot ? Double.random(in: 0.78...0.89) : Double.random(in: 0.86...1.02)
            let rawAsk = Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * discountFactor
            let ask = max(1500, Int(rawAsk / 50) * 50)
            generated.append(MarketListing(
                catalogItem: item,
                askPrice: ask,
                condition: cond,
                seller: seller,
                descriptionText: isMystery
                    ? "Коробка «в мешке» \(item.brand) \(item.model) \(item.storage). Внутри может быть живой аппарат или сюрприз."
                    : makeDescription(for: item, condition: cond),
                isHotDeal: isHot,
                isMysteryBox: isMystery
            ))
        }
        listings = generated
        if showBanner {
            bannerMessage = "Лента lvzh_shop обновлена"
        }
    }

    private func makeDescription(for item: PhoneCatalogItem, condition: PhoneCondition) -> String {
        switch condition {
        case .brokenScreen:
            return "\(item.brand) \(item.model) \(item.storage). На стекле трещины, но сенсор работает чётко. Отдаю как есть под ремонт."
        case .weakBattery:
            return "\(item.brand) \(item.model) \(item.storage). Аккумулятор подустал, быстро садится. Остальное в порядке."
        case .dirtyOrBug:
            return "\(item.brand) \(item.model) \(item.storage). Забиты сетки динамиков и накопился мусор, нужна чистка и сброс."
        case .good:
            return "\(item.brand) \(item.model) \(item.storage). Живой телефон, всё работает шустро, без критичных косяков."
        case .refurbished:
            return "\(item.brand) \(item.model) \(item.storage). Полностью обслужен и проверен, готов к работе."
        }
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let checkCost = 250
        guard balance >= checkCost else {
            bannerMessage = "Нужно \(checkCost) грн на проверку"
            return
        }
        balance -= checkCost
        listings[idx].isChecked = true

        if listings[idx].isMysteryBox {
            let roll = Int.random(in: 1...100)
            if roll <= 45 {
                listings[idx].condition = .good
                listings[idx].descriptionText = "Сюрприз! Внутри оказался живой \(listings[idx].catalogItem.model) в хорошем состоянии!"
                bannerMessage = "В коробке оказался живой аппарат!"
            } else {
                let bad: PhoneCondition = [.brokenScreen, .weakBattery].randomElement()!
                listings[idx].condition = bad
                bannerMessage = "В коробке найден дефект: \(bad.rawValue)"
            }
            return
        }

        if listings[idx].seller.rating < 4.5 && Bool.random() {
            let extraCond: PhoneCondition = [.brokenScreen, .weakBattery, .dirtyOrBug].randomElement()!
            listings[idx].condition = extraCond
            listings[idx].descriptionText += " [Осмотр выявил: \(extraCond.rawValue.lowercased())]"
            bannerMessage = "Нашли скрытый косяк: \(extraCond.rawValue)!"
        } else {
            bannerMessage = "Осмотр пройден: состояние соответствует"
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
        let floorFactor: Double = (style == .bargainHunter || style == .bargainKid) ? 0.85 : 0.91
        let floorPrice = max(1200, Int(Double(listing.askPrice) * floorFactor / 50) * 50)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.80 / 50) * 50)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: "\(listing.catalogItem.model) \(listing.catalogItem.storage)",
            subtitle: "Покупка у продавца",
            partnerName: listing.seller.nickname,
            partnerRating: listing.seller.rating,
            style: style,
            askingPrice: listing.askPrice,
            currentOffer: startOffer,
            priceCeilingOrFloor: floorPrice,
            patience: (style == .hurrier) ? 2 : 3,
            mood: "Настроен торговаться",
            messages: [
                ChatMessage(
                    isFromUser: true,
                    text: "Привет! \(listing.catalogItem.model) ещё актуально? Готов забрать за \(startOffer) грн.",
                    time: nowString()
                ),
                ChatMessage(
                    isFromUser: false,
                    text: "За \(startOffer) грн точно не отдам, прошу \(listing.askPrice) грн. Дешевле \(floorPrice) грн не опущусь.",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Чат с @\(listing.seller.nickname) открыт"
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

        let item = InventoryPhone(
            catalogItem: listing.catalogItem,
            buyPrice: price,
            condition: listing.condition
        )
        inventory.insert(item, at: 0)
        bannerMessage = "Куплено: \(listing.catalogItem.model) за \(price) грн (+25 XP)"
    }

    public func quickFlipPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        let phone = inventory[idx]
        let quickPrice = max(1000, Int(Double(phone.currentValue) * 0.88 / 50) * 50)
        let profit = quickPrice - phone.totalInvested
        balance += quickPrice
        totalProfit += profit
        if profit > bestDealProfit { bestDealProfit = profit }
        xp += 20
        dealsHistory.insert(
            DealRecord(title: "\(phone.catalogItem.model) (оптовик)", buyPrice: phone.totalInvested, sellPrice: quickPrice, netProfit: profit, partnerName: "lvzh_opt"),
            at: 0
        )
        inventory.remove(at: idx)
        refreshContracts()
        bannerMessage = "Оптовый сбыт за \(quickPrice) грн (\(profit >= 0 ? "+\(profit)" : "\(profit)") грн)"
    }

    public func repairPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        let cost = effectiveRepairCost(for: inventory[idx].condition)
        guard cost > 0 else {
            bannerMessage = "Этот телефон уже в отличном состоянии"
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

    public func polishPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }), !inventory[idx].isPolished else { return }
        let cost = 350
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на чистку"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isPolished = true
        xp += 15
        bannerMessage = "Чистка выполнена (+6% к оценке)"
    }

    public func addGlass(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }), !inventory[idx].hasGlass else { return }
        let cost = 250
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на стекло"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasGlass = true
        xp += 10
        bannerMessage = "Наклеено стекло (+4% к оценке)"
    }

    public func addKit(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }), !inventory[idx].hasKit else { return }
        let cost = 450
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на комплект"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].hasKit = true
        xp += 15
        bannerMessage = "Добавлен комплект (+5% к оценке)"
    }

    public func boostPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }), !inventory[idx].isBoosted else { return }
        let cost = 500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на продвижение"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isBoosted = true
        xp += 15
        bannerMessage = "Лот поднят в топ (+4% к оценке)"
    }

    public func listPhoneForSale(_ phoneId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        inventory[idx].listedPrice = price
        let phone = inventory[idx]

        if chats.contains(where: {
            if case .sellingToBuyer(let id) = $0.kind { return id == phoneId && !$0.isClosed }
            return false
        }) {
            bannerMessage = "Объявление уже активно в чатах"
            return
        }

        let buyer = buyerNames.randomElement()!
        let rating = Double.random(in: 4.3...5.0).rounded(toPlaces: 1)
        let style = NegotiatorStyle.allCases.randomElement()!
        let ceilingMult: Double = (style == .bargainHunter || style == .bargainKid) ? 0.93 : 1.03
        let maxCeiling = max(1500, Int(Double(price) * ceilingMult / 50) * 50)
        let initialOffer = max(1200, Int(Double(price) * 0.80 / 50) * 50)
        let title = "\(phone.catalogItem.model) \(phone.catalogItem.storage)"

        let session = ChatSession(
            kind: .sellingToBuyer(phoneId: phone.id),
            title: title,
            subtitle: "Продажа покупателю",
            partnerName: buyer,
            partnerRating: rating,
            style: style,
            askingPrice: price,
            currentOffer: initialOffer,
            priceCeilingOrFloor: maxCeiling,
            patience: (style == .hurrier) ? 2 : 3,
            mood: "Присматривается",
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! \(title) за \(price) грн — дороговато. Могу дать \(initialOffer) грн, как тебе?",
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
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Переписка уже завершена.", time: nowString()))
            return
        }

        let reply = generateDisputedReply(for: &chats[idx], message: trimmed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: nowString()))
    }

    public func adjustOffer(in chatId: UUID, delta: Int) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let proposed = max(1000, chats[idx].currentOffer + delta)
        chats[idx].messages.append(ChatMessage(
            isFromUser: true,
            text: "Предлагаю цену \(proposed) грн.",
            time: nowString()
        ))
        let reply = evaluateProposedPrice(&chats[idx], proposed: proposed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: nowString()))
    }

    private func evaluateProposedPrice(_ session: inout ChatSession, proposed: Int) -> String {
        switch session.kind {
        case .buyingFromSeller:
            let minAcceptable = session.priceCeilingOrFloor
            if proposed >= minAcceptable {
                session.currentOffer = proposed
                session.mood = "Доволен"
                return "Ладно, \(proposed) грн по рукам! Жми кнопку сделки, забирай."
            } else {
                session.patience -= 1
                session.mood = "Недоволен"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
                    reputation = max(1.0, (reputation - 0.1).rounded(toPlaces: 1))
                    return "Не, \(proposed) грн вообще не вариант. Я пас, удачи в поиске!"
                }
                let counter = max(minAcceptable, Int(Double(proposed + minAcceptable) / 2.0 / 50) * 50)
                session.currentOffer = counter
                return "Спорим: за \(proposed) грн не отдам, минимум \(counter) грн. Ниже никак!"
            }

        case .sellingToBuyer:
            let maxBudget = session.priceCeilingOrFloor
            if proposed <= maxBudget {
                session.currentOffer = proposed
                session.mood = "Готов брать"
                return "Договорились, за \(proposed) грн готов забрать! Жми кнопку сделки."
            } else {
                session.patience -= 1
                session.mood = "Спор"
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
                    session.mood = "Ушёл"
                    reputation = max(1.0, (reputation - 0.1).rounded(toPlaces: 1))
                    return "Слишком задираешь цену (\(proposed) грн). Я тогда возьму другой вариант, пока!"
                }
                let counter = min(maxBudget, Int(Double(proposed + session.currentOffer) / 2.0 / 50) * 50)
                session.currentOffer = max(session.currentOffer, counter)
                return "Не, \(proposed) грн для меня перебор! Мой потолок \(maxBudget) грн — сойдёмся на \(session.currentOffer) грн?"
            }
        }
    }

    private func generateDisputedReply(for session: inout ChatSession, message: String) -> String {
        let lower = message.lowercased()
        let nums = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let n = nums.first {
            return evaluateProposedPrice(&session, proposed: n)
        }

        if lower.contains("топ") || lower.contains("состоян") || lower.contains("косяк") {
            switch session.kind {
            case .buyingFromSeller:
                let counter = max(session.priceCeilingOrFloor, session.currentOffer + 250)
                session.currentOffer = min(session.askingPrice, counter)
                session.mood = "Торгуется"
                return "Если реально живой — давай \(session.currentOffer) грн, но ниже \(session.priceCeilingOrFloor) не упаду."
            case .sellingToBuyer:
                let bump = min(session.priceCeilingOrFloor, session.currentOffer + 250)
                session.currentOffer = bump
                session.mood = "Прикидывает"
                return "Окей, тогда накину до \(session.currentOffer) грн, больше бюджет не тянет."
            }
        }

        if lower.contains("сегодня") || lower.contains("забирай") || lower.contains("сразу") {
            session.mood = "Спешит"
            return "Понял, но цена \(session.currentOffer) грн пока обсуждается. Либо соглашаемся на \(session.currentOffer), либо спорим дальше."
        }

        session.patience -= 1
        if session.patience <= 0 {
            session.isClosed = true
            session.isWalkedAway = true
            session.mood = "Ушёл"
            return "Долго тянем, я пожалуй пройду мимо. Удачи!"
        }
        return "Давай по делу: мой вариант сейчас \(session.currentOffer) грн. Что решаем?"
    }

    public func completeDeal(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let price = chats[idx].currentOffer
        let partner = chats[idx].partnerName
        let title = chats[idx].title

        switch chats[idx].kind {
        case .buyingFromSeller(let listingId):
            guard balance >= price else {
                bannerMessage = "Не хватает денег на балансе для покупки за \(price) грн"
                return
            }
            balance -= price
            xp += 30
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                let owned = InventoryPhone(
                    catalogItem: listings[lIdx].catalogItem,
                    buyPrice: price,
                    condition: listings[lIdx].condition
                )
                inventory.insert(owned, at: 0)
            }
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Договорились! Забирай за \(price) грн, телефон на складе.", time: nowString()))
            bannerMessage = "Купил в торге за \(price) грн (+30 XP)"

        case .sellingToBuyer(let phoneId):
            let invested = inventory.first(where: { $0.id == phoneId })?.totalInvested ?? 0
            let profit = price - invested
            balance += price
            totalProfit += profit
            if profit > bestDealProfit { bestDealProfit = profit }
            xp += 60
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Отлично, беру за \(price) грн! Оплату отправил.", time: nowString()))
            dealsHistory.insert(
                DealRecord(title: title, buyPrice: invested, sellPrice: price, netProfit: profit, partnerName: partner),
                at: 0
            )
            inventory.removeAll { $0.id == phoneId }
            refreshContracts()
            bannerMessage = "Продано за \(price) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн (+60 XP)"
        }
    }

    public func clearClosedChats() {
        chats.removeAll { $0.isClosed }
        bannerMessage = "Закрытые чаты очищены"
    }

    public func resetProgress() {
        balance = 25000
        safeVault = 0
        debtAmount = 0
        totalProfit = 0
        bestDealProfit = 0
        workshopLevel = 1
        xp = 0
        reputation = 4.8
        bonusClaimed = false
        inventory.removeAll()
        chats.removeAll()
        dealsHistory.removeAll()
        setupContracts()
        refreshMarket(showBanner: false)
        bannerMessage = "Прогресс сброшен — старт в lvzh_shop с 25 000 грн"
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
                    .tabItem {
                        Label("Лента", systemImage: "bag.fill")
                    }

                StockTabView(vm: vm, palette: palette)
                    .tabItem {
                        Label("Склад", systemImage: "wrench.and.screwdriver.fill")
                    }

                ChatsTabView(vm: vm, palette: palette)
                    .tabItem {
                        Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill")
                    }

                ContractsTabView(vm: vm, palette: palette)
                    .tabItem {
                        Label("Контракты", systemImage: "rosette")
                    }

                SettingsProfileTabView(vm: vm, palette: palette)
                    .tabItem {
                        Label("Настройки", systemImage: "gearshape.fill")
                    }
            }
            .tint(palette.accent)
            .preferredColorScheme(palette.isDark ? .dark : .light)

            if let msg = vm.bannerMessage {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(palette.gold)
                    Text(msg)
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    Spacer()
                    Button {
                        withAnimation { vm.bannerMessage = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.black.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(palette.mint.opacity(0.55), lineWidth: 1.5)
                )
                .cornerRadius(14)
                .shadow(radius: 8)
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
                        HStack(spacing: 6) {
                            Text("lvzh_shop")
                                .font(.title3.weight(.black))
                                .foregroundColor(palette.mint)
                                .fixedSize()
                            Text("v1.0")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(palette.gold)
                                .foregroundColor(Color.black)
                                .cornerRadius(6)
                                .fixedSize()
                        }

                        VStack(alignment: .leading, spacing: 1) {
                            Text("Ур. \(vm.level) • \(vm.levelTitle)")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(palette.mint)
                                .lineLimit(1)
                            Text("Капитал: \(vm.netWorth) грн")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(1)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "wallet.pass.fill")
                                .font(.caption)
                                .foregroundColor(palette.mint)
                            Text("\(vm.balance) грн")
                                .font(.footnote.weight(.black))
                                .foregroundColor(.white)
                                .fixedSize()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.14))
                        .cornerRadius(12)

                        Button {
                            vm.refreshMarket()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.footnote.weight(.bold))
                                .foregroundColor(Color.black)
                                .padding(8)
                                .background(palette.mint)
                                .clipShape(Circle())
                        }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(palette.accent)
                        TextField("Поиск в lvzh_shop...", text: $vm.searchText)
                            .foregroundColor(palette.textPrimary)
                        if !vm.searchText.isEmpty {
                            Button {
                                vm.searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(palette.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(palette.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(palette.border, lineWidth: 1.5)
                    )
                    .cornerRadius(12)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [palette.headerTop, palette.headerBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button {
                            vm.cycleMarketTrend()
                        } label: {
                            Text(vm.marketTrend.rawValue)
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(palette.gold)
                                .foregroundColor(Color.black)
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
                                .background(vm.onlyProfitable ? palette.mint : palette.card)
                                .foregroundColor(vm.onlyProfitable ? Color.black : palette.textPrimary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.black.opacity(0.35), lineWidth: 1)
                                )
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
                                .foregroundColor(vm.onlyHotDeals ? Color.white : palette.textPrimary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.black.opacity(0.35), lineWidth: 1)
                                )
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
                                    .foregroundColor(active ? Color.white : palette.textPrimary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.black.opacity(0.35), lineWidth: 1)
                                    )
                                    .cornerRadius(14)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                }
                .background(palette.bg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(vm.conditionFilterOptions, id: \.self) { condName in
                            let active = (vm.selectedConditionFilter == condName)
                            Button {
                                vm.selectedConditionFilter = condName
                            } label: {
                                Text(condName)
                                    .font(.caption2.weight(.bold))
                                    .fixedSize()
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(active ? palette.accent : palette.card)
                                    .foregroundColor(active ? Color.white : palette.textPrimary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.black.opacity(0.35), lineWidth: 1)
                                    )
                                    .cornerRadius(14)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                }
                .background(palette.bg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(vm.modelFilterOptions, id: \.self) { name in
                            let active = (vm.selectedModelFilter == name)
                            Button {
                                vm.selectedModelFilter = name
                            } label: {
                                Text(name)
                                    .font(.caption.weight(.bold))
                                    .fixedSize()
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(active ? palette.accent : palette.card)
                                    .foregroundColor(active ? Color.white : palette.textPrimary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.black.opacity(0.35), lineWidth: 1)
                                    )
                                    .cornerRadius(16)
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
                            ListingCardView(vm: vm, listing: listing, palette: palette) {
                                selectedListing = listing
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
                .background(palette.bg)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedListing) { listing in
                ListingInspectView(vm: vm, listing: listing, palette: palette)
            }
        }
    }
}

struct ListingCardView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let listing: MarketListing
    let palette: ThemePalette
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    CartoonPhoneView(item: listing.catalogItem, condition: listing.condition, palette: palette)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("\(listing.catalogItem.model) • \(listing.catalogItem.storage)")
                                .font(.subheadline.weight(.black))
                                .foregroundColor(palette.textPrimary)
                                .lineLimit(1)
                            if listing.isMysteryBox {
                                Text("МЕШОК")
                                    .font(.system(size: 8, weight: .black))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(palette.accent)
                                    .foregroundColor(.white)
                                    .cornerRadius(5)
                                    .fixedSize()
                            } else if listing.isHotDeal {
                                Text("СКИДКА")
                                    .font(.system(size: 8, weight: .black))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(palette.gold)
                                    .foregroundColor(Color.black)
                                    .cornerRadius(5)
                                    .fixedSize()
                            }
                        }

                        HStack(spacing: 6) {
                            Text("\(listing.askPrice) грн")
                                .font(.headline.weight(.black))
                                .foregroundColor(palette.textPrimary)
                                .fixedSize()

                            let profit = vm.estimatedNetProfit(for: listing)
                            if profit > 0 {
                                Text("+\(profit)")
                                    .font(.caption2.weight(.black))
                                    .fixedSize()
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.18))
                                    .foregroundColor(Color(red: 0.04, green: 0.65, blue: 0.32))
                                    .cornerRadius(6)
                            }
                        }

                        HStack(spacing: 6) {
                            Text(listing.condition.rawValue)
                                .font(.caption2.weight(.bold))
                                .fixedSize()
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(listing.condition.badgeColor.opacity(0.16))
                                .foregroundColor(listing.condition.badgeColor)
                                .cornerRadius(6)

                            Text("АКБ \(listing.condition.batteryHealth)%")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(palette.textSecondary)
                                .fixedSize()
                        }

                        Text("\(listing.seller.city) • Нажми для осмотра")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(palette.accent)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }

                Divider()

                HStack {
                    Text("@\(listing.seller.nickname)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(palette.textPrimary)
                    Text("★ \(String(format: "%.1f", listing.seller.rating))")
                        .font(.caption.weight(.bold))
                        .foregroundColor(palette.gold)
                    Spacer()
                    Text("Продаж: \(listing.seller.salesCount)")
                        .font(.caption2)
                        .foregroundColor(palette.textSecondary)
                }
            }
            .padding(12)
            .background(palette.card)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(palette.isDark ? 0.45 : 0.25), lineWidth: 1.5)
            )
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

struct ListingInspectView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let listing: MarketListing
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss
    @State private var customPrice: String = ""

    private var currentListing: MarketListing {
        vm.listings.first(where: { $0.id == listing.id }) ?? listing
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        CartoonPhoneView(item: currentListing.catalogItem, condition: currentListing.condition, palette: palette, width: 108, height: 126)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(currentListing.catalogItem.brand) \(currentListing.catalogItem.model)")
                                .font(.title3.weight(.black))
                                .foregroundColor(palette.textPrimary)
                            Text("Память: \(currentListing.catalogItem.storage) • \(currentListing.catalogItem.demandLabel)")
                                .font(.caption)
                                .foregroundColor(palette.textSecondary)
                            Text("Цена лота: \(currentListing.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(palette.accent)
                            Text("После ремонта: ~\(Int(Double(vm.adjustedMarketPrice(for: currentListing.catalogItem)) * PhoneCondition.refurbished.priceMultiplier)) грн")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color(red: 0.04, green: 0.65, blue: 0.32))
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Диагностика")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                        Text("• Состояние: \(currentListing.condition.rawValue)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(currentListing.condition.badgeColor)
                        Text("• АКБ: \(currentListing.condition.batteryHealth)%")
                            .font(.caption)
                            .foregroundColor(palette.textPrimary)
                        Text("• Ремонт с учётом мастерской: \(vm.effectiveRepairCost(for: currentListing.condition)) грн")
                            .font(.caption)
                            .foregroundColor(palette.textPrimary)
                        Text("• \(currentListing.condition.diagnosticsText)")
                            .font(.caption)
                            .foregroundColor(palette.textSecondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.card)
                    .cornerRadius(14)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Описание")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                        Text(currentListing.descriptionText)
                            .font(.subheadline)
                            .foregroundColor(palette.textPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.card)
                    .cornerRadius(14)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Продавец: @\(currentListing.seller.nickname)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                        Text("★ \(String(format: "%.1f", currentListing.seller.rating)) (\(currentListing.seller.reviewsCount)) • Продаж: \(currentListing.seller.salesCount) • \(currentListing.seller.city)")
                            .font(.caption)
                            .foregroundColor(palette.textSecondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.card)
                    .cornerRadius(14)

                    HStack(spacing: 10) {
                        Button {
                            vm.inspectListing(currentListing.id)
                        } label: {
                            Text(currentListing.isChecked ? "Проверено" : "Проверка (250)")
                                .font(.caption.weight(.black))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(currentListing.isChecked ? Color.gray.opacity(0.25) : palette.gold)
                                .foregroundColor(currentListing.isChecked ? palette.textSecondary : Color.black)
                                .cornerRadius(12)
                        }
                        .disabled(currentListing.isChecked)

                        Button {
                            vm.openSellerChat(for: currentListing)
                            dismiss()
                        } label: {
                            Text("Поторговаться")
                                .font(.caption.weight(.black))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(palette.accent)
                                .foregroundColor(Color.white)
                                .cornerRadius(12)
                        }
                    }

                    Button {
                        vm.buyListing(currentListing, price: currentListing.askPrice)
                        dismiss()
                    } label: {
                        Text("Купить за \(currentListing.askPrice) грн")
                            .font(.headline.weight(.black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.black)
                            .foregroundColor(palette.mint)
                            .cornerRadius(14)
                    }

                    HStack(spacing: 8) {
                        TextField("Своя цена (грн)", text: $customPrice)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.card)
                            .cornerRadius(12)

                        Button("Взять") {
                            if let p = Int(customPrice), p > 0 {
                                vm.buyListing(currentListing, price: p)
                                dismiss()
                            }
                        }
                        .font(.caption.weight(.black))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(palette.accent)
                        .foregroundColor(Color.white)
                        .cornerRadius(12)
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Осмотр в lvzh_shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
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
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Text("Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн • Склад: \(vm.stockEstimatedValue) грн")
                                .font(.caption)
                                .foregroundColor(palette.mint)
                        }
                        Spacer()
                        Button {
                            vm.upgradeWorkshop()
                        } label: {
                            Text("Апгрейд (\(vm.workshopLevel * 4500))")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(palette.gold)
                                .foregroundColor(Color.black)
                                .cornerRadius(10)
                        }
                    }
                    .padding(14)
                    .background(
                        LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)

                    if vm.inventory.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.system(size: 36))
                                .foregroundColor(palette.accent)
                            Text("Склад пуст")
                                .font(.headline)
                                .foregroundColor(palette.textPrimary)
                            Text("Купи лот в «Ленте», почини или подготовь к продаже и выставь в чат.")
                                .font(.caption)
                                .foregroundColor(palette.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(28)
                        .frame(maxWidth: .infinity)
                        .background(palette.card)
                        .cornerRadius(16)
                    } else {
                        ForEach(vm.inventory) { phone in
                            StockItemCard(vm: vm, phone: phone, palette: palette)
                        }
                    }

                    if !vm.dealsHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("История сделок (лучшая: +\(vm.bestDealProfit) грн)")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(palette.textPrimary)
                            ForEach(vm.dealsHistory) { deal in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(deal.title)
                                            .font(.caption.weight(.bold))
                                            .foregroundColor(palette.textPrimary)
                                        Text("@\(deal.partnerName) • Вложено \(deal.buyPrice) → Продажа \(deal.sellPrice)")
                                            .font(.caption2)
                                            .foregroundColor(palette.textSecondary)
                                    }
                                    Spacer()
                                    Text(deal.netProfit >= 0 ? "+\(deal.netProfit) грн" : "\(deal.netProfit) грн")
                                        .font(.caption.weight(.black))
                                        .foregroundColor(deal.netProfit >= 0 ? Color(red: 0.04, green: 0.65, blue: 0.32) : .red)
                                }
                                .padding(8)
                                .background(palette.bg)
                                .cornerRadius(10)
                            }
                        }
                        .padding(12)
                        .background(palette.card)
                        .cornerRadius(16)
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Склад lvzh_shop")
        }
    }
}

struct StockItemCard: View {
    @ObservedObject var vm: LvzhShopViewModel
    let phone: InventoryPhone
    let palette: ThemePalette
    @State private var priceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                CartoonPhoneView(item: phone.catalogItem, condition: phone.condition, palette: palette, width: 80, height: 94)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(phone.catalogItem.model) • \(phone.catalogItem.storage)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(palette.textPrimary)
                    Text("Вложено: \(phone.totalInvested) грн • Оценка: ~\(phone.currentValue) грн")
                        .font(.caption)
                        .foregroundColor(palette.textSecondary)
                    Text("Состояние: \(phone.condition.rawValue)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(phone.condition.badgeColor)
                    Text("После ремонта: ~\(phone.refurbishedValue) грн")
                        .font(.caption.weight(.bold))
                        .foregroundColor(palette.accent)
                }
            }

            let repCost = vm.effectiveRepairCost(for: phone.condition)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if repCost > 0 {
                        Button {
                            vm.repairPhone(phone.id)
                        } label: {
                            Text("Починить (\(repCost))")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    if !phone.isPolished {
                        Button {
                            vm.polishPhone(phone.id)
                        } label: {
                            Text("Чистка (350)")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(Color.black)
                                .foregroundColor(palette.mint)
                                .cornerRadius(10)
                        }
                    }
                    if !phone.hasGlass {
                        Button {
                            vm.addGlass(phone.id)
                        } label: {
                            Text("Стекло (250)")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(palette.accent)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    if !phone.hasKit {
                        Button {
                            vm.addKit(phone.id)
                        } label: {
                            Text("Комплект (450)")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(palette.accent)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    if !phone.isBoosted {
                        Button {
                            vm.boostPhone(phone.id)
                        } label: {
                            Text("Топ (500)")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(palette.gold)
                                .foregroundColor(Color.black)
                                .cornerRadius(10)
                        }
                    }
                    Button {
                        vm.quickFlipPhone(phone.id)
                    } label: {
                        Text("Опт сбыт")
                            .font(.caption.weight(.black))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(palette.gold)
                            .foregroundColor(Color.black)
                            .cornerRadius(10)
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Цена продажи", text: $priceText)
                    .foregroundColor(palette.textPrimary)
                    .padding(10)
                    .background(palette.bg)
                    .cornerRadius(12)
                    .onAppear {
                        if priceText.isEmpty { priceText = "\(phone.currentValue)" }
                    }

                Button("Выставить") {
                    let p = Int(priceText) ?? phone.currentValue
                    vm.listPhoneForSale(phone.id, price: max(1000, p))
                }
                .font(.caption.weight(.black))
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(palette.accent)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding(12)
        .background(palette.card)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(palette.isDark ? 0.45 : 0.25), lineWidth: 1.5)
        )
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
                    Text("Чатов пока нет. Открой телефон в «Ленте» для торга или выставь свой аппарат со «Склада».")
                        .font(.subheadline)
                        .foregroundColor(palette.textSecondary)
                        .padding(.vertical)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            ChatRoomView(vm: vm, chatId: session.id, palette: palette)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("@\(session.partnerName)")
                                        .font(.headline.weight(.bold))
                                    Text("★ \(String(format: "%.1f", session.partnerRating))")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(palette.gold)
                                    Spacer()
                                    Text(session.isWalkedAway ? "Ушёл" : (session.isClosed ? "Закрыто" : "\(session.currentOffer) грн"))
                                        .font(.caption.weight(.black))
                                        .foregroundColor(session.isClosed ? .gray : palette.accent)
                                }
                                Text("\(session.title) • \(session.style.rawValue) • \(session.mood)")
                                    .font(.caption2)
                                    .foregroundColor(palette.textSecondary)
                                Text(session.messages.last?.text ?? "")
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 3)
                        }
                    }
                }
            }
            .navigationTitle("Чаты (\(vm.chats.filter { !$0.isClosed }.count))")
            .toolbar {
                if vm.chats.contains(where: { $0.isClosed }) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Очистить") {
                            vm.clearClosedChats()
                        }
                        .font(.caption.weight(.bold))
                    }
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

    private var chat: ChatSession? {
        vm.chats.first(where: { $0.id == chatId })
    }

    var body: some View {
        VStack(spacing: 0) {
            if let chat = chat {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("@\(chat.partnerName) • \(chat.style.rawValue)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                            .lineLimit(1)
                        Text("Оффер: \(chat.currentOffer) грн • \(chat.mood) • Ходов: \(max(0, chat.patience))/3")
                            .font(.caption)
                            .foregroundColor(palette.accent)
                    }
                    Spacer()
                    if !chat.isClosed {
                        Button("Сделка \(chat.currentOffer)") {
                            vm.completeDeal(in: chatId)
                        }
                        .font(.caption.weight(.black))
                        .fixedSize()
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(Color.black)
                        .foregroundColor(palette.mint)
                        .cornerRadius(10)
                    }
                }
                .padding(10)
                .background(palette.card)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chat.messages) { msg in
                            HStack {
                                if msg.isFromUser { Spacer() }
                                VStack(alignment: msg.isFromUser ? .trailing : .leading, spacing: 2) {
                                    Text(msg.text)
                                        .font(.subheadline)
                                        .foregroundColor(msg.isFromUser ? .white : palette.textPrimary)
                                    Text(msg.time)
                                        .font(.system(size: 10))
                                        .foregroundColor(msg.isFromUser ? .white.opacity(0.75) : palette.textSecondary)
                                }
                                .padding(10)
                                .background(msg.isFromUser ? palette.accent : palette.card)
                                .cornerRadius(14)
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
                                ("Согласен на твою", { vm.completeDeal(in: chatId) }),
                                ("Забирай сегодня", { vm.sendMessage(in: chatId, text: "Забирай сегодня, договорились!") }),
                                ("Состояние топ", { vm.sendMessage(in: chatId, text: "Аппарат живой, состояние топ.") })
                            ], id: \.0) { label, action in
                                Button(action: action) {
                                    Text(label)
                                        .font(.caption.weight(.black))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 7)
                                        .background(palette.accent)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                    }
                    .background(palette.bg)
                }

                HStack(spacing: 8) {
                    TextField("Сообщение или цена...", text: $draft)
                        .foregroundColor(palette.textPrimary)
                        .padding(10)
                        .background(palette.bg)
                        .cornerRadius(12)

                    Button {
                        vm.sendMessage(in: chatId, text: draft)
                        draft = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(palette.accent)
                            .clipShape(Circle())
                    }
                }
                .padding(10)
                .background(palette.card)
            }
        }
        .navigationTitle(chat?.title ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ContractsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сейф и займы lvzh_shop")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.white)
                        Text("В сейфе: \(vm.safeVault) грн • Долг: \(vm.debtAmount) грн")
                            .font(.caption)
                            .foregroundColor(palette.mint)

                        HStack(spacing: 8) {
                            Button {
                                vm.moveToSafe(amount: 3000)
                            } label: {
                                Text("В сейф 3 000")
                                    .font(.caption.weight(.black))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(palette.mint)
                                    .foregroundColor(Color.black)
                                    .cornerRadius(10)
                            }
                            Button {
                                vm.withdrawFromSafe(amount: 3000)
                            } label: {
                                Text("Из сейфа 3 000")
                                    .font(.caption.weight(.black))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(palette.card)
                                    .foregroundColor(palette.textPrimary)
                                    .cornerRadius(10)
                            }
                        }

                        HStack(spacing: 8) {
                            if vm.debtAmount == 0 {
                                Button {
                                    vm.takeLoan(amount: 8000)
                                } label: {
                                    Text("Займ +8 000 (15%)")
                                        .font(.caption.weight(.black))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(palette.gold)
                                        .foregroundColor(Color.black)
                                        .cornerRadius(10)
                                }
                            } else {
                                Button {
                                    vm.repayLoan()
                                } label: {
                                    Text("Вернуть долг \(vm.debtAmount)")
                                        .font(.caption.weight(.black))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(Color.orange)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(
                        LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Контракты и цели")
                            .font(.headline.weight(.bold))
                            .foregroundColor(palette.textPrimary)

                        ForEach(vm.contracts) { task in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(task.title)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(palette.textPrimary)
                                    Text("Награда: +\(task.rewardMoney) грн • +\(task.rewardXp) XP")
                                        .font(.caption)
                                        .foregroundColor(palette.accent)
                                }
                                Spacer()
                                Text(task.isCompleted ? "Готово ✓" : "В работе")
                                    .font(.caption.weight(.black))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(task.isCompleted ? Color.green.opacity(0.2) : palette.bg)
                                    .foregroundColor(task.isCompleted ? Color(red: 0.04, green: 0.65, blue: 0.32) : palette.textSecondary)
                                    .cornerRadius(8)
                            }
                            .padding(10)
                            .background(palette.bg)
                            .cornerRadius(12)
                        }
                    }
                    .padding(14)
                    .background(palette.card)
                    .cornerRadius(16)
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Контракты")
        }
    }
}

struct SettingsProfileTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Настройки оформления")
                            .font(.headline.weight(.bold))
                            .foregroundColor(palette.textPrimary)

                        Picker("Тема", selection: $vm.themeMode) {
                            ForEach(AppThemeMode.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)

                        Picker("Акцент", selection: $vm.accentPreset) {
                            ForEach(CartoonAccentPreset.allCases, id: \.self) { preset in
                                Text(preset.rawValue).tag(preset)
                            }
                        }
                        .pickerStyle(.segmented)

                        Toggle("Виброотклик", isOn: $vm.hapticsEnabled)
                            .font(.caption.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                    }
                    .padding(14)
                    .background(palette.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.black.opacity(palette.isDark ? 0.45 : 0.25), lineWidth: 1.5)
                    )
                    .cornerRadius(16)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Уровень \(vm.level) • \(vm.levelTitle)")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(vm.xpInCurrentLevel)/150 XP")
                                .font(.caption.weight(.bold))
                                .foregroundColor(palette.mint)
                        }
                        ProgressView(value: Double(vm.xpInCurrentLevel), total: 150)
                            .tint(palette.mint)

                        Text("Репутация: ★ \(String(format: "%.1f", vm.reputation)) • Сделок: \(vm.dealsHistory.count) • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.88))

                        if !vm.bonusClaimed {
                            Button {
                                vm.claimLvzhDrop()
                            } label: {
                                Text("Забрать бонус от lvzh (+5 000 грн)")
                                    .font(.caption.weight(.black))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(palette.gold)
                                    .foregroundColor(Color.black)
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(14)
                    .background(
                        LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("О приложении")
                            .font(.headline.weight(.bold))
                            .foregroundColor(palette.textPrimary)
                        Text("Создатель: lvzh")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.accent)
                        Text("Версия 1.0")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(palette.textSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.card)
                    .cornerRadius(16)

                    Button(role: .destructive) {
                        vm.resetProgress()
                    } label: {
                        Text("Начать заново (25 000 грн)")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(palette.card)
                            .cornerRadius(12)
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(palette.bg)
            .navigationTitle("Настройки")
        }
    }
}

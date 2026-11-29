import SwiftUI

extension Color {
    static let olxDark = Color(red: 0.01, green: 0.16, blue: 0.20)
    static let olxDarker = Color(red: 0.00, green: 0.10, blue: 0.13)
    static let olxTeal = Color(red: 0.00, green: 0.68, blue: 0.61)
    static let olxMint = Color(red: 0.18, green: 0.96, blue: 0.86)
    static let olxGold = Color(red: 1.00, green: 0.76, blue: 0.18)
    static let olxBg = Color(red: 0.93, green: 0.95, blue: 0.97)
    static let olxCard = Color.white
    static let olxMuted = Color(red: 0.40, green: 0.46, blue: 0.49)
    static let olxBronze = Color(red: 0.45, green: 0.25, blue: 0.12)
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
        case .refurbished: return 1.14
        }
    }

    var badgeColor: Color {
        switch self {
        case .brokenScreen: return Color(red: 0.90, green: 0.20, blue: 0.24)
        case .weakBattery: return Color(red: 0.95, green: 0.50, blue: 0.08)
        case .dirtyOrBug: return Color(red: 0.55, green: 0.28, blue: 0.90)
        case .good: return Color(red: 0.12, green: 0.54, blue: 0.95)
        case .refurbished: return Color(red: 0.04, green: 0.65, blue: 0.44)
        }
    }

    var batteryHealth: Int {
        switch self {
        case .brokenScreen: return 84
        case .weakBattery: return 63
        case .dirtyOrBug: return 79
        case .good: return 91
        case .refurbished: return 100
        }
    }

    var diagnosticsText: String {
        switch self {
        case .brokenScreen: return "Стекло треснуто, тачскрин и биометрия работают"
        case .weakBattery: return "Износ батареи ~37%, быстро садится под нагрузкой"
        case .dirtyOrBug: return "Забиты сетки динамиков, система забита кэшем"
        case .good: return "Рабочий аппарат без критичных косяков"
        case .refurbished: return "Полный ребилд: чистка, тест модулей, новый АКБ"
        }
    }
}

public enum NegotiatorStyle: String, Sendable {
    case bargainHunter = "Жёсткий перекуп"
    case pickyBuyer = "Дотошный клиент"
    case fairTrader = "Обычный игрок"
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
    public var isChecked: Bool = false
    public var isSold: Bool = false
}

public struct AuctionLot: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public let condition: PhoneCondition
    public var currentBid: Int
    public let buyNowPrice: Int
    public var bidsCount: Int
    public var isClaimed: Bool = false
}

public struct InventoryPhone: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public let buyPrice: Int
    public var spentOnPrep: Int = 0
    public var condition: PhoneCondition
    public var isPolished: Bool = false
    public var listedPrice: Int? = nil

    public var totalInvested: Int {
        buyPrice + spentOnPrep
    }

    public var currentValue: Int {
        let base = Double(catalogItem.marketPrice) * condition.priceMultiplier
        let bonus = isPolished ? 1.05 : 1.0
        return Int(base * bonus)
    }

    public var refurbishedValue: Int {
        let base = Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier
        let bonus = isPolished ? 1.05 : 1.0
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
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
}

struct PhoneVisualPreview: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    var width: CGFloat = 82
    var height: CGFloat = 96

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.24), Color.olxTeal.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: width, height: height)

            let w = min(width * 0.58, height * 0.78)
            let h = height * 0.84

            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [item.accentColor, item.accentColor.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: w, height: h)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(.white.opacity(0.6), lineWidth: 1)
                    )

                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.10, green: 0.14, blue: 0.21), item.accentColor.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: w - 6, height: h - 6)

                if item.isApple {
                    Capsule()
                        .fill(.black)
                        .frame(width: w * 0.34, height: 4.5)
                        .offset(y: -h * 0.33)
                } else {
                    Circle()
                        .fill(.black)
                        .frame(width: 5, height: 5)
                        .offset(y: -h * 0.33)
                }

                if condition == .brokenScreen {
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.65, y: h * 0.15))
                        p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.40))
                        p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.58))
                        p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.80))
                    }
                    .stroke(.white.opacity(0.9), lineWidth: 1.4)
                    .frame(width: w - 6, height: h - 6)
                } else if condition == .weakBattery {
                    Image(systemName: "battery.0")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.red)
                        .padding(4)
                        .background(.black.opacity(0.65))
                        .cornerRadius(5)
                } else if condition == .dirtyOrBug {
                    Image(systemName: "ant.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.olxGold)
                        .padding(4)
                        .background(.black.opacity(0.65))
                        .clipShape(Circle())
                } else if condition == .refurbished {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.olxMint)
                        .padding(3)
                        .background(.black.opacity(0.55))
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
                        .background(.black.opacity(0.75))
                        .foregroundColor(.olxMint)
                        .cornerRadius(4)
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
public final class OlxResaleViewModel: ObservableObject {
    @Published public var balance: Int = 25000
    @Published public var totalProfit: Int = 0
    @Published public var xp: Int = 0
    @Published public var searchText: String = ""
    @Published public var selectedModelFilter: String = "Все"
    @Published public var selectedConditionFilter: String = "Все"

    @Published public var listings: [MarketListing] = []
    @Published public var auctionLots: [AuctionLot] = []
    @Published public var inventory: [InventoryPhone] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var bannerMessage: String? = nil

    public var level: Int {
        1 + (xp / 150)
    }

    public var xpInCurrentLevel: Int {
        xp % 150
    }

    public var levelTitle: String {
        switch level {
        case 1: return "Новичок"
        case 2: return "Перекуп"
        case 3: return "Мастер"
        default: return "Магнат"
        }
    }

    public func effectiveRepairCost(for condition: PhoneCondition) -> Int {
        condition.baseRepairCost
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let topPrice = Int(Double(listing.catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)
        return topPrice - listing.askPrice - effectiveRepairCost(for: listing.condition)
    }

    public let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, demandLabel: "Высокий спрос", accentColor: .purple, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, demandLabel: "Хит продаж", accentColor: .blue, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, demandLabel: "Стабильный", accentColor: .teal, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, demandLabel: "Быстрый оборот", accentColor: .cyan, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, demandLabel: "Нишевый", accentColor: .green, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, demandLabel: "Топ маржа", accentColor: .indigo, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, demandLabel: "Высокий спрос", accentColor: .pink, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, demandLabel: "Стабильный", accentColor: .green, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, demandLabel: "Быстрый оборот", accentColor: .orange, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, demandLabel: "Редкий лот", accentColor: .indigo, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, demandLabel: "Флагман", accentColor: .olxBronze, isApple: true, minLevel: 3),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, demandLabel: "Флагман", accentColor: .cyan, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, demandLabel: "Топ маржа", accentColor: .blue, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "OnePlus", model: "12", storage: "256 ГБ", marketPrice: 25000, demandLabel: "Высокий спрос", accentColor: .red, isApple: false, minLevel: 3)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_tech99", rating: 4.9, reviewsCount: 34, salesCount: 29, purchasesCount: 12, city: "Киев, Оболонь"),
        SellerProfile(nickname: "sasha_skupka", rating: 4.5, reviewsCount: 88, salesCount: 112, purchasesCount: 45, city: "Львов, Центр"),
        SellerProfile(nickname: "marina_k", rating: 5.0, reviewsCount: 11, salesCount: 4, purchasesCount: 19, city: "Днепр, Центр"),
        SellerProfile(nickname: "max_remsrv", rating: 4.8, reviewsCount: 52, salesCount: 61, purchasesCount: 9, city: "Одесса, Таирова"),
        SellerProfile(nickname: "denis_ua", rating: 4.2, reviewsCount: 17, salesCount: 8, purchasesCount: 23, city: "Харьков, Алексеевка"),
        SellerProfile(nickname: "katya_shop", rating: 4.9, reviewsCount: 64, salesCount: 73, purchasesCount: 15, city: "Киев, Позняки")
    ]

    private let buyerNames = ["artem_buyer", "olga_2001", "roman_torg", "vika_plus", "serg_pro", "nazar_mobile"]

    public var modelFilterOptions: [String] {
        ["Все"] + catalog.map { $0.model }
    }

    public var conditionFilterOptions: [String] {
        ["Все"] + PhoneCondition.allCases.map { $0.rawValue }
    }

    public var filteredListings: [MarketListing] {
        listings.filter { item in
            guard !item.isSold else { return false }
            let matchesModel = (selectedModelFilter == "Все") || (item.catalogItem.model == selectedModelFilter)
            let matchesCond = (selectedConditionFilter == "Все") || (item.condition.rawValue == selectedConditionFilter)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.catalogItem.model.lowercased().contains(q)
                || item.catalogItem.brand.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)
            return matchesModel && matchesCond && matchesQuery
        }
    }

    public init() {
        refreshMarket(showBanner: false)
        refreshAuction(showBanner: false)
    }

    public func refreshMarket(showBanner: Bool = true) {
        let available = catalog.filter { $0.minLevel <= level + 1 }.shuffled()
        var generated: [MarketListing] = []
        for item in available.prefix(12) {
            let cond = PhoneCondition.allCases.randomElement()!
            let seller = sellers.randomElement()!
            let rawAsk = Double(item.marketPrice) * cond.priceMultiplier * Double.random(in: 0.85...1.02)
            let ask = max(1500, Int(rawAsk / 50) * 50)
            generated.append(MarketListing(
                catalogItem: item,
                askPrice: ask,
                condition: cond,
                seller: seller,
                descriptionText: makeDescription(for: item, condition: cond)
            ))
        }
        listings = generated
        if showBanner {
            bannerMessage = "Лента обновлена — появились новые телефоны"
        }
    }

    public func refreshAuction(showBanner: Bool = true) {
        let pool = catalog.shuffled().prefix(5)
        auctionLots = pool.map { item in
            let cond: PhoneCondition = [.brokenScreen, .weakBattery, .dirtyOrBug, .good].randomElement()!
            let startBid = max(1200, Int(Double(item.marketPrice) * cond.priceMultiplier * 0.72 / 50) * 50)
            let buyNow = max(startBid + 1500, Int(Double(item.marketPrice) * cond.priceMultiplier * 0.94 / 50) * 50)
            return AuctionLot(
                catalogItem: item,
                condition: cond,
                currentBid: startBid,
                buyNowPrice: buyNow,
                bidsCount: Int.random(in: 1...6)
            )
        }
        if showBanner {
            bannerMessage = "Аукцион обновлён — новые лоты на торгах"
        }
    }

    public func placeAuctionBid(_ lotId: UUID, amount: Int) {
        guard let idx = auctionLots.firstIndex(where: { $0.id == lotId }), !auctionLots[idx].isClaimed else { return }
        guard balance >= amount else {
            bannerMessage = "Недостаточно средств для ставки \(amount) грн"
            return
        }
        balance -= amount
        auctionLots[idx].currentBid = amount
        auctionLots[idx].bidsCount += 1
        auctionLots[idx].isClaimed = true
        xp += 35

        let item = InventoryPhone(
            catalogItem: auctionLots[idx].catalogItem,
            buyPrice: amount,
            condition: auctionLots[idx].condition
        )
        inventory.insert(item, at: 0)
        bannerMessage = "Ставка \(amount) грн сыграла! \(auctionLots[idx].catalogItem.model) на складе"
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

        if listings[idx].seller.rating < 4.5 && Bool.random() {
            let extraCond: PhoneCondition = [.brokenScreen, .weakBattery, .dirtyOrBug].randomElement()!
            listings[idx].condition = extraCond
            listings[idx].descriptionText += " [Проверка выявила: \(extraCond.rawValue.lowercased())]"
            bannerMessage = "Проверка нашла косяк: \(extraCond.rawValue)!"
        } else {
            bannerMessage = "Проверка пройдена: дефекты совпадают с описанием"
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

        let style: NegotiatorStyle = [.bargainHunter, .pickyBuyer, .fairTrader].randomElement()!
        let floorPrice = max(1200, Int(Double(listing.askPrice) * (style == .bargainHunter ? 0.86 : 0.91) / 50) * 50)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 50) * 50)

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
            patience: 3,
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
        bannerMessage = "Начат торг с @\(listing.seller.nickname) во вкладке «Чаты»"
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
            bannerMessage = "Нужно \(cost) грн на чистку и предпродажку"
            return
        }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].isPolished = true
        xp += 15
        bannerMessage = "Сделана чистка и настройка (+5% к оценке)"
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
        let style: NegotiatorStyle = [.bargainHunter, .pickyBuyer, .fairTrader].randomElement()!
        let maxCeiling = max(1500, Int(Double(price) * (style == .bargainHunter ? 0.94 : 1.02) / 50) * 50)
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
            patience: 3,
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! \(title) за \(price) грн — дороговато для б/у. Могу дать \(initialOffer) грн, как тебе?",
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
                return "Ладно, \(proposed) грн по рукам! Жми кнопку сделки, забирай."
            } else {
                session.patience -= 1
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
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
                return "Договорились, за \(proposed) грн готов забрать! Жми кнопку сделки."
            } else {
                session.patience -= 1
                if session.patience <= 0 {
                    session.isClosed = true
                    session.isWalkedAway = true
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

        if lower.contains("топ") || lower.contains("состоян") {
            switch session.kind {
            case .buyingFromSeller:
                let counter = max(session.priceCeilingOrFloor, session.currentOffer + 250)
                session.currentOffer = min(session.askingPrice, counter)
                return "Если реально живой — давай \(session.currentOffer) грн, но ниже \(session.priceCeilingOrFloor) не упаду."
            case .sellingToBuyer:
                let bump = min(session.priceCeilingOrFloor, session.currentOffer + 250)
                session.currentOffer = bump
                return "Окей, тогда накину до \(session.currentOffer) грн, больше бюджет не тянет."
            }
        }

        if lower.contains("сегодня") || lower.contains("забирай") {
            return "Понял, но цена \(session.currentOffer) грн пока обсуждается. Либо соглашаемся на \(session.currentOffer), либо спорим дальше."
        }

        session.patience -= 1
        if session.patience <= 0 {
            session.isClosed = true
            session.isWalkedAway = true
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
            xp += 60
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Отлично, беру за \(price) грн! Оплату отправил.", time: nowString()))
            dealsHistory.insert(
                DealRecord(title: title, buyPrice: invested, sellPrice: price, netProfit: profit, partnerName: partner),
                at: 0
            )
            inventory.removeAll { $0.id == phoneId }
            bannerMessage = "Продано за \(price) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн (+60 XP)"
        }
    }

    public func resetProgress() {
        balance = 25000
        totalProfit = 0
        xp = 0
        inventory.removeAll()
        chats.removeAll()
        dealsHistory.removeAll()
        refreshMarket(showBanner: false)
        refreshAuction(showBanner: false)
        bannerMessage = "Прогресс обнулён — стартуем с 25 000 грн"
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
    @StateObject private var vm = OlxResaleViewModel()

    public init() {}

    public var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                MarketTabView(vm: vm)
                    .tabItem {
                        Label("Лента", systemImage: "bag.fill")
                    }

                StockTabView(vm: vm)
                    .tabItem {
                        Label("Склад", systemImage: "wrench.and.screwdriver.fill")
                    }

                ChatsTabView(vm: vm)
                    .tabItem {
                        Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill")
                    }

                AuctionTabView(vm: vm)
                    .tabItem {
                        Label("Аукцион", systemImage: "flame.fill")
                    }

                ProfileTabView(vm: vm)
                    .tabItem {
                        Label("Профиль", systemImage: "person.crop.circle.fill")
                    }
            }
            .tint(.olxTeal)

            if let msg = vm.bannerMessage {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.olxGold)
                    Text(msg)
                        .font(.caption.weight(.semibold))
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
                .background(Color.olxDarker)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.olxMint.opacity(0.4), lineWidth: 1)
                )
                .cornerRadius(12)
                .shadow(radius: 8)
                .padding(.horizontal, 12)
                .padding(.bottom, 58)
            }
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
    }
}

struct MarketTabView: View {
    @ObservedObject var vm: OlxResaleViewModel
    @State private var selectedListing: MarketListing? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        HStack(spacing: 5) {
                            Text("OLX")
                                .font(.title2.weight(.black))
                                .foregroundColor(.olxMint)
                                .fixedSize()
                            Text("FLIP")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.olxGold)
                                .foregroundColor(.olxDarker)
                                .cornerRadius(5)
                                .fixedSize()
                        }

                        VStack(alignment: .leading, spacing: 1) {
                            Text("Ур. \(vm.level) • \(vm.levelTitle)")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.olxMint)
                                .lineLimit(1)
                            Text("Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(1)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "wallet.pass.fill")
                                .font(.caption)
                                .foregroundColor(.olxMint)
                            Text("\(vm.balance) грн")
                                .font(.footnote.weight(.black))
                                .foregroundColor(.white)
                                .fixedSize()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.12))
                        .cornerRadius(12)

                        Button {
                            vm.refreshMarket()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.footnote.weight(.bold))
                                .foregroundColor(.olxDarker)
                                .padding(8)
                                .background(Color.olxMint)
                                .clipShape(Circle())
                        }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.olxTeal)
                        TextField("Поиск модели или продавца...", text: $vm.searchText)
                            .foregroundColor(.olxDark)
                        if !vm.searchText.isEmpty {
                            Button {
                                vm.searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.olxMuted)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(.white)
                    .cornerRadius(10)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [Color.olxDarker, Color.olxDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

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
                                    .background(active ? Color.olxGold : .white)
                                    .foregroundColor(active ? .olxDarker : .olxDark)
                                    .cornerRadius(14)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                }
                .background(Color.olxBg)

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
                                    .background(active ? Color.olxTeal : .white)
                                    .foregroundColor(active ? .white : .olxDark)
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
                .background(Color.olxBg)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(vm.filteredListings) { listing in
                            ListingCardView(vm: vm, listing: listing) {
                                selectedListing = listing
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
                .background(Color.olxBg)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedListing) { listing in
                ListingInspectView(vm: vm, listing: listing)
            }
        }
    }
}

struct ListingCardView: View {
    @ObservedObject var vm: OlxResaleViewModel
    let listing: MarketListing
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    PhoneVisualPreview(item: listing.catalogItem, condition: listing.condition)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(listing.catalogItem.model) • \(listing.catalogItem.storage)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            Text("\(listing.askPrice) грн")
                                .font(.headline.weight(.black))
                                .foregroundColor(.olxDark)
                                .fixedSize()

                            let profit = vm.estimatedNetProfit(for: listing)
                            if profit > 0 {
                                Text("+\(profit)")
                                    .font(.caption2.weight(.black))
                                    .fixedSize()
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.15))
                                    .foregroundColor(Color(red: 0.04, green: 0.62, blue: 0.30))
                                    .cornerRadius(5)
                            }
                        }

                        HStack(spacing: 6) {
                            Text(listing.condition.rawValue)
                                .font(.caption2.weight(.bold))
                                .fixedSize()
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(listing.condition.badgeColor.opacity(0.14))
                                .foregroundColor(listing.condition.badgeColor)
                                .cornerRadius(5)

                            Text(listing.catalogItem.demandLabel)
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.olxTeal)
                                .fixedSize()
                        }

                        Text("\(listing.seller.city) • Открыть осмотр")
                            .font(.caption2)
                            .foregroundColor(.olxMuted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }

                Divider()

                HStack {
                    Text("@\(listing.seller.nickname)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxDark)
                    Text("★ \(String(format: "%.1f", listing.seller.rating))")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxGold)
                    Spacer()
                    Text("Продаж: \(listing.seller.salesCount)")
                        .font(.caption2)
                        .foregroundColor(.olxMuted)
                }
            }
            .padding(12)
            .background(Color.olxCard)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct ListingInspectView: View {
    @ObservedObject var vm: OlxResaleViewModel
    let listing: MarketListing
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
                        PhoneVisualPreview(item: currentListing.catalogItem, condition: currentListing.condition, width: 108, height: 126)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(currentListing.catalogItem.brand) \(currentListing.catalogItem.model)")
                                .font(.title3.weight(.black))
                                .foregroundColor(.olxDark)
                            Text("Память: \(currentListing.catalogItem.storage) • \(currentListing.catalogItem.demandLabel)")
                                .font(.caption)
                                .foregroundColor(.olxMuted)
                            Text("Цена лота: \(currentListing.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxTeal)
                            Text("После ремонта: ~\(Int(Double(currentListing.catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)) грн")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color(red: 0.04, green: 0.62, blue: 0.30))
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Диагностика")
                            .font(.subheadline.weight(.bold))
                        Text("• Состояние: \(currentListing.condition.rawValue)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(currentListing.condition.badgeColor)
                        Text("• АКБ: \(currentListing.condition.batteryHealth)%")
                            .font(.caption)
                        Text("• \(currentListing.condition.diagnosticsText)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Описание")
                            .font(.subheadline.weight(.bold))
                        Text(currentListing.descriptionText)
                            .font(.subheadline)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Продавец: @\(currentListing.seller.nickname)")
                            .font(.subheadline.weight(.bold))
                        Text("★ \(String(format: "%.1f", currentListing.seller.rating)) (\(currentListing.seller.reviewsCount)) • Продаж: \(currentListing.seller.salesCount) • \(currentListing.seller.city)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .cornerRadius(12)

                    HStack(spacing: 10) {
                        Button {
                            vm.inspectListing(currentListing.id)
                        } label: {
                            Text(currentListing.isChecked ? "Проверено" : "Проверка (250)")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(currentListing.isChecked ? Color.gray.opacity(0.25) : Color.olxGold)
                                .foregroundColor(currentListing.isChecked ? .olxMuted : .olxDarker)
                                .cornerRadius(10)
                        }
                        .disabled(currentListing.isChecked)

                        Button {
                            vm.openSellerChat(for: currentListing)
                            dismiss()
                        } label: {
                            Text("Поторговаться")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.olxTeal)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }

                    Button {
                        vm.buyListing(currentListing, price: currentListing.askPrice)
                        dismiss()
                    } label: {
                        Text("Купить за \(currentListing.askPrice) грн")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.olxDark)
                            .foregroundColor(.olxMint)
                            .cornerRadius(12)
                    }

                    HStack(spacing: 8) {
                        TextField("Своя цена (грн)", text: $customPrice)
                            .padding(10)
                            .background(.white)
                            .cornerRadius(10)

                        Button("Взять") {
                            if let p = Int(customPrice), p > 0 {
                                vm.buyListing(currentListing, price: p)
                                dismiss()
                            }
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(Color.olxTeal)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(14)
            }
            .background(Color.olxBg)
            .navigationTitle("Осмотр телефона")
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
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Баланс: \(vm.balance) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Text("Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                                .font(.caption)
                                .foregroundColor(.olxMint)
                        }
                        Spacer()
                        Text("Склад: \(vm.inventory.count)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxGold)
                    }
                    .padding(14)
                    .background(Color.olxDark)
                    .cornerRadius(12)

                    if vm.inventory.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.olxTeal)
                            Text("Склад пуст")
                                .font(.headline)
                            Text("Купи телефон в «Ленте» или «Аукционе», почини при необходимости и выставь на продажу.")
                                .font(.caption)
                                .foregroundColor(.olxMuted)
                                .multilineTextAlignment(.center)
                        }
                        .padding(28)
                        .frame(maxWidth: .infinity)
                        .background(.white)
                        .cornerRadius(12)
                    } else {
                        ForEach(vm.inventory) { phone in
                            StockItemCard(vm: vm, phone: phone)
                        }
                    }

                    if !vm.dealsHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("История сделок")
                                .font(.subheadline.weight(.bold))
                            ForEach(vm.dealsHistory) { deal in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(deal.title)
                                            .font(.caption.weight(.bold))
                                        Text("@\(deal.partnerName) • Вложено \(deal.buyPrice) → Продажа \(deal.sellPrice)")
                                            .font(.caption2)
                                            .foregroundColor(.olxMuted)
                                    }
                                    Spacer()
                                    Text(deal.netProfit >= 0 ? "+\(deal.netProfit) грн" : "\(deal.netProfit) грн")
                                        .font(.caption.weight(.black))
                                        .foregroundColor(deal.netProfit >= 0 ? Color(red: 0.04, green: 0.62, blue: 0.30) : .red)
                                }
                                .padding(8)
                                .background(Color.olxBg)
                                .cornerRadius(8)
                            }
                        }
                        .padding(12)
                        .background(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(Color.olxBg)
            .navigationTitle("Склад и ремонт")
        }
    }
}

struct StockItemCard: View {
    @ObservedObject var vm: OlxResaleViewModel
    let phone: InventoryPhone
    @State private var priceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                PhoneVisualPreview(item: phone.catalogItem, condition: phone.condition, width: 80, height: 94)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(phone.catalogItem.model) • \(phone.catalogItem.storage)")
                        .font(.headline.weight(.bold))
                    Text("Вложено всего: \(phone.totalInvested) грн")
                        .font(.caption)
                        .foregroundColor(.olxMuted)
                    Text("Состояние: \(phone.condition.rawValue)\(phone.isPolished ? " + Чистка" : "")")
                        .font(.caption.weight(.bold))
                        .foregroundColor(phone.condition.badgeColor)
                    Text("Оценка: ~\(phone.currentValue) грн • Топ: ~\(phone.refurbishedValue) грн")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxTeal)
                }
            }

            let repCost = vm.effectiveRepairCost(for: phone.condition)
            HStack(spacing: 8) {
                if repCost > 0 {
                    Button {
                        vm.repairPhone(phone.id)
                    } label: {
                        Text("Починить (\(repCost))")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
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
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.olxDark)
                            .foregroundColor(.olxMint)
                            .cornerRadius(10)
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Цена продажи", text: $priceText)
                    .padding(10)
                    .background(Color.olxBg)
                    .cornerRadius(10)
                    .onAppear {
                        if priceText.isEmpty { priceText = "\(phone.currentValue)" }
                    }

                Button("Выставить") {
                    let p = Int(priceText) ?? phone.currentValue
                    vm.listPhoneForSale(phone.id, price: max(1000, p))
                }
                .font(.caption.weight(.bold))
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(Color.olxTeal)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding(12)
        .background(.white)
        .cornerRadius(12)
    }
}

struct ChatsTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.chats.isEmpty {
                    Text("Чатов пока нет. Открой телефон в «Ленте» для торга или выставь свой аппарат со «Склада».")
                        .font(.subheadline)
                        .foregroundColor(.olxMuted)
                        .padding(.vertical)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            ChatRoomView(vm: vm, chatId: session.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("@\(session.partnerName)")
                                        .font(.headline.weight(.bold))
                                    Text("★ \(String(format: "%.1f", session.partnerRating))")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.olxGold)
                                    Spacer()
                                    Text(session.isWalkedAway ? "Ушёл" : (session.isClosed ? "Закрыто" : "\(session.currentOffer) грн"))
                                        .font(.caption.weight(.black))
                                        .foregroundColor(session.isClosed ? .gray : .olxTeal)
                                }
                                Text("\(session.title) • \(session.style.rawValue)")
                                    .font(.caption2)
                                    .foregroundColor(.olxMuted)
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
        }
    }
}

struct ChatRoomView: View {
    @ObservedObject var vm: OlxResaleViewModel
    let chatId: UUID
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
                            .lineLimit(1)
                        Text("Оффер: \(chat.currentOffer) грн • Терпение: \(max(0, chat.patience))/3")
                            .font(.caption)
                            .foregroundColor(.olxTeal)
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
                        .background(Color.olxDark)
                        .foregroundColor(.olxMint)
                        .cornerRadius(8)
                    }
                }
                .padding(10)
                .background(.white)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chat.messages) { msg in
                            HStack {
                                if msg.isFromUser { Spacer() }
                                VStack(alignment: msg.isFromUser ? .trailing : .leading, spacing: 2) {
                                    Text(msg.text)
                                        .font(.subheadline)
                                        .foregroundColor(msg.isFromUser ? .white : .olxDark)
                                    Text(msg.time)
                                        .font(.system(size: 10))
                                        .foregroundColor(msg.isFromUser ? .white.opacity(0.75) : .olxMuted)
                                }
                                .padding(10)
                                .background(msg.isFromUser ? Color.olxTeal : .white)
                                .cornerRadius(12)
                                if !msg.isFromUser { Spacer() }
                            }
                        }
                    }
                    .padding(12)
                }
                .background(Color.olxBg)

                if !chat.isClosed {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach([
                                ("-500 грн", { vm.adjustOffer(in: chatId, delta: -500) }),
                                ("+500 грн", { vm.adjustOffer(in: chatId, delta: 500) }),
                                ("Забирай сегодня", { vm.sendMessage(in: chatId, text: "Забирай сегодня, договорились!") }),
                                ("Состояние топ", { vm.sendMessage(in: chatId, text: "Аппарат живой, состояние топ.") })
                            ], id: \.0) { label, action in
                                Button(action: action) {
                                    Text(label)
                                        .font(.caption.weight(.bold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 7)
                                        .background(Color.olxTeal)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                    }
                    .background(Color.olxBg)
                }

                HStack(spacing: 8) {
                    TextField("Сообщение...", text: $draft)
                        .padding(10)
                        .background(Color.olxBg)
                        .cornerRadius(10)

                    Button {
                        vm.sendMessage(in: chatId, text: draft)
                        draft = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.olxTeal)
                            .clipShape(Circle())
                    }
                }
                .padding(10)
                .background(.white)
            }
        }
        .navigationTitle(chat?.title ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AuctionTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Горячий аукцион")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Text("Баланс: \(vm.balance) грн")
                                .font(.caption)
                                .foregroundColor(.olxMint)
                        }
                        Spacer()
                        Button {
                            vm.refreshAuction()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(.olxDarker)
                                .padding(8)
                                .background(Color.olxGold)
                                .clipShape(Circle())
                        }
                    }
                    .padding(14)
                    .background(Color.olxDark)
                    .cornerRadius(12)

                    ForEach(vm.auctionLots) { lot in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                PhoneVisualPreview(item: lot.catalogItem, condition: lot.condition, width: 78, height: 92)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(lot.catalogItem.model) • \(lot.catalogItem.storage)")
                                        .font(.headline.weight(.bold))
                                    Text("Состояние: \(lot.condition.rawValue)")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(lot.condition.badgeColor)
                                    Text("Текущая ставка: \(lot.currentBid) грн (ставок: \(lot.bidsCount))")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.olxTeal)
                                }
                            }

                            if lot.isClaimed {
                                Text("Лот выкуплен тобой")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.olxMuted)
                            } else {
                                HStack(spacing: 8) {
                                    Button {
                                        vm.placeAuctionBid(lot.id, amount: lot.currentBid + 500)
                                    } label: {
                                        Text("Ставка \(lot.currentBid + 500)")
                                            .font(.caption.weight(.bold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(Color.olxTeal)
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                    }

                                    Button {
                                        vm.placeAuctionBid(lot.id, amount: lot.buyNowPrice)
                                    } label: {
                                        Text("Блиц \(lot.buyNowPrice)")
                                            .font(.caption.weight(.black))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(Color.olxGold)
                                            .foregroundColor(.olxDarker)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding(12)
                        .background(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(Color.olxBg)
            .navigationTitle("Аукцион")
        }
    }
}

struct ProfileTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Уровень \(vm.level) • \(vm.levelTitle)")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(vm.xpInCurrentLevel)/150 XP")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.olxMint)
                        }
                        ProgressView(value: Double(vm.xpInCurrentLevel), total: 150)
                            .tint(.olxMint)

                        Text("Баланс: \(vm.balance) грн • Чистый профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(14)
                    .background(Color.olxDark)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Достижения")
                            .font(.subheadline.weight(.bold))
                        Label("Первый флип — закрыто сделок: \(vm.dealsHistory.count)", systemImage: vm.dealsHistory.count >= 1 ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundColor(vm.dealsHistory.count >= 1 ? .olxTeal : .olxMuted)
                        Label("Мастер торга — достигнут 2+ уровень", systemImage: vm.level >= 2 ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundColor(vm.level >= 2 ? .olxTeal : .olxMuted)
                        Label("Опытный магнат — профит от 20 000 грн", systemImage: vm.totalProfit >= 20000 ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundColor(vm.totalProfit >= 20000 ? .olxTeal : .olxMuted)
                    }
                    .padding(14)
                    .background(.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Рыночные ориентиры")
                            .font(.subheadline.weight(.bold))
                        ForEach(vm.catalog) { item in
                            HStack {
                                Text("\(item.model) • \(item.demandLabel)")
                                    .font(.caption.weight(.semibold))
                                Spacer()
                                Text("~\(item.marketPrice) грн")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.olxTeal)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .padding(14)
                    .background(.white)
                    .cornerRadius(12)

                    Button(role: .destructive) {
                        vm.resetProgress()
                    } label: {
                        Text("Начать заново (25 000 грн)")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(14)
                .padding(.bottom, 24)
            }
            .background(Color.olxBg)
            .navigationTitle("Профиль")
        }
    }
}

import SwiftUI

extension Color {
    static let olxDark = Color(red: 0.01, green: 0.16, blue: 0.20)
    static let olxDarker = Color(red: 0.00, green: 0.11, blue: 0.14)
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

    public var repairCost: Int {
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
        case .brokenScreen: return "Стекло треснуто, тачскрин и Face ID / сканер работают"
        case .weakBattery: return "Износ АКБ ~37%, быстро садится под нагрузкой"
        case .dirtyOrBug: return "Забиты сетки динамиков, система забита кэшем"
        case .good: return "Рабочий аппарат без критичных дефектов"
        case .refurbished: return "Полный ребилд: чистка, тест модулей, свежий АКБ"
        }
    }
}

public struct PhoneCatalogItem: Identifiable, Sendable {
    public let id = UUID()
    public let brand: String
    public let model: String
    public let storage: String
    public let marketPrice: Int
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

    public var estProfit: Int {
        let topPrice = Int(Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)
        return topPrice - askPrice - condition.repairCost
    }
}

public struct InventoryPhone: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public let buyPrice: Int
    public var condition: PhoneCondition
    public var listedPrice: Int? = nil

    public var currentValue: Int {
        Int(Double(catalogItem.marketPrice) * condition.priceMultiplier)
    }

    public var refurbishedValue: Int {
        Int(Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)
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
    public let partnerDeals: Int
    public var askingPrice: Int
    public var currentOffer: Int
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
}

struct PhoneVisualPreview: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    var width: CGFloat = 86
    var height: CGFloat = 104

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

    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryPhone] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var bannerMessage: String? = nil

    public var level: Int {
        1 + (xp / 150)
    }

    public var levelTitle: String {
        switch level {
        case 1: return "Новичок барахолки"
        case 2: return "Перекуп со стажем"
        case 3: return "Мастер реселла"
        default: return "Король OLX"
        }
    }

    public let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, accentColor: .purple, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, accentColor: .blue, isApple: true, minLevel: 1),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, accentColor: .teal, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, accentColor: .cyan, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, accentColor: .green, isApple: false, minLevel: 1),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, accentColor: .indigo, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, accentColor: .pink, isApple: true, minLevel: 2),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, accentColor: .green, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, accentColor: .orange, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, accentColor: .indigo, isApple: false, minLevel: 2),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, accentColor: .olxBronze, isApple: true, minLevel: 3),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, accentColor: .cyan, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, accentColor: .blue, isApple: false, minLevel: 3),
        PhoneCatalogItem(brand: "OnePlus", model: "12", storage: "256 ГБ", marketPrice: 25000, accentColor: .red, isApple: false, minLevel: 3)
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

    public var filteredListings: [MarketListing] {
        listings.filter { item in
            guard !item.isSold else { return false }
            let matchesModel = (selectedModelFilter == "Все") || (item.catalogItem.model == selectedModelFilter)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = q.isEmpty
                || item.catalogItem.model.lowercased().contains(q)
                || item.catalogItem.brand.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)
            return matchesModel && matchesQuery
        }
    }

    public init() {
        refreshMarket(showBanner: false)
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

    private func makeDescription(for item: PhoneCatalogItem, condition: PhoneCondition) -> String {
        switch condition {
        case .brokenScreen:
            return "\(item.brand) \(item.model) \(item.storage). На стекле есть трещины, но сенсор работает чётко. Продаю как есть, хороший вариант под ремонт."
        case .weakBattery:
            return "\(item.brand) \(item.model) \(item.storage). Аккумулятор уже подустал, быстро садится. В остальном без проблем."
        case .dirtyOrBug:
            return "\(item.brand) \(item.model) \(item.storage). Нужна чистка динамиков и сброс до заводских, немного подлагивает из-за забитой памяти."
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
            bannerMessage = "Чат с @\(existing.partnerName) уже открыт в «Чатах»"
            return
        }

        let initialOffer = max(1200, Int(Double(listing.askPrice) * 0.88 / 50) * 50)
        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: "\(listing.catalogItem.model) \(listing.catalogItem.storage)",
            subtitle: "Покупка у продавца",
            partnerName: listing.seller.nickname,
            partnerRating: listing.seller.rating,
            partnerDeals: listing.seller.salesCount,
            askingPrice: listing.askPrice,
            currentOffer: initialOffer,
            messages: [
                ChatMessage(
                    isFromUser: true,
                    text: "Привет! \(listing.catalogItem.model) ещё актуально? Готов забрать за \(initialOffer) грн.",
                    time: nowString()
                ),
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! Прошу \(listing.askPrice) грн. За \(initialOffer) грн пока маловато, давай хотя бы \(max(initialOffer + 300, listing.askPrice - 400)) грн?",
                    time: nowString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Начал торг с @\(listing.seller.nickname) во вкладке «Чаты»"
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
        let cost = inventory[idx].condition.repairCost
        guard cost > 0 else {
            bannerMessage = "Этот телефон уже в отличном состоянии"
            return
        }
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на ремонт"
            return
        }
        balance -= cost
        inventory[idx].condition = .refurbished
        xp += 35
        bannerMessage = "Отремонтировано за \(cost) грн (+35 XP)"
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
        let rating = Double.random(in: 4.4...5.0).rounded(toPlaces: 1)
        let deals = Int.random(in: 5...55)
        let offer = max(1200, Int(Double(price) * Double.random(in: 0.85...0.96) / 50) * 50)
        let title = "\(phone.catalogItem.model) \(phone.catalogItem.storage)"

        let session = ChatSession(
            kind: .sellingToBuyer(phoneId: phone.id),
            title: title,
            subtitle: "Продажа покупателю",
            partnerName: buyer,
            partnerRating: rating,
            partnerDeals: deals,
            askingPrice: price,
            currentOffer: offer,
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! Вижу \(title) за \(price) грн. Могу предложить \(offer) грн, заберу сегодня.",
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
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Сделка уже завершена!", time: nowString()))
            return
        }

        let reply = generateReply(for: &chats[idx], message: trimmed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: nowString()))
    }

    public func adjustOffer(in chatId: UUID, delta: Int) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        chats[idx].currentOffer = max(1000, chats[idx].currentOffer + delta)
        let newOffer = chats[idx].currentOffer
        chats[idx].messages.append(ChatMessage(
            isFromUser: true,
            text: "Предлагаю фиксировать цену \(newOffer) грн.",
            time: nowString()
        ))
        chats[idx].messages.append(ChatMessage(
            isFromUser: false,
            text: "Ок, \(newOffer) грн — жми кнопку сделки, если подтверждаем!",
            time: nowString()
        ))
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
            let buyCost = inventory.first(where: { $0.id == phoneId })?.buyPrice ?? 0
            let profit = price - buyCost
            balance += price
            totalProfit += profit
            xp += 60
            chats[idx].isClosed = true
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Отлично, беру за \(price) грн! Оплату отправил.", time: nowString()))
            dealsHistory.insert(
                DealRecord(title: title, buyPrice: buyCost, sellPrice: price, netProfit: profit, partnerName: partner),
                at: 0
            )
            inventory.removeAll { $0.id == phoneId }
            bannerMessage = "Продано за \(price) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн (+60 XP)"
        }
    }

    private func generateReply(for session: inout ChatSession, message: String) -> String {
        let lower = message.lowercased()
        let nums = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let n = nums.first {
            session.currentOffer = n
            return "Принято, \(n) грн! Можем закрывать по этой цене."
        }
        if lower.contains("скин") || lower.contains("торг") || lower.contains("дешев") {
            let step = (caseBuying(session) ? -300 : 300)
            session.currentOffer = max(1000, session.currentOffer + step)
            return "Давай на \(session.currentOffer) грн сойдёмся?"
        }
        if lower.contains("сегодня") || lower.contains("забирай") || lower.contains("беру") {
            return "Отлично, тогда \(session.currentOffer) грн — жми кнопку сделки!"
        }
        return "Понял тебя. Предлагаю \(session.currentOffer) грн — подтверждаем?"
    }

    private func caseBuying(_ session: ChatSession) -> Bool {
        if case .buyingFromSeller = session.kind { return true }
        return false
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
        ZStack(alignment: .top) {
            TabView {
                MarketTabView(vm: vm)
                    .tabItem {
                        Label("Лента", systemImage: "bag.fill")
                    }

                StockTabView(vm: vm)
                    .tabItem {
                        Label("Склад (\(vm.inventory.count))", systemImage: "wrench.and.screwdriver.fill")
                    }

                ChatsTabView(vm: vm)
                    .tabItem {
                        Label("Чаты (\(vm.chats.filter { !$0.isClosed }.count))", systemImage: "bubble.left.and.bubble.right.fill")
                    }
            }
            .tint(.olxTeal)

            if let msg = vm.bannerMessage {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.olxGold)
                    Text(msg)
                        .font(.footnote.weight(.semibold))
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
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.olxDarker)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.olxMint.opacity(0.4), lineWidth: 1)
                )
                .cornerRadius(12)
                .shadow(radius: 8)
                .padding(.horizontal, 12)
                .padding(.top, 6)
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
                                .foregroundColor(.white.opacity(0.8))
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
                            ListingCardView(listing: listing) {
                                selectedListing = listing
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 18)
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

                            if listing.estProfit > 0 {
                                Text("+\(listing.estProfit) грн")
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

                            if listing.condition.repairCost > 0 {
                                Text("Рем: \(listing.condition.repairCost)")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(.olxMuted)
                                    .fixedSize()
                            }
                        }

                        Text("\(listing.seller.city) • Открыть осмотр")
                            .font(.caption2)
                            .foregroundColor(.olxTeal)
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
                        PhoneVisualPreview(item: currentListing.catalogItem, condition: currentListing.condition, width: 112, height: 130)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(currentListing.catalogItem.brand) \(currentListing.catalogItem.model)")
                                .font(.title3.weight(.black))
                                .foregroundColor(.olxDark)
                            Text("Память: \(currentListing.catalogItem.storage)")
                                .font(.caption)
                                .foregroundColor(.olxMuted)
                            Text("Цена лота: \(currentListing.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxTeal)
                            Text("Топ-цена после ремонта: ~\(Int(Double(currentListing.catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)) грн")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color(red: 0.04, green: 0.62, blue: 0.30))
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Диагностика телефона")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        Text("• Состояние: \(currentListing.condition.rawValue)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(currentListing.condition.badgeColor)
                        Text("• Аккумулятор: \(currentListing.condition.batteryHealth)%")
                            .font(.caption)
                            .foregroundColor(.olxDark)
                        Text("• \(currentListing.condition.diagnosticsText)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Описание от продавца")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        Text(currentListing.descriptionText)
                            .font(.subheadline)
                            .foregroundColor(.olxDark)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Продавец: @\(currentListing.seller.nickname)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        Text("Рейтинг ★ \(String(format: "%.1f", currentListing.seller.rating)) (\(currentListing.seller.reviewsCount) отзывов) • Продаж: \(currentListing.seller.salesCount) • \(currentListing.seller.city)")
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
                            Text(currentListing.isChecked ? "Проверено" : "Проверка (250 грн)")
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
                        Text("Купить сейчас за \(currentListing.askPrice) грн")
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

                        Button("Взять за свою") {
                            if let p = Int(customPrice), p > 0 {
                                vm.buyListing(currentListing, price: p)
                                dismiss()
                            }
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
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
                            Text("Ур. \(vm.level) • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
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
                            Text("Купи лот в «Ленте», почини при необходимости и выставь на продажу.")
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
                                .foregroundColor(.olxDark)
                            ForEach(vm.dealsHistory) { deal in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(deal.title)
                                            .font(.caption.weight(.bold))
                                        Text("@\(deal.partnerName) • \(deal.sellPrice) грн")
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
            }
            .background(Color.olxBg)
            .navigationTitle("Ремонт и склад")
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
                PhoneVisualPreview(item: phone.catalogItem, condition: phone.condition, width: 82, height: 96)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(phone.catalogItem.model) • \(phone.catalogItem.storage)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.olxDark)
                    Text("Куплен за: \(phone.buyPrice) грн")
                        .font(.caption)
                        .foregroundColor(.olxMuted)
                    Text("Состояние: \(phone.condition.rawValue)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(phone.condition.badgeColor)
                    Text("После ремонта: ~\(phone.refurbishedValue) грн")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxTeal)
                }
            }

            if phone.condition.repairCost > 0 {
                Button {
                    vm.repairPhone(phone.id)
                } label: {
                    Text("Починить за \(phone.condition.repairCost) грн")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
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
                    Text("Чатов пока нет. Открой телефон в «Ленте» для торга или выставь свой телефон со «Склада».")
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
                                    Text(session.isClosed ? "Закрыто" : "\(session.currentOffer) грн")
                                        .font(.caption.weight(.black))
                                        .foregroundColor(session.isClosed ? .gray : .olxTeal)
                                }
                                Text("\(session.title) • \(session.subtitle)")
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
            .navigationTitle("Чаты")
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
                        Text("@\(chat.partnerName) (\(chat.subtitle))")
                            .font(.subheadline.weight(.bold))
                        Text("Оффер: \(chat.currentOffer) грн • Старт: \(chat.askingPrice) грн")
                            .font(.caption)
                            .foregroundColor(.olxTeal)
                    }
                    Spacer()
                    if !chat.isClosed {
                        Button("Сделка \(chat.currentOffer)") {
                            vm.completeDeal(in: chatId)
                        }
                        .font(.caption.weight(.black))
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

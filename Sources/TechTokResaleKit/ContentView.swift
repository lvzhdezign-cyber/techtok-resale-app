import SwiftUI

extension Color {
    static let olxDark = Color(red: 0.01, green: 0.16, blue: 0.20)
    static let olxDarker = Color(red: 0.00, green: 0.10, blue: 0.13)
    static let olxTeal = Color(red: 0.00, green: 0.68, blue: 0.61)
    static let olxMint = Color(red: 0.16, green: 0.95, blue: 0.86)
    static let olxGold = Color(red: 1.00, green: 0.76, blue: 0.18)
    static let olxBg = Color(red: 0.92, green: 0.95, blue: 0.96)
    static let olxCard = Color.white
    static let olxMuted = Color(red: 0.38, green: 0.44, blue: 0.47)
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
        case .brokenScreen: return 0.50
        case .weakBattery: return 0.70
        case .dirtyOrBug: return 0.75
        case .good: return 0.94
        case .refurbished: return 1.12
        }
    }

    var badgeColor: Color {
        switch self {
        case .brokenScreen: return Color(red: 0.92, green: 0.20, blue: 0.24)
        case .weakBattery: return Color(red: 0.96, green: 0.52, blue: 0.08)
        case .dirtyOrBug: return Color(red: 0.56, green: 0.27, blue: 0.92)
        case .good: return Color(red: 0.12, green: 0.53, blue: 0.95)
        case .refurbished: return Color(red: 0.04, green: 0.68, blue: 0.45)
        }
    }

    var shortHint: String {
        switch self {
        case .brokenScreen: return "Стекло в трещинах, сенсор ок"
        case .weakBattery: return "Батарея ~64%, быстро садится"
        case .dirtyOrBug: return "Пыль в сетках + нужны сброс/чистка"
        case .good: return "Живой аппарат, без критичных косяков"
        case .refurbished: return "Восстановлен, высокий спрос"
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
    public let descriptionText: String
    public var isSold: Bool = false

    public var potentialNetProfitAfterRepair: Int {
        let repairedValue = Int(Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)
        return repairedValue - askPrice - condition.repairCost
    }
}

public struct InventoryPhone: Identifiable, Sendable {
    public let id = UUID()
    public let catalogItem: PhoneCatalogItem
    public let buyPrice: Int
    public var condition: PhoneCondition
    public var listedPrice: Int? = nil

    public var estimatedMarketValue: Int {
        Int(Double(catalogItem.marketPrice) * condition.priceMultiplier)
    }

    public var refurbishedPrice: Int {
        Int(Double(catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)
    }
}

public struct DealRecord: Identifiable, Sendable {
    public let id = UUID()
    public let title: String
    public let buyPrice: Int
    public let sellPrice: Int
    public let netProfit: Int
    public let buyerName: String
}

public struct ChatMessage: Identifiable, Sendable {
    public let id = UUID()
    public let isFromUser: Bool
    public let text: String
    public let time: String
}

public struct BuyerChatSession: Identifiable, Sendable {
    public let id = UUID()
    public let phoneId: UUID
    public let phoneTitle: String
    public let buyerName: String
    public let buyerRating: Double
    public let buyerPurchases: Int
    public var askingPrice: Int
    public var currentOffer: Int
    public var messages: [ChatMessage]
    public var isDealClosed: Bool = false
}

struct RealisticPhoneMockup: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    var width: CGFloat = 94
    var height: CGFloat = 104

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            item.accentColor.opacity(0.28),
                            Color.olxTeal.opacity(0.10),
                            item.accentColor.opacity(0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: width, height: height)

            let bodyW = min(width * 0.56, height * 0.78)
            let bodyH = height * 0.84

            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [item.accentColor.opacity(0.9), item.accentColor.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: bodyW, height: bodyH)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.65), lineWidth: 1.2)
                    )
                    .shadow(color: item.accentColor.opacity(0.35), radius: 5, x: 0, y: 3)

                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.11, green: 0.15, blue: 0.22),
                                item.accentColor.opacity(0.38),
                                Color(red: 0.06, green: 0.09, blue: 0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: bodyW - 6, height: bodyH - 6)

                Path { p in
                    p.move(to: CGPoint(x: -bodyW * 0.25, y: -bodyH * 0.35))
                    p.addLine(to: CGPoint(x: bodyW * 0.28, y: bodyH * 0.32))
                }
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.32), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 4
                )
                .frame(width: bodyW - 6, height: bodyH - 6)
                .clipped()

                if item.isApple {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: bodyW * 0.34, height: 5)
                        .offset(y: -bodyH * 0.33)
                } else {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 5.5, height: 5.5)
                        .offset(y: -bodyH * 0.33)
                }

                if condition == .brokenScreen {
                    ZStack {
                        Path { crack in
                            crack.move(to: CGPoint(x: bodyW * 0.65, y: bodyH * 0.15))
                            crack.addLine(to: CGPoint(x: bodyW * 0.42, y: bodyH * 0.38))
                            crack.addLine(to: CGPoint(x: bodyW * 0.56, y: bodyH * 0.56))
                            crack.addLine(to: CGPoint(x: bodyW * 0.25, y: bodyH * 0.78))
                            crack.move(to: CGPoint(x: bodyW * 0.42, y: bodyH * 0.38))
                            crack.addLine(to: CGPoint(x: bodyW * 0.20, y: bodyH * 0.44))
                        }
                        .stroke(Color.white.opacity(0.92), style: StrokeStyle(lineWidth: 1.3, lineCap: .round, lineJoin: .round))
                    }
                    .frame(width: bodyW - 6, height: bodyH - 6)
                }

                if condition == .weakBattery {
                    HStack(spacing: 2) {
                        Image(systemName: "battery.0")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.red)
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.65))
                    .cornerRadius(4)
                }

                if condition == .dirtyOrBug {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.olxGold)
                        .padding(4)
                        .background(Color.black.opacity(0.65))
                        .clipShape(Circle())
                }

                if condition == .refurbished {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.olxMint)
                        .padding(3)
                        .background(Color.black.opacity(0.55))
                        .clipShape(Circle())
                        .offset(x: bodyW * 0.25, y: bodyH * 0.25)
                }
            }

            VStack {
                HStack {
                    Text(item.brand.uppercased())
                        .font(.system(size: 8, weight: .black))
                        .tracking(0.5)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.olxDark.opacity(0.85))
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
    @Published public var searchText: String = ""
    @Published public var selectedModelFilter: String = "Все"

    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryPhone] = []
    @Published public var chats: [BuyerChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var bannerMessage: String? = nil

    public let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, accentColor: .purple, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, accentColor: .blue, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, accentColor: .indigo, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, accentColor: .pink, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, accentColor: .brown, isApple: true),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, accentColor: .green, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, accentColor: .cyan, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, accentColor: .teal, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, accentColor: .orange, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, accentColor: .mint, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "POCO F6", storage: "256 ГБ", marketPrice: 14500, accentColor: .yellow, isApple: false),
        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, accentColor: .green, isApple: false),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, accentColor: .blue, isApple: false),
        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, accentColor: .indigo, isApple: false),
        PhoneCatalogItem(brand: "OnePlus", model: "12", storage: "256 ГБ", marketPrice: 25000, accentColor: .red, isApple: false)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_tech99", rating: 4.9, reviewsCount: 34, salesCount: 29, purchasesCount: 12, city: "Киев, Оболонь"),
        SellerProfile(nickname: "sasha_skupka", rating: 4.6, reviewsCount: 88, salesCount: 112, purchasesCount: 45, city: "Львов, Центр"),
        SellerProfile(nickname: "marina_k", rating: 5.0, reviewsCount: 11, salesCount: 4, purchasesCount: 19, city: "Днепр, Центр"),
        SellerProfile(nickname: "max_remsrv", rating: 4.8, reviewsCount: 52, salesCount: 61, purchasesCount: 9, city: "Одесса, Таирова"),
        SellerProfile(nickname: "denis_ua", rating: 4.3, reviewsCount: 17, salesCount: 8, purchasesCount: 23, city: "Харьков, Алексеевка"),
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
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = query.isEmpty
                || item.catalogItem.model.lowercased().contains(query)
                || item.catalogItem.brand.lowercased().contains(query)
                || item.seller.nickname.lowercased().contains(query)
            return matchesModel && matchesQuery
        }
    }

    public init() {
        refreshMarket(showBanner: false)
    }

    public func refreshMarket(showBanner: Bool = true) {
        var generated: [MarketListing] = []
        let shuffled = catalog.shuffled()
        for item in shuffled.prefix(12) {
            let cond = PhoneCondition.allCases.randomElement()!
            let seller = sellers.randomElement()!
            let rawAsk = Double(item.marketPrice) * cond.priceMultiplier * Double.random(in: 0.86...1.04)
            let ask = max(1500, Int(rawAsk / 50) * 50)
            let desc = makeDescription(for: item, condition: cond)
            generated.append(MarketListing(
                catalogItem: item,
                askPrice: ask,
                condition: cond,
                seller: seller,
                descriptionText: desc
            ))
        }
        listings = generated
        if showBanner {
            bannerMessage = "Лента OLX обновлена — свежие лоты уже ждут!"
        }
    }

    private func makeDescription(for item: PhoneCatalogItem, condition: PhoneCondition) -> String {
        switch condition {
        case .brokenScreen:
            return "\(item.brand) \(item.model) \(item.storage). Сенсор откликается без проблем, но на стекле есть трещины. Отдаю дёшево под переклейку."
        case .weakBattery:
            return "\(item.brand) \(item.model) \(item.storage). Аккумулятор быстро садится на холоде и при играх, пора менять. Остальное работает."
        case .dirtyOrBug:
            return "\(item.brand) \(item.model) \(item.storage). Подзабиты сетки динамиков и накопилась куча мусора, нужна чистка и сброс настроек."
        case .good:
            return "\(item.brand) \(item.model) \(item.storage). Живой экземпляр, всё работает стабильно, носили аккуратно."
        case .refurbished:
            return "\(item.brand) \(item.model) \(item.storage). Полностью обслужен и готов к продаже конечному покупателю."
        }
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }) else { return }
        guard balance >= price else {
            bannerMessage = "Не хватает денег: нужно \(price) грн"
            return
        }
        balance -= price
        listings[idx].isSold = true

        let owned = InventoryPhone(
            catalogItem: listing.catalogItem,
            buyPrice: price,
            condition: listing.condition
        )
        inventory.insert(owned, at: 0)
        bannerMessage = "Взял \(listing.catalogItem.model) за \(price) грн. Зайди в «Ремонт»!"
    }

    public func repairPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        let cost = inventory[idx].condition.repairCost
        guard cost > 0 else {
            bannerMessage = "Этот аппарат уже в отличном состоянии"
            return
        }
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на ремонт — не хватает средств"
            return
        }
        balance -= cost
        inventory[idx].condition = .refurbished
        bannerMessage = "Отремонтировано за \(cost) грн! Можно выжимать максимум"
    }

    public func listPhoneForSale(_ phoneId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        inventory[idx].listedPrice = price
        let phone = inventory[idx]

        if chats.contains(where: { $0.phoneId == phoneId && !$0.isDealClosed }) {
            bannerMessage = "Покупатель уже ждёт тебя в чатах"
            return
        }

        let buyer = buyerNames.randomElement()!
        let rating = Double.random(in: 4.4...5.0).rounded(toPlaces: 1)
        let purchases = Int.random(in: 4...54)
        let initialOffer = Int(Double(price) * Double.random(in: 0.84...0.96) / 50) * 50

        let title = "\(phone.catalogItem.model) \(phone.catalogItem.storage)"
        let session = BuyerChatSession(
            phoneId: phone.id,
            phoneTitle: title,
            buyerName: buyer,
            buyerRating: rating,
            buyerPurchases: purchases,
            askingPrice: price,
            currentOffer: initialOffer,
            messages: [
                ChatMessage(
                    isFromUser: false,
                    text: "Привет! \(title) за \(price) грн ещё в продаже? Готов предложить \(initialOffer) грн, заберу быстро.",
                    time: currentTimeString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Выставлено за \(price) грн! Написал @\(buyer)"
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }

        chats[idx].messages.append(ChatMessage(isFromUser: true, text: trimmed, time: currentTimeString()))

        if chats[idx].isDealClosed {
            chats[idx].messages.append(ChatMessage(
                isFromUser: false,
                text: "Сделка уже закрыта, спасибо!",
                time: currentTimeString()
            ))
            return
        }

        let reply = generateBuyerReply(for: &chats[idx], userMessage: trimmed)
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: currentTimeString()))
    }

    public func acceptDeal(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isDealClosed else { return }
        let dealPrice = chats[idx].currentOffer
        let phoneId = chats[idx].phoneId
        let buyer = chats[idx].buyerName
        let title = chats[idx].phoneTitle

        let buyCost = inventory.first(where: { $0.id == phoneId })?.buyPrice ?? 0
        let profit = dealPrice - buyCost

        balance += dealPrice
        totalProfit += profit
        chats[idx].isDealClosed = true
        chats[idx].messages.append(ChatMessage(
            isFromUser: false,
            text: "По рукам! Беру за \(dealPrice) грн. Деньги перевёл!",
            time: currentTimeString()
        ))

        dealsHistory.insert(
            DealRecord(title: title, buyPrice: buyCost, sellPrice: dealPrice, netProfit: profit, buyerName: buyer),
            at: 0
        )
        inventory.removeAll { $0.id == phoneId }
        bannerMessage = "Продано за \(dealPrice) грн! Профит: \(profit >= 0 ? "+\(profit)" : "\(profit)") грн"
    }

    private func generateBuyerReply(for session: inout BuyerChatSession, userMessage: String) -> String {
        let lower = userMessage.lowercased()

        let numbers = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let proposedPrice = numbers.first {
            if proposedPrice <= session.currentOffer + 600 {
                session.currentOffer = proposedPrice
                return "Договорились на \(proposedPrice) грн! Жми «Продать за \(proposedPrice)», забираю."
            } else {
                let counter = Int(Double(proposedPrice + session.currentOffer) / 2.0 / 50) * 50
                session.currentOffer = counter
                return "\(proposedPrice) грн чуть выше бюджета... Давай сойдёмся на \(counter) грн?"
            }
        }

        if lower.contains("торг") || lower.contains("дешев") || lower.contains("скид") || lower.contains("цена") || lower.contains("скин") {
            let bump = min(session.askingPrice, session.currentOffer + 350)
            session.currentOffer = bump
            return "Могу поднять до \(bump) грн, если заберу сегодня."
        }

        if lower.contains("ремонт") || lower.contains("экран") || lower.contains("акб") || lower.contains("состоян") || lower.contains("топ") {
            let bump = min(session.askingPrice, session.currentOffer + 250)
            session.currentOffer = bump
            return "Понял, звучит бодро. Готов дать \(bump) грн — жми кнопку продажи, если подходит."
        }

        if lower.contains("встреч") || lower.contains("где") || lower.contains("метро") || lower.contains("достав") || lower.contains("почт") || lower.contains("забирай") {
            return "Могу подъехать сегодня или оформим доставку. Фиксируем \(session.currentOffer) грн?"
        }

        if lower.contains("бери") || lower.contains("согласен") || lower.contains("ок") || lower.contains("да") {
            return "Отлично! Тогда \(session.currentOffer) грн — жми «Продать» и забирай оплату."
        }

        return "Принял! Напиши цену в грн или жми «Продать», если оффер устраивает."
    }

    private func currentTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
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
                        Label("OLX Лента", systemImage: "bag.fill")
                    }

                RepairAndStockTabView(vm: vm)
                    .tabItem {
                        Label("Склад (\(vm.inventory.count))", systemImage: "wrench.and.screwdriver.fill")
                    }

                ChatsTabView(vm: vm)
                    .tabItem {
                        Label("Чаты (\(vm.chats.filter { !$0.isDealClosed }.count))", systemImage: "bubble.left.and.bubble.right.fill")
                    }
            }
            .tint(.olxTeal)

            if let msg = vm.bannerMessage {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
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
                .padding(.vertical, 11)
                .background(
                    LinearGradient(
                        colors: [Color.olxDarker, Color.olxDark],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.olxMint.opacity(0.45), lineWidth: 1)
                )
                .cornerRadius(14)
                .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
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
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Text("OLX")
                                .font(.system(size: 24, weight: .black))
                                .foregroundColor(.olxMint)
                            Text("FLIP")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.olxGold)
                                .foregroundColor(.olxDarker)
                                .cornerRadius(6)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            HStack(spacing: 4) {
                                Image(systemName: "wallet.pass.fill")
                                    .font(.caption)
                                    .foregroundColor(.olxMint)
                                Text("\(vm.balance) грн")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundColor(.white)
                            }
                            Text("Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(vm.totalProfit >= 0 ? .olxMint : .orange)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.11))
                        .cornerRadius(12)

                        Button {
                            vm.refreshMarket()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.olxDarker)
                                .padding(9)
                                .background(Color.olxMint)
                                .clipShape(Circle())
                        }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.olxTeal)
                        TextField("Найти iPhone, Galaxy, Pixel...", text: $vm.searchText)
                            .foregroundColor(.olxDark)
                            .autocorrectionDisabled(false)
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
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 14)
                .background(
                    LinearGradient(
                        colors: [Color.olxDarker, Color.olxDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(vm.modelFilterOptions, id: \.self) { modelName in
                            let active = (vm.selectedModelFilter == modelName)
                            Button {
                                vm.selectedModelFilter = modelName
                            } label: {
                                Text(modelName)
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 8)
                                    .background(
                                        active
                                            ? LinearGradient(colors: [Color.olxTeal, Color.olxMint.opacity(0.85)], startPoint: .leading, endPoint: .trailing)
                                            : LinearGradient(colors: [Color.white, Color.white], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .foregroundColor(active ? .olxDarker : .olxDark)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18)
                                            .stroke(active ? Color.clear : Color.olxTeal.opacity(0.25), lineWidth: 1)
                                    )
                                    .cornerRadius(18)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
                .background(Color.olxBg)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(vm.filteredListings) { listing in
                            ListingRowCard(listing: listing) {
                                selectedListing = listing
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 20)
                }
                .background(Color.olxBg)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedListing) { listing in
                ListingDetailSheet(vm: vm, listing: listing)
            }
        }
    }
}

struct ListingRowCard: View {
    let listing: MarketListing
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    RealisticPhoneMockup(
                        item: listing.catalogItem,
                        condition: listing.condition,
                        width: 96,
                        height: 108
                    )

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(listing.catalogItem.model) \(listing.catalogItem.storage)")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxDark)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                        }

                        HStack(spacing: 8) {
                            Text("\(listing.askPrice) грн")
                                .font(.title3.weight(.black))
                                .foregroundColor(.olxDark)

                            let estProfit = listing.potentialNetProfitAfterRepair
                            if estProfit > 0 {
                                Text("+\(estProfit) грн")
                                    .font(.caption2.weight(.black))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Color.green.opacity(0.16))
                                    .foregroundColor(Color(red: 0.04, green: 0.62, blue: 0.30))
                                    .cornerRadius(6)
                            }
                        }

                        HStack(spacing: 6) {
                            Text(listing.condition.rawValue)
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(listing.condition.badgeColor.opacity(0.15))
                                .foregroundColor(listing.condition.badgeColor)
                                .cornerRadius(6)

                            if listing.condition.repairCost > 0 {
                                Text("Рем: \(listing.condition.repairCost) грн")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(.olxMuted)
                            }
                        }

                        Text(listing.seller.city)
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                }

                Divider()

                HStack(spacing: 6) {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundColor(.olxTeal)
                    Text("@\(listing.seller.nickname)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxDark)

                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.olxGold)
                        Text(String(format: "%.1f", listing.seller.rating))
                            .font(.caption.weight(.bold))
                            .foregroundColor(.olxDark)
                    }

                    Spacer()

                    Text("Продаж: \(listing.seller.salesCount)")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.olxMuted)
                }
            }
            .padding(12)
            .background(Color.olxCard)
            .cornerRadius(14)
            .shadow(color: Color.olxDark.opacity(0.07), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct ListingDetailSheet: View {
    @ObservedObject var vm: OlxResaleViewModel
    let listing: MarketListing
    @Environment(\.dismiss) private var dismiss
    @State private var offerText: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        RealisticPhoneMockup(
                            item: listing.catalogItem,
                            condition: listing.condition,
                            width: 118,
                            height: 132
                        )
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(listing.catalogItem.brand) \(listing.catalogItem.model)")
                                .font(.title3.weight(.black))
                                .foregroundColor(.olxDark)
                            Text("Память: \(listing.catalogItem.storage)")
                                .font(.subheadline)
                                .foregroundColor(.olxMuted)
                            Text("Цена лота: \(listing.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxTeal)
                            Text("Топ-цена после ремонта: ~\(Int(Double(listing.catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)) грн")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(Color(red: 0.04, green: 0.62, blue: 0.30))
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Состояние и описание")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        Text(listing.condition.shortHint)
                            .font(.caption.weight(.bold))
                            .foregroundColor(listing.condition.badgeColor)
                        Text(listing.descriptionText)
                            .font(.body)
                            .foregroundColor(.olxDark)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Продавец")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        HStack {
                            Text("@\(listing.seller.nickname)")
                                .font(.headline)
                            Spacer()
                            Label(String(format: "%.1f (%d)", listing.seller.rating, listing.seller.reviewsCount), systemImage: "star.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.olxGold)
                        }
                        Text("Продаж: \(listing.seller.salesCount) • Покупок: \(listing.seller.purchasesCount) • \(listing.seller.city)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(12)

                    Button {
                        vm.buyListing(listing, price: listing.askPrice)
                        dismiss()
                    } label: {
                        Text("Купить за \(listing.askPrice) грн")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.olxDark)
                            .foregroundColor(.olxMint)
                            .cornerRadius(12)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Предложить свою цену")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        HStack(spacing: 8) {
                            TextField("Сумма в грн", text: $offerText)
                                .keyboardType(.numberPad)
                                .padding(11)
                                .background(Color.olxBg)
                                .cornerRadius(10)

                            Button("Взять за свою") {
                                if let custom = Int(offerText), custom > 0 {
                                    vm.buyListing(listing, price: custom)
                                    dismiss()
                                }
                            }
                            .font(.subheadline.weight(.bold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.olxTeal)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .padding(14)
            }
            .background(Color.olxBg)
            .navigationTitle("Карточка лота")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }
}

struct RepairAndStockTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Баланс: \(vm.balance) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Text("Чистый профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.olxMint)
                        }
                        Spacer()
                        Text("На складе: \(vm.inventory.count)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxGold)
                    }
                    .padding(14)
                    .background(Color.olxDark)
                    .cornerRadius(14)

                    if vm.inventory.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.olxTeal)
                            Text("Склад пока пуст")
                                .font(.headline)
                                .foregroundColor(.olxDark)
                            Text("Купи телефон во вкладке «OLX Лента», почини его и выстави на продажу.")
                                .font(.subheadline)
                                .foregroundColor(.olxMuted)
                                .multilineTextAlignment(.center)
                        }
                        .padding(32)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(14)
                    } else {
                        ForEach(vm.inventory) { phone in
                            InventoryPhoneCard(vm: vm, phone: phone)
                        }
                    }

                    if !vm.dealsHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Закрытые сделки")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxDark)
                            ForEach(vm.dealsHistory) { deal in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(deal.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.olxDark)
                                        Text("Покупатель @\(deal.buyerName) • Продажа \(deal.sellPrice) грн")
                                            .font(.caption)
                                            .foregroundColor(.olxMuted)
                                    }
                                    Spacer()
                                    Text(deal.netProfit >= 0 ? "+\(deal.netProfit) грн" : "\(deal.netProfit) грн")
                                        .font(.subheadline.weight(.black))
                                        .foregroundColor(deal.netProfit >= 0 ? Color(red: 0.04, green: 0.62, blue: 0.30) : .red)
                                }
                                .padding(10)
                                .background(Color.olxBg)
                                .cornerRadius(10)
                            }
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(14)
                    }
                }
                .padding(14)
            }
            .background(Color.olxBg)
            .navigationTitle("Ремонт и склад")
        }
    }
}

struct InventoryPhoneCard: View {
    @ObservedObject var vm: OlxResaleViewModel
    let phone: InventoryPhone
    @State private var sellPriceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                RealisticPhoneMockup(
                    item: phone.catalogItem,
                    condition: phone.condition,
                    width: 88,
                    height: 98
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(phone.catalogItem.model) \(phone.catalogItem.storage)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.olxDark)
                    Text("Куплен за: \(phone.buyPrice) грн")
                        .font(.caption)
                        .foregroundColor(.olxMuted)
                    Text("Состояние: \(phone.condition.rawValue)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(phone.condition.badgeColor)
                    Text("После ремонта: ~\(phone.refurbishedPrice) грн")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.olxTeal)
                }
            }

            if phone.condition.repairCost > 0 {
                Button {
                    vm.repairPhone(phone.id)
                } label: {
                    HStack {
                        Image(systemName: "wrench.and.screwdriver.fill")
                        Text("Починить за \(phone.condition.repairCost) грн")
                    }
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(
                        LinearGradient(
                            colors: [Color.orange, Color(red: 0.92, green: 0.32, blue: 0.10)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }

            HStack(spacing: 8) {
                TextField("Цена продажи", text: $sellPriceText)
                    .keyboardType(.numberPad)
                    .padding(10)
                    .background(Color.olxBg)
                    .cornerRadius(10)
                    .onAppear {
                        if sellPriceText.isEmpty {
                            sellPriceText = "\(phone.estimatedMarketValue)"
                        }
                    }

                Button("Выставить") {
                    let price = Int(sellPriceText) ?? phone.estimatedMarketValue
                    vm.listPhoneForSale(phone.id, price: max(1000, price))
                }
                .font(.subheadline.weight(.bold))
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .background(Color.olxTeal)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.olxDark.opacity(0.06), radius: 5, x: 0, y: 2)
    }
}

struct ChatsTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.chats.isEmpty {
                    Text("Пока пусто. Выставь телефон во вкладке «Склад», и покупатель сам напишет тебе.")
                        .foregroundColor(.olxMuted)
                        .padding(.vertical)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            BuyerChatDetailView(vm: vm, chatId: session.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text("@\(session.buyerName)")
                                        .font(.headline.weight(.bold))
                                        .foregroundColor(.olxDark)
                                    Text("★ \(String(format: "%.1f", session.buyerRating))")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.olxGold)
                                    Spacer()
                                    Text(session.isDealClosed ? "Продано" : "\(session.currentOffer) грн")
                                        .font(.caption.weight(.black))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(session.isDealClosed ? Color.gray.opacity(0.18) : Color.olxTeal.opacity(0.16))
                                        .foregroundColor(session.isDealClosed ? .gray : .olxTeal)
                                        .cornerRadius(6)
                                }
                                Text(session.phoneTitle)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.olxMuted)
                                Text(session.messages.last?.text ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.olxDark)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Чаты покупателей")
        }
    }
}

struct BuyerChatDetailView: View {
    @ObservedObject var vm: OlxResaleViewModel
    let chatId: UUID
    @State private var draftText: String = ""

    var chat: BuyerChatSession? {
        vm.chats.first { $0.id == chatId }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let chat = chat {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("@\(chat.buyerName)")
                            .font(.headline.weight(.bold))
                        Text("★ \(String(format: "%.1f", chat.buyerRating)) • Покупок: \(chat.buyerPurchases)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    Spacer()
                    if !chat.isDealClosed {
                        Button("Продать за \(chat.currentOffer)") {
                            vm.acceptDeal(in: chatId)
                        }
                        .font(.caption.weight(.black))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.olxTeal)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(12)
                .background(Color.white)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chat.messages) { msg in
                            HStack {
                                if msg.isFromUser { Spacer() }
                                VStack(alignment: msg.isFromUser ? .trailing : .leading, spacing: 3) {
                                    Text(msg.text)
                                        .font(.body)
                                        .foregroundColor(msg.isFromUser ? .white : .olxDark)
                                    Text(msg.time)
                                        .font(.system(size: 10))
                                        .foregroundColor(msg.isFromUser ? .white.opacity(0.75) : .olxMuted)
                                }
                                .padding(11)
                                .background(msg.isFromUser ? Color.olxDark : Color.white)
                                .cornerRadius(14)
                                if !msg.isFromUser { Spacer() }
                            }
                        }
                    }
                    .padding(12)
                }
                .background(Color.olxBg)

                if !chat.isDealClosed {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["Скину 300 грн", "Состояние топ", "Забирай сегодня"], id: \.self) { quick in
                                Button(quick) {
                                    vm.sendMessage(in: chatId, text: quick)
                                }
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.white)
                                .foregroundColor(.olxDark)
                                .cornerRadius(14)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                    }
                    .background(Color.olxBg)
                }

                HStack(spacing: 8) {
                    TextField("Напиши на русском...", text: $draftText)
                        .padding(11)
                        .background(Color.olxBg)
                        .cornerRadius(12)

                    Button {
                        vm.sendMessage(in: chatId, text: draftText)
                        draftText = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(11)
                            .background(Color.olxTeal)
                            .clipShape(Circle())
                    }
                }
                .padding(12)
                .background(Color.white)
            }
        }
        .navigationTitle(chat?.phoneTitle ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

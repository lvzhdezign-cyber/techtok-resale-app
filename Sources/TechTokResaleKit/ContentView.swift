import SwiftUI

extension Color {
    static let olxDark = Color(red: 0.0, green: 0.18, blue: 0.21)
    static let olxTeal = Color(red: 0.0, green: 0.65, blue: 0.60)
    static let olxMint = Color(red: 0.14, green: 0.90, blue: 0.86)
    static let olxBg = Color(red: 0.94, green: 0.96, blue: 0.96)
    static let olxCard = Color.white
    static let olxMuted = Color(red: 0.42, green: 0.47, blue: 0.48)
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
        case .refurbished: return 1.08
        }
    }

    var badgeColor: Color {
        switch self {
        case .brokenScreen: return .red
        case .weakBattery: return .orange
        case .dirtyOrBug: return .purple
        case .good: return .blue
        case .refurbished: return Color.olxTeal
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
    public let seller: SellerProfile
    public let descriptionText: String
    public var isSold: Bool = false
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

struct PhoneVisualCard: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    var size: CGFloat = 88

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.22), item.accentColor.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            RoundedRectangle(cornerRadius: size * 0.14)
                .fill(Color.olxDark)
                .frame(width: size * 0.48, height: size * 0.80)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.11)
                        .fill(item.accentColor.opacity(0.35))
                        .padding(3)
                )
                .overlay(alignment: .topLeading) {
                    if item.isApple {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.black.opacity(0.75))
                            .frame(width: size * 0.18, height: size * 0.18)
                            .padding(5)
                    } else {
                        Circle()
                            .fill(Color.black.opacity(0.75))
                            .frame(width: size * 0.10, height: size * 0.10)
                            .padding(5)
                    }
                }
                .overlay {
                    if condition == .brokenScreen {
                        Path { path in
                            path.move(to: CGPoint(x: 4, y: 8))
                            path.addLine(to: CGPoint(x: size * 0.25, y: size * 0.35))
                            path.addLine(to: CGPoint(x: size * 0.14, y: size * 0.55))
                            path.addLine(to: CGPoint(x: size * 0.36, y: size * 0.72))
                        }
                        .stroke(Color.white.opacity(0.9), lineWidth: 1.5)
                    }
                }

            VStack {
                Spacer()
                Text(item.brand.uppercased())
                    .font(.system(size: 8, weight: .bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.9))
                    .foregroundColor(.olxDark)
                    .cornerRadius(4)
                    .padding(.bottom, 4)
            }
        }
    }
}

@MainActor
public final class OlxResaleViewModel: ObservableObject {
    @Published public var balance: Int = 25000
    @Published public var searchText: String = ""
    @Published public var selectedModelFilter: String = "Все"

    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryPhone] = []
    @Published public var chats: [BuyerChatSession] = []
    @Published public var bannerMessage: String? = nil

    public let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, accentColor: .purple, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, accentColor: .blue, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, accentColor: .indigo, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, accentColor: .pink, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, accentColor: .brown, isApple: true),

        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, accentColor: .green, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, accentColor: .gray, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, accentColor: .teal, isApple: false),

        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, accentColor: .orange, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, accentColor: .cyan, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "POCO F6", storage: "256 ГБ", marketPrice: 14500, accentColor: .yellow, isApple: false),

        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, accentColor: .mint, isApple: false),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, accentColor: .blue, isApple: false),

        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, accentColor: .black, isApple: false),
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
        for item in shuffled.prefix(10) {
            let cond = PhoneCondition.allCases.randomElement()!
            let seller = sellers.randomElement()!
            let rawAsk = Double(item.marketPrice) * cond.priceMultiplier * Double.random(in: 0.90...1.05)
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
            bannerMessage = "Лента OLX обновлена — появились новые объявления"
        }
    }

    private func makeDescription(for item: PhoneCatalogItem, condition: PhoneCondition) -> String {
        switch condition {
        case .brokenScreen:
            return "\(item.brand) \(item.model) \(item.storage). Сенсор работает, но есть трещины по стеклу. Продаю как есть."
        case .weakBattery:
            return "\(item.brand) \(item.model) \(item.storage). Аккумулятор быстро садится, нужно менять. В комплекте сам телефон."
        case .dirtyOrBug:
            return "\(item.brand) \(item.model) \(item.storage). Забиты сетки динамиков, нужно почистить и сбросить до заводских."
        case .good:
            return "\(item.brand) \(item.model) \(item.storage). Без ремонтов, всё работает бодро, аккуратное ношение."
        case .refurbished:
            return "\(item.brand) \(item.model) \(item.storage). Полностью обслужен и готов к работе."
        }
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }) else { return }
        guard balance >= price else {
            bannerMessage = "Недостаточно средств на балансе для покупки за \(price) грн"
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
        bannerMessage = "Куплено: \(listing.catalogItem.model) за \(price) грн. Перейди в «Ремонт и склад»!"
    }

    public func repairPhone(_ phoneId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        let cost = inventory[idx].condition.repairCost
        guard cost > 0 else {
            bannerMessage = "Этот телефон уже в отличном состоянии и не требует ремонта"
            return
        }
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на запчасти/ремонт — не хватает средств"
            return
        }
        balance -= cost
        inventory[idx].condition = .refurbished
        bannerMessage = "Ремонт выполнен за \(cost) грн! Состояние: После ремонта"
    }

    public func listPhoneForSale(_ phoneId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == phoneId }) else { return }
        inventory[idx].listedPrice = price
        let phone = inventory[idx]

        if chats.contains(where: { $0.phoneId == phoneId && !$0.isDealClosed }) {
            bannerMessage = "Объявление уже активно в чатах"
            return
        }

        let buyer = buyerNames.randomElement()!
        let rating = Double.random(in: 4.4...5.0).rounded(toPlaces: 1)
        let purchases = Int.random(in: 3...48)
        let initialOffer = Int(Double(price) * Double.random(in: 0.80...0.95) / 50) * 50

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
                    text: "Привет! Вижу \(title) за \(price) грн. Актуально? Могу предложить \(initialOffer) грн, заберу сегодня.",
                    time: currentTimeString()
                )
            ]
        )
        chats.insert(session, at: 0)
        bannerMessage = "Выставлено за \(price) грн! Покупатель @\(buyer) написал в чат"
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

        balance += dealPrice
        chats[idx].isDealClosed = true
        chats[idx].messages.append(ChatMessage(
            isFromUser: false,
            text: "Договорились! Беру за \(dealPrice) грн. Деньги перевёл / наличка на руках!",
            time: currentTimeString()
        ))

        inventory.removeAll { $0.id == phoneId }
        bannerMessage = "Продано за \(dealPrice) грн! Баланс пополнен"
    }

    private func generateBuyerReply(for session: inout BuyerChatSession, userMessage: String) -> String {
        let lower = userMessage.lowercased()

        let numbers = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let proposedPrice = numbers.first {
            if proposedPrice <= session.currentOffer + 500 {
                session.currentOffer = proposedPrice
                return "Окей, \(proposedPrice) грн меня устраивает! Жми «Подтвердить сделку», забираю."
            } else {
                let counter = Int(Double(proposedPrice + session.currentOffer) / 2.0 / 50) * 50
                session.currentOffer = counter
                return "\(proposedPrice) грн немного дороговато... Давай сойдёмся на \(counter) грн?"
            }
        }

        if lower.contains("торг") || lower.contains("дешев") || lower.contains("скид") || lower.contains("цена") {
            let bump = min(session.askingPrice, session.currentOffer + 300)
            session.currentOffer = bump
            return "Могу поднять предложение до \(bump) грн. Выше уже не потяну."
        }

        if lower.contains("ремонт") || lower.contains("экран") || lower.contains("акб") || lower.contains("состоян") {
            return "Понял, главное чтобы всё стабильно работало и не грелось. Напиши итоговую цену, обсудим."
        }

        if lower.contains("встреч") || lower.contains("где") || lower.contains("метро") || lower.contains("достав") || lower.contains("почт") {
            return "Могу подъехать сегодня вечером или оформим безопасную доставку. Какая финальная цена?"
        }

        if lower.contains("бери") || lower.contains("согласен") || lower.contains("ок") || lower.contains("да") {
            return "Супер! Тогда фиксируем \(session.currentOffer) грн — жми «Подтвердить сделку»."
        }

        return "Принял, учту. Напиши конкретную цену в гривнах, если готов уступить."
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
                        Label("OLX Лента", systemImage: "magnifyingglass")
                    }

                RepairAndStockTabView(vm: vm)
                    .tabItem {
                        Label("Ремонт (\(vm.inventory.count))", systemImage: "wrench.and.screwdriver")
                    }

                ChatsTabView(vm: vm)
                    .tabItem {
                        Label("Чаты (\(vm.chats.filter { !$0.isDealClosed }.count))", systemImage: "message.fill")
                    }
            }
            .accentColor(.olxTeal)

            if let msg = vm.bannerMessage {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.olxMint)
                    Text(msg)
                        .font(.footnote.weight(.medium))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    Spacer()
                    Button {
                        withAnimation { vm.bannerMessage = nil }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.bold())
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.olxDark)
                .cornerRadius(12)
                .shadow(radius: 6)
                .padding(.horizontal, 12)
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

struct MarketTabView: View {
    @ObservedObject var vm: OlxResaleViewModel
    @State private var selectedListing: MarketListing? = nil

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    HStack {
                        HStack(spacing: 6) {
                            Text("OLX")
                                .font(.title2.weight(.black))
                                .foregroundColor(.olxMint)
                            Text("РЕСЕЙЛ")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.white.opacity(0.15))
                                .foregroundColor(.white)
                                .cornerRadius(6)
                        }

                        Spacer()

                        HStack(spacing: 5) {
                            Image(systemName: "wallet.pass.fill")
                                .foregroundColor(.olxMint)
                            Text("\(vm.balance) грн")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(16)

                        Button {
                            vm.refreshMarket()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(.white)
                                .padding(7)
                                .background(Color.olxTeal)
                                .clipShape(Circle())
                        }
                    }

                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.olxMuted)
                        TextField("Поиск телефона или продавца...", text: $vm.searchText)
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
                    .padding(10)
                    .background(Color.white)
                    .cornerRadius(8)
                }
                .padding()
                .background(Color.olxDark)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(vm.modelFilterOptions, id: \.self) { modelName in
                            let active = (vm.selectedModelFilter == modelName)
                            Button {
                                vm.selectedModelFilter = modelName
                            } label: {
                                Text(modelName)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(active ? Color.olxTeal : Color.white)
                                    .foregroundColor(active ? .white : .olxDark)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(active ? Color.olxTeal : Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .background(Color.olxBg)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(vm.filteredListings) { listing in
                            ListingRowCard(listing: listing) {
                                selectedListing = listing
                            }
                        }
                    }
                    .padding(12)
                }
                .background(Color.olxBg)
            }
            .navigationBarHidden(true)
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
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    PhoneVisualCard(
                        item: listing.catalogItem,
                        condition: listing.condition,
                        size: 92
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(listing.catalogItem.model) \(listing.catalogItem.storage)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.olxDark)
                            .lineLimit(1)

                        Text("\(listing.askPrice) грн")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.olxDark)

                        Text(listing.condition.rawValue)
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(listing.condition.badgeColor.opacity(0.14))
                            .foregroundColor(listing.condition.badgeColor)
                            .cornerRadius(5)

                        Spacer(minLength: 2)

                        Text(listing.seller.city)
                            .font(.caption2)
                            .foregroundColor(.olxMuted)
                    }

                    Spacer()
                }

                Divider()

                HStack(spacing: 6) {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundColor(.olxTeal)
                    Text("@\(listing.seller.nickname)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.olxDark)

                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.orange)
                        Text(String(format: "%.1f", listing.seller.rating))
                            .font(.caption.weight(.bold))
                            .foregroundColor(.olxDark)
                    }

                    Spacer()

                    Text("Продаж: \(listing.seller.salesCount) • Покупок: \(listing.seller.purchasesCount)")
                        .font(.caption2)
                        .foregroundColor(.olxMuted)
                }
            }
            .padding(12)
            .background(Color.olxCard)
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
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
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 16) {
                        PhoneVisualCard(
                            item: listing.catalogItem,
                            condition: listing.condition,
                            size: 120
                        )
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(listing.catalogItem.brand) \(listing.catalogItem.model)")
                                .font(.title3.weight(.bold))
                                .foregroundColor(.olxDark)
                            Text("Память: \(listing.catalogItem.storage)")
                                .font(.subheadline)
                                .foregroundColor(.olxMuted)
                            Text("Цена продавца: \(listing.askPrice) грн")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.olxTeal)
                            Text("Рынок в идеале: ~\(listing.catalogItem.marketPrice) грн")
                                .font(.caption)
                                .foregroundColor(.olxMuted)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Описание")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        Text(listing.descriptionText)
                            .font(.body)
                            .foregroundColor(.olxDark)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.olxBg)
                    .cornerRadius(10)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Продавец")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        HStack {
                            Text("@\(listing.seller.nickname)")
                                .font(.headline)
                            Spacer()
                            Label(String(format: "%.1f (%d)", listing.seller.rating, listing.seller.reviewsCount), systemImage: "star.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.orange)
                        }
                        Text("Совершено продаж: \(listing.seller.salesCount) • Совершено покупок: \(listing.seller.purchasesCount)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                        Text("Локация: \(listing.seller.city)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    .padding()
                    .background(Color.olxBg)
                    .cornerRadius(10)

                    Button {
                        vm.buyListing(listing, price: listing.askPrice)
                        dismiss()
                    } label: {
                        Text("Купить за \(listing.askPrice) грн")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.olxDark)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Предложить свою цену")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.olxDark)
                        HStack {
                            TextField("Сумма в грн", text: $offerText)
                                .keyboardType(.numberPad)
                                .padding(10)
                                .background(Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))

                            Button("Купить за свою") {
                                if let custom = Int(offerText), custom > 0 {
                                    vm.buyListing(listing, price: custom)
                                    dismiss()
                                }
                            }
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .background(Color.olxTeal)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(Color.olxBg)
                    .cornerRadius(10)
                }
                .padding()
            }
            .navigationTitle("Объявление")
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
        NavigationView {
            ScrollView {
                if vm.inventory.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.system(size: 40))
                            .foregroundColor(.olxMuted)
                        Text("У тебя пока нет телефонов на складе")
                            .font(.headline)
                            .foregroundColor(.olxDark)
                        Text("Купи лот во вкладке «OLX Лента», чтобы отремонтировать и перепродать.")
                            .font(.subheadline)
                            .foregroundColor(.olxMuted)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(vm.inventory) { phone in
                            InventoryPhoneCard(vm: vm, phone: phone)
                        }
                    }
                    .padding()
                }
            }
            .background(Color.olxBg)
            .navigationTitle("Ремонт и перепродажа")
        }
    }
}

struct InventoryPhoneCard: View {
    @ObservedObject var vm: OlxResaleViewModel
    let phone: InventoryPhone
    @State private var sellPriceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                PhoneVisualCard(item: phone.catalogItem, condition: phone.condition, size: 80)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(phone.catalogItem.model) \(phone.catalogItem.storage)")
                        .font(.headline)
                        .foregroundColor(.olxDark)
                    Text("Куплен за: \(phone.buyPrice) грн")
                        .font(.caption)
                        .foregroundColor(.olxMuted)
                    Text("Состояние: \(phone.condition.rawValue)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(phone.condition.badgeColor)
                    Text("Оценка после ремонта: ~\(Int(Double(phone.catalogItem.marketPrice) * PhoneCondition.refurbished.priceMultiplier)) грн")
                        .font(.caption)
                        .foregroundColor(.olxTeal)
                }
            }

            if phone.condition.repairCost > 0 {
                Button {
                    vm.repairPhone(phone.id)
                } label: {
                    HStack {
                        Image(systemName: "wrench.fill")
                        Text("Отремонтировать (\(phone.condition.repairCost) грн)")
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }

            HStack {
                TextField("Цена продажи (грн)", text: $sellPriceText)
                    .keyboardType(.numberPad)
                    .padding(9)
                    .background(Color.olxBg)
                    .cornerRadius(8)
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
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.olxDark)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.olxCard)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

struct ChatsTabView: View {
    @ObservedObject var vm: OlxResaleViewModel

    var body: some View {
        NavigationView {
            List {
                if vm.chats.isEmpty {
                    Text("Пока нет переписок. Выставь телефон во вкладке «Ремонт», и покупатель напишет тебе сам.")
                        .foregroundColor(.olxMuted)
                        .padding(.vertical)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            BuyerChatDetailView(vm: vm, chatId: session.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("@\(session.buyerName)")
                                        .font(.headline)
                                        .foregroundColor(.olxDark)
                                    Text("★ \(String(format: "%.1f", session.buyerRating))")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.orange)
                                    Spacer()
                                    Text(session.isDealClosed ? "Продано" : "Оффер: \(session.currentOffer) грн")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(session.isDealClosed ? .gray : .olxTeal)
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
            .navigationTitle("Сообщения")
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
                            .font(.headline)
                        Text("Рейтинг ★ \(String(format: "%.1f", chat.buyerRating)) • Покупок: \(chat.buyerPurchases)")
                            .font(.caption)
                            .foregroundColor(.olxMuted)
                    }
                    Spacer()
                    if !chat.isDealClosed {
                        Button("Продать за \(chat.currentOffer)") {
                            vm.acceptDeal(in: chatId)
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.olxTeal)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color.olxBg)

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
                                .padding(10)
                                .background(msg.isFromUser ? Color.olxDark : Color.olxBg)
                                .cornerRadius(12)
                                if !msg.isFromUser { Spacer() }
                            }
                        }
                    }
                    .padding()
                }

                HStack(spacing: 8) {
                    TextField("Напиши сообщение покупателю...", text: $draftText)
                        .padding(10)
                        .background(Color.olxBg)
                        .cornerRadius(10)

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
                .padding()
                .background(Color.white)
            }
        }
        .navigationTitle(chat?.phoneTitle ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

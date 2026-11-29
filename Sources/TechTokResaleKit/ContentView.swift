import SwiftUI

// MARK: - Enums & Design Tokens

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Чёрный"
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неон"
    case cyberCrimson = "Рубин"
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
    case tablets = "Планшеты"

    var icon: String {
        switch self {
        case .phones: return "iphone"
        case .computers: return "laptopcomputer"
        case .consoles: return "gamecontroller.fill"
        case .cars: return "car.fill"
        case .vacuums: return "wind"
        case .tablets: return "ipad"
        }
    }

    var shortHint: String {
        switch self {
        case .phones: return "Флагманы и хиты — история владельцев, камеры, экран, АКБ"
        case .computers: return "MacBook и игровые ноуты — охлаждение, матрица и SSD"
        case .consoles: return "PS5, Xbox, Steam Deck — геймпады, привод и тишина"
        case .cars: return "Седаны, спорткары и гибриды — кузов, мотор и торг"
        case .vacuums: return "Dyson и роботы-пылесосы — тяга, фильтры и станции"
        case .tablets: return "iPad Pro и планшеты — стилус, OLED-экран и память"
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

    var tagline: String {
        switch self {
        case .techHub: return "Смартфоны, компы и консоли • высокий оборот"
        case .autoYard: return "Машины и спорт-лоты • максимальный чек"
        case .homeDistrict: return "Пылесосы и бытовая техника • стабильный спрос"
        case .vipPlaza: return "Редкие издания и коллекционные модели"
        }
    }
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
    case calmWorld = "Ровный день в lvzh_shop"
}

public enum VisualArtworkKind: String, Codable, Sendable {
    case phonePro
    case laptopPro
    case consolePad
    case sportCar
    case vacuumJet
    case tabletPro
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
            self.accent = Color(red: 0.00, green: 0.68, blue: 0.60)
            self.mint = Color(red: 0.22, green: 0.96, blue: 0.84)
            self.gold = Color(red: 1.00, green: 0.76, blue: 0.16)
        case .goldRush:
            self.accent = Color(red: 0.92, green: 0.52, blue: 0.05)
            self.mint = Color(red: 1.00, green: 0.84, blue: 0.28)
            self.gold = Color(red: 0.20, green: 0.92, blue: 0.78)
        case .neonViolet:
            self.accent = Color(red: 0.54, green: 0.25, blue: 0.95)
            self.mint = Color(red: 0.32, green: 0.94, blue: 0.92)
            self.gold = Color(red: 1.00, green: 0.72, blue: 0.22)
        case .cyberCrimson:
            self.accent = Color(red: 0.88, green: 0.16, blue: 0.36)
            self.mint = Color(red: 0.25, green: 0.95, blue: 0.85)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.20)
        }

        if mode == .dark {
            self.bg = Color(red: 0.05, green: 0.06, blue: 0.10)
            self.card = Color(red: 0.12, green: 0.14, blue: 0.20)
            self.elevatedCard = Color(red: 0.16, green: 0.19, blue: 0.27)
            self.headerTop = Color(red: 0.04, green: 0.05, blue: 0.09)
            self.headerBottom = Color(red: 0.11, green: 0.15, blue: 0.25)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.68, green: 0.73, blue: 0.80)
            self.border = Color.white.opacity(0.18)
        } else {
            self.bg = Color(red: 0.94, green: 0.96, blue: 0.99)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.97, green: 0.98, blue: 1.00)
            self.headerTop = Color(red: 0.06, green: 0.14, blue: 0.26)
            self.headerBottom = Color(red: 0.03, green: 0.45, blue: 0.52)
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

// MARK: - Models

public struct GoogleAccountProfile: Codable, Sendable, Equatable {
    public var isSignedIn: Bool
    public var fullName: String
    public var email: String
    public var avatarInitials: String
    public var badgeColorHex: String
    public var cloudSyncEnabled: Bool
}

public struct BusinessBranch: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let name: String
    public let districtName: String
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
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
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
        let newMult = isNewItem ? 1.09 : 1.0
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
    public var patience: Int = 5
    public var mood: String = "Спокоен"
    public var safeEscrowEnabled: Bool = true
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
    public var isWalkedAway: Bool = false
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
    var mysteryOpenedCount: Int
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
    var animationsEnabled: Bool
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

// MARK: - Rich Studio Artwork Component

struct StudioProductArtworkView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    let palette: ThemePalette
    var width: CGFloat = 104
    var height: CGFloat = 122
    var zoomed: Bool = false
    var animatedPulse: Bool = true

    @State private var shimmerOffset: CGFloat = -90
    @State private var floatUp: Bool = false

    var body: some View {
        let scale: CGFloat = zoomed ? 1.09 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 14 : 18, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            item.accentColor.opacity(palette.isDark ? 0.52 : 0.32),
                            item.secondaryColor.opacity(palette.isDark ? 0.28 : 0.16),
                            palette.card
                        ],
                        center: .topLeading,
                        startRadius: 6,
                        endRadius: max(width, height)
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 14 : 18, style: .continuous)
                        .stroke(
                            palette.designMode == .neonCyber
                                ? palette.mint.opacity(0.85)
                                : Color.white.opacity(palette.isDark ? 0.22 : 0.55),
                            lineWidth: palette.designMode == .neonCyber ? 2 : 1.5
                        )
                )
                .frame(width: width, height: height)

            // Studio spotlight beam
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: width * 0.55, y: 0))
                p.addLine(to: CGPoint(x: width * 0.24, y: height))
                p.addLine(to: CGPoint(x: 0, y: height))
                p.closeSubpath()
            }
            .fill(Color.white.opacity(palette.isDark ? 0.08 : 0.28))
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 18))

            // Animated light gloss sweep
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.24), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 24, height: height * 1.4)
                .rotationEffect(.degrees(22))
                .offset(x: shimmerOffset)
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: 18))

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
                }
            }
            .offset(y: animatedPulse && floatUp ? -2.2 : 1.5)

            // Top & bottom badges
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
                    Text(item.releaseTag)
                        .font(.system(size: 7.5, weight: .black))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.65))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
                .padding(5)

                Spacer()

                Text(item.brand.uppercased())
                    .font(.system(size: 7.5, weight: .black))
                    .tracking(0.8)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.72))
                    .foregroundColor(.white)
                    .cornerRadius(5)
                    .padding(.bottom, 5)
            }
            .frame(width: width, height: height)
        }
        .onAppear {
            if animatedPulse {
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    floatUp = true
                }
                withAnimation(.linear(duration: 3.6).repeatForever(autoreverses: false)) {
                    shimmerOffset = width + 60
                }
            }
        }
    }

    @ViewBuilder
    private func phoneArtwork(scale: CGFloat) -> some View {
        let w = min(width * 0.54, height * 0.72) * scale
        let h = height * 0.74 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor, item.secondaryColor, Color.black.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w, height: h)
                .shadow(color: item.accentColor.opacity(0.45), radius: 6, x: 0, y: 4)

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.07, green: 0.11, blue: 0.20), item.accentColor.opacity(0.48), item.secondaryColor.opacity(0.32)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w - 5, height: h - 5)

            // Dynamic island pill
            Capsule()
                .fill(Color.black)
                .frame(width: w * 0.34, height: 4)
                .offset(y: -h * 0.37)

            // Pro triple camera module
            VStack(spacing: 2.5) {
                HStack(spacing: 2.5) {
                    cameraLens
                    cameraLens
                }
                cameraLens
            }
            .padding(4)
            .background(Color.black.opacity(0.52))
            .cornerRadius(8)
            .offset(x: -w * 0.15, y: -h * 0.16)

            conditionOverlay(w: w, h: h)
        }
    }

    private var cameraLens: some View {
        Circle()
            .fill(
                RadialGradient(colors: [Color.cyan.opacity(0.75), Color.black], center: .center, startRadius: 0.5, endRadius: 4.5)
            )
            .frame(width: 8.5, height: 8.5)
            .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1))
    }

    @ViewBuilder
    private func laptopArtwork(scale: CGFloat) -> some View {
        let w = width * 0.78 * scale
        let h = height * 0.46 * scale
        VStack(spacing: 2) {
            ZStack {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.08, green: 0.12, blue: 0.22), item.accentColor, item.secondaryColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: w, height: h)
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.white.opacity(0.45), lineWidth: 1.5))

                Image(systemName: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white.opacity(0.9))

                conditionOverlay(w: w, h: h)
            }

            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Color.gray.opacity(0.7), Color.white.opacity(0.85)], startPoint: .leading, endPoint: .trailing))
                .frame(width: w * 1.12, height: 6)
        }
    }

    @ViewBuilder
    private func consoleArtwork(scale: CGFloat) -> some View {
        let s = 54 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor, item.secondaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: s * 1.24, height: s * 0.86)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.5), lineWidth: 1.5))
                .shadow(color: item.accentColor.opacity(0.4), radius: 6, x: 0, y: 4)

            HStack(spacing: 12) {
                Circle().fill(Color.black.opacity(0.75)).frame(width: 11, height: 11)
                    .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                VStack(spacing: 2) {
                    Circle().fill(palette.mint).frame(width: 5, height: 5)
                    Circle().fill(palette.gold).frame(width: 5, height: 5)
                }
            }
        }
    }

    @ViewBuilder
    private func carArtwork(scale: CGFloat) -> some View {
        let w = width * 0.80 * scale
        VStack(spacing: -4) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: w * 0.66, height: 22 * scale)
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(Color.cyan.opacity(0.45))
                        .frame(width: w * 0.50, height: 12 * scale)
                )

            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(
                        LinearGradient(colors: [item.accentColor, Color.black.opacity(0.65)], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: w, height: 22 * scale)
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.45), lineWidth: 1.2))

                HStack {
                    Circle().fill(palette.gold).frame(width: 6, height: 6).padding(.leading, 5)
                    Spacer()
                    Circle().fill(Color.red).frame(width: 6, height: 6).padding(.trailing, 5)
                }
                .frame(width: w)
            }

            HStack(spacing: w * 0.42) {
                wheelView
                wheelView
            }
        }
    }

    private var wheelView: some View {
        Circle()
            .fill(Color.black)
            .frame(width: 14, height: 14)
            .overlay(Circle().fill(Color.gray.opacity(0.8)).frame(width: 6, height: 6))
    }

    @ViewBuilder
    private func vacuumArtwork(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(colors: [item.accentColor, item.secondaryColor], center: .center, startRadius: 4, endRadius: 30 * scale)
                )
                .frame(width: 56 * scale, height: 56 * scale)
                .overlay(Circle().stroke(Color.white.opacity(0.55), lineWidth: 1.5))

            Image(systemName: "tornado")
                .font(.system(size: 24 * scale, weight: .black))
                .foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func tabletArtwork(scale: CGFloat) -> some View {
        let w = width * 0.66 * scale
        let h = height * 0.72 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(
                    LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.45), lineWidth: 1.5))

            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(red: 0.08, green: 0.12, blue: 0.22))
                .frame(width: w - 6, height: h - 6)

            Image(systemName: "pencil.tip.crop.circle.fill")
                .font(.system(size: 20 * scale))
                .foregroundColor(palette.mint)

            conditionOverlay(w: w, h: h)
        }
    }

    @ViewBuilder
    private func conditionOverlay(w: CGFloat, h: CGFloat) -> some View {
        if condition == .broken {
            Path { p in
                p.move(to: CGPoint(x: w * 0.74, y: h * 0.12))
                p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.56))
                p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.86))
            }
            .stroke(Color.white.opacity(0.95), lineWidth: 2)
            .frame(width: w - 6, height: h - 6)
        } else if condition == .dirtyBug {
            Circle()
                .fill(Color.brown.opacity(0.45))
                .frame(width: 14, height: 14)
                .offset(x: w * 0.14, y: h * 0.16)
        } else if condition == .refurbished || isNewItem {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(palette.mint)
                .offset(x: w * 0.22, y: h * 0.25)
        }
    }
}

// MARK: - Main ViewModel

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_mega_save_v4"

    @Published public var googleAccount: GoogleAccountProfile = GoogleAccountProfile(
        isSignedIn: false,
        fullName: "Гость lvzh_shop",
        email: "Войдите в Google для облака",
        avatarInitials: "G",
        badgeColorHex: "blue",
        cloudSyncEnabled: true
    ) { didSet { saveState() } }

    @Published public var themeMode: AppThemeMode = .light { didSet { saveState() } }
    @Published public var accentPreset: CartoonAccentPreset = .mintPop { didSet { saveState() } }
    @Published public var designMode: DesignStyleMode = .realisticStudio { didSet { saveState() } }
    @Published public var selectedDistrict: WorldDistrict = .techHub { didSet { saveState() } }
    @Published public var selectedCategory: BuyCategory = .phones
    @Published public var marketEvent: MarketEvent = .phoneRush { didSet { saveState() } }

    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var onlyRareDeals: Bool = false
    @Published public var conditionFilter: ItemConditionState = .all
    @Published public var minPriceFilterText: String = ""
    @Published public var maxPriceFilterText: String = ""

    @Published public var aggressiveBargain: Bool = false { didSet { saveState() } }
    @Published public var hapticsEnabled: Bool = true { didSet { saveState() } }
    @Published public var animationsEnabled: Bool = true { didSet { saveState() } }

    @Published public var selectedCity: String = "Киев" { didSet { saveState() } }
    @Published public var selectedStreet: String = "ул. Саксаганского, 42" { didSet { saveState() } }
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (350 грн)" { didSet { saveState() } }

    @Published public var balance: Int = 65000 { didSet { saveState() } }
    @Published public var safeVault: Int = 0 { didSet { saveState() } }
    @Published public var debtAmount: Int = 0 { didSet { saveState() } }
    @Published public var totalProfit: Int = 0 { didSet { saveState() } }
    @Published public var bestDealProfit: Int = 0 { didSet { saveState() } }
    @Published public var purchasesCount: Int = 0 { didSet { saveState() } }
    @Published public var spinsCount: Int = 0 { didSet { saveState() } }
    @Published public var mysteryOpenedCount: Int = 0 { didSet { saveState() } }
    @Published public var workshopLevel: Int = 1 { didSet { saveState() } }
    @Published public var perkEye: Int = 1 { didSet { saveState() } }
    @Published public var perkTalk: Int = 1 { didSet { saveState() } }
    @Published public var perkRadar: Int = 1 { didSet { saveState() } }
    @Published public var xp: Int = 0 { didSet { saveState() } }
    @Published public var reputation: Double = 4.9 { didSet { saveState() } }
    @Published public var worldDay: Int = 1 { didSet { saveState() } }
    @Published public var bonusClaimed: Bool = false { didSet { saveState() } }
    @Published public var googleBonusClaimed: Bool = false { didSet { saveState() } }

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
    public let streets = [
        "ул. Саксаганского, 42",
        "пр. Победы, 18",
        "ул. Большая Васильковская, 91",
        "ул. Дерибасовская, 12",
        "пр. Свободы, 24"
    ]
    public let branches = [
        "Отделение №14 • lvzh_shop (350 грн)",
        "Почтомат №7 • Центральный (200 грн)",
        "Авто-бокс №3 • Складской (600 грн)",
        "Точка выдачи lvzh_hub (250 грн)"
    ]

    public let presetGoogleAccounts: [(name: String, email: String, initials: String, color: String)] = [
        ("lvzh Creator", "lvzh.official@gmail.com", "LV", "teal"),
        ("Pupsik Trader", "pupsik.shop@gmail.com", "PT", "purple"),
        ("Kiev Tech Boss", "tech.kyiv.pro@gmail.com", "KT", "blue")
    ]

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

        let playerDisplayName = googleAccount.isSignedIn ? "\(googleAccount.fullName) (Вы)" : "Вы (lvzh_shop)"
        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append((playerDisplayName, levelTitle, netWorth, purchasesCount, true))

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
        case .phoneRush: return item.category == .phones ? 1.14 : 1.0
        case .pcBoom: return (item.category == .computers || item.category == .consoles) ? 1.12 : 1.0
        case .autoWave: return item.category == .cars ? 1.11 : 1.0
        case .cleanSeason: return item.category == .vacuums ? 1.13 : 1.0
        case .tabletTrend: return item.category == .tablets ? 1.12 : 1.0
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

    // MARK: - Huge Catalog (30+ Detailed Products)

    public let catalog: [CatalogLotItem] = [
        // Phones
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 16 Pro Max", spec: "256 ГБ • Титан", marketPrice: 54000,
            colorHex: "gold", secondaryHex: "graphite", artwork: .phonePro,
            phoneStory: "История: куплен в официальном магазине, титановая рамка в идеале, кнопка Camera Control чёткая, 100% оригинальные детали.",
            quickCheckNote: "Проверка: экран 120 Гц, Face ID, микрофоны и батарея в норме.", releaseTag: "PRO MAX"
        ),
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 15 Pro", spec: "128 ГБ • Blue Titanium", marketPrice: 38500,
            colorHex: "indigo", secondaryHex: "cyan", artwork: .phonePro,
            phoneStory: "История: лёгкий титановый корпус, использовался в оригинальном чехле. iCloud чистый, готов к любым проверкам в отделении.",
            quickCheckNote: "Проверка: порт USB-C, True Tone и зум-камера протестированы.", releaseTag: "TITAN"
        ),
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 13 Pro", spec: "256 ГБ • 120Hz", marketPrice: 27500,
            colorHex: "blue", secondaryHex: "teal", artwork: .phonePro,
            phoneStory: "История: владелец обновился на новый айфон и сдал этот 13 Pro. True Tone и Face ID работают чётко, камеры снимают чисто.",
            quickCheckNote: "Проверка: экран без выгораний, связь и динамики громкие.", releaseTag: "ХИТ"
        ),
        CatalogLotItem(
            category: .phones, brand: "Apple", title: "iPhone 12", spec: "128 ГБ • OLED", marketPrice: 16500,
            colorHex: "purple", secondaryHex: "blue", artwork: .phonePro,
            phoneStory: "История: аппарат для звонков и навигатора. Пару раз скользил по столу, но iCloud чистый, ловит сеть уверенно.",
            quickCheckNote: "Проверка: сеть, Wi-Fi, Face ID и кнопки в норме.", releaseTag: "ТОП БЮДЖЕТ"
        ),
        CatalogLotItem(
            category: .phones, brand: "Samsung", title: "Galaxy S24 Ultra", spec: "512 ГБ • S-Pen AI", marketPrice: 44000,
            colorHex: "teal", secondaryHex: "gold", artwork: .phonePro,
            phoneStory: "История: топовый флагман со встроенным пером S-Pen и антибликовым стеклом. Отлично уходит ценителям Android.",
            quickCheckNote: "Проверка: стилус, перископ 5x и ультразвуковой сканер исправны.", releaseTag: "ULTRA"
        ),
        CatalogLotItem(
            category: .phones, brand: "Google", title: "Pixel 8 Pro", spec: "256 ГБ • Tensor G3", marketPrice: 26500,
            colorHex: "cyan", secondaryHex: "indigo", artwork: .phonePro,
            phoneStory: "История: камерафон с чистым Android и шикарной ночной съёмкой. Корпус в отличном цвете Bay.",
            quickCheckNote: "Проверка: термодатчик, экран LTPO и камеры проверены.", releaseTag: "PIXEL"
        ),
        CatalogLotItem(
            category: .phones, brand: "Xiaomi", title: "Xiaomi 14 Ultra", spec: "16/512 ГБ • Leica", marketPrice: 36000,
            colorHex: "graphite", secondaryHex: "orange", artwork: .phonePro,
            phoneStory: "История: фотофлагман с оптикой Leica и огромным блоком камер. Полный комплект с быстрой зарядкой.",
            quickCheckNote: "Проверка: переменная диафрагма и экран 3000 нит в идеале.", releaseTag: "LEICA"
        ),

        // Computers
        CatalogLotItem(
            category: .computers, brand: "Apple", title: "MacBook Pro 14 M3", spec: "16/512 ГБ • Space Black", marketPrice: 64000,
            colorHex: "graphite", secondaryHex: "indigo", artwork: .laptopPro,
            phoneStory: "История: рабочий ноут дизайнера в цвете Space Black. Экран Liquid Retina XDR без царапин, аккумулятор держит весь день.",
            quickCheckNote: "Проверка: порты Thunderbolt, клавиатура и динамики без нареканий.", releaseTag: "M3 PRO"
        ),
        CatalogLotItem(
            category: .computers, brand: "Apple", title: "MacBook Air M2", spec: "16/256 ГБ • Midnight", marketPrice: 39000,
            colorHex: "blue", secondaryHex: "cyan", artwork: .laptopPro,
            phoneStory: "История: использовался для монтажа и учёбы. Тихий, без кулеров, лёгкий корпус.",
            quickCheckNote: "Проверка: клавиатура, трекпад и MagSafe работают стабильно.", releaseTag: "AIR M2"
        ),
        CatalogLotItem(
            category: .computers, brand: "ASUS", title: "ROG Zephyrus G16", spec: "RTX 4070 • OLED 240Hz", marketPrice: 59000,
            colorHex: "red", secondaryHex: "purple", artwork: .laptopPro,
            phoneStory: "История: тонкий игровой монстр с OLED-матрицей. После продувки системы охлаждения тянет любые игры на ультрах.",
            quickCheckNote: "Проверка: видеокарта RTX 4070, RGB-подсветка и кулеры в норме.", releaseTag: "ROG 4070"
        ),
        CatalogLotItem(
            category: .computers, brand: "Lenovo", title: "Legion Pro 5", spec: "Ryzen 7 • RTX 4060", marketPrice: 45000,
            colorHex: "indigo", secondaryHex: "teal", artwork: .laptopPro,
            phoneStory: "История: надёжный геймерский ноутбук с мощным охлаждением. Быстро находит покупателя в Техно-квартале.",
            quickCheckNote: "Проверка: матрица 165 Гц без битых пикселей, SSD быстрый.", releaseTag: "LEGION"
        ),
        CatalogLotItem(
            category: .computers, brand: "Lenovo", title: "ThinkPad X1 Carbon", spec: "i7 • 16/512 ГБ", marketPrice: 29000,
            colorHex: "graphite", secondaryHex: "red", artwork: .laptopPro,
            phoneStory: "История: карбоновый бизнес-ультрабук с легендарной клавиатурой и красным трекпоинтом.",
            quickCheckNote: "Проверка: петли крышки тугие, зарядка Type-C исправна.", releaseTag: "CARBON"
        ),

        // Tablets
        CatalogLotItem(
            category: .tablets, brand: "Apple", title: "iPad Pro 13 M4", spec: "256 ГБ • Tandem OLED", marketPrice: 49500,
            colorHex: "purple", secondaryHex: "cyan", artwork: .tabletPro,
            phoneStory: "История: ультратонкий iPad Pro на чипе M4. Экран ярчайший, брали для рисования и монтажа.",
            quickCheckNote: "Проверка: Face ID, экран OLED и магнитный коннектор стилуса.", releaseTag: "M4 OLED"
        ),
        CatalogLotItem(
            category: .tablets, brand: "Samsung", title: "Galaxy Tab S9 Ultra", spec: "14.6\" • S-Pen в комплекте", marketPrice: 35500,
            colorHex: "teal", secondaryHex: "blue", artwork: .tabletPro,
            phoneStory: "История: огромный планшет-ноутбук с защитой от воды и стилусом в комплекте.",
            quickCheckNote: "Проверка: экран AMOLED 120 Гц и четыре динамика AKG.", releaseTag: "TAB S9"
        ),

        // Consoles
        CatalogLotItem(
            category: .consoles, brand: "Sony", title: "PlayStation 5 Pro", spec: "2 ТБ • PSSR 4K", marketPrice: 31500,
            colorHex: "blue", secondaryHex: "cyan", artwork: .consolePad,
            phoneStory: "История: обновлённая PS5 Pro на 2 ТБ из домашней коллекции. В комплекте DualSense без дрифта стиков.",
            quickCheckNote: "Проверка: HDMI 2.1, Wi-Fi 7 и тишина охлаждения проверены.", releaseTag: "PS5 PRO"
        ),
        CatalogLotItem(
            category: .consoles, brand: "Sony", title: "PlayStation 5 Slim", spec: "1 ТБ • Диск", marketPrice: 22000,
            colorHex: "indigo", secondaryHex: "blue", artwork: .consolePad,
            phoneStory: "История: компактная версия с дисководом. Играли по вечерам, пломбы на месте.",
            quickCheckNote: "Проверка: привод читает диски тихо, геймпад держит заряд.", releaseTag: "SLIM"
        ),
        CatalogLotItem(
            category: .consoles, brand: "Valve", title: "Steam Deck OLED", spec: "512 ГБ • HDR 90Hz", marketPrice: 25500,
            colorHex: "orange", secondaryHex: "purple", artwork: .consolePad,
            phoneStory: "История: портативный ПК для поездок с сочным OLED-экраном и фирменным кейсом.",
            quickCheckNote: "Проверка: стики, курки, тачпады и слот microSD в порядке.", releaseTag: "OLED"
        ),
        CatalogLotItem(
            category: .consoles, brand: "Microsoft", title: "Xbox Series X", spec: "1 ТБ • 4K 120FPS", marketPrice: 19500,
            colorHex: "green", secondaryHex: "graphite", artwork: .consolePad,
            phoneStory: "История: мощная консоль с быстрым SSD и тихим верхним выдувом.",
            quickCheckNote: "Проверка: дисковод, сеть и геймпад протестированы.", releaseTag: "SERIES X"
        ),

        // Cars
        CatalogLotItem(
            category: .cars, brand: "BMW", title: "BMW M340i xDrive", spec: "3.0 TwinPower • Полный", marketPrice: 340000,
            colorHex: "blue", secondaryHex: "cyan", artwork: .sportCar,
            phoneStory: "История: заряженная тройка с легендарным мотором B58. Ухоженный салон, привлекает лучших клиентов авто-площадки.",
            quickCheckNote: "Проверка: турбина, коробка ZF и полный привод работают чётко.", releaseTag: "M-SPORT"
        ),
        CatalogLotItem(
            category: .cars, brand: "Porsche", title: "Porsche Taycan 4S", spec: "Электро • 530 л.с.", marketPrice: 420000,
            colorHex: "red", secondaryHex: "gold", artwork: .sportCar,
            phoneStory: "История: электрический спорткар с мгновенным разгоном и пневмоподвеской. Настоящая жемчужина каталога.",
            quickCheckNote: "Проверка: батарея 96% здоровья, быстрая зарядка и пневма.", releaseTag: "VIP AUTO"
        ),
        CatalogLotItem(
            category: .cars, brand: "BMW", title: "BMW E46 320i", spec: "2.2 • Механика", marketPrice: 185000,
            colorHex: "indigo", secondaryHex: "blue", artwork: .sportCar,
            phoneStory: "История: культовая классика с живым звуком рядной шестёрки. Любители марки охотно торгуются.",
            quickCheckNote: "Проверка: двигатель запускается ровно, ходовая обслужена.", releaseTag: "КЛАССИКА"
        ),
        CatalogLotItem(
            category: .cars, brand: "Toyota", title: "Prius Hybrid", spec: "1.8 • Автомат", marketPrice: 195000,
            colorHex: "teal", secondaryHex: "green", artwork: .sportCar,
            phoneStory: "История: экономичный гибрид для города и доставки. Быстро продаётся без долгого простоя.",
            quickCheckNote: "Проверка: гибридная установка и планетарка в полном порядке.", releaseTag: "ГИБРИД"
        ),

        // Vacuums
        CatalogLotItem(
            category: .vacuums, brand: "Dyson", title: "Dyson V15 Detect", spec: "Лазер • 240 AW", marketPrice: 24500,
            colorHex: "purple", secondaryHex: "gold", artwork: .vacuumJet,
            phoneStory: "История: флагманский пылесос с зелёным лазером подсветки пыли и счётчиком частиц на дисплее.",
            quickCheckNote: "Проверка: турбо-режим, HEPA-фильтр и щётка Fluffy проверены.", releaseTag: "LASER"
        ),
        CatalogLotItem(
            category: .vacuums, brand: "Dyson", title: "Dyson V11 Absolute", spec: "Беспроводной • LCD", marketPrice: 18500,
            colorHex: "indigo", secondaryHex: "purple", artwork: .vacuumJet,
            phoneStory: "История: мощный пылесос для квартиры. После чистки циклона тянет как новый.",
            quickCheckNote: "Проверка: аккумулятор держит до 55 минут в эко-режиме.", releaseTag: "ХИТ ДОМА"
        ),
        CatalogLotItem(
            category: .vacuums, brand: "Roborock", title: "Roborock S8 MaxV", spec: "Станция мойки • AI", marketPrice: 27000,
            colorHex: "cyan", secondaryHex: "teal", artwork: .vacuumJet,
            phoneStory: "История: робот с выдвижной щёткой для углов и базой самоочистки горячей водой.",
            quickCheckNote: "Проверка: лидар строит карту квартиры, датчики чистые.", releaseTag: "AI РОБОТ"
        ),
        CatalogLotItem(
            category: .vacuums, brand: "Xiaomi", title: "Robot Vacuum X20+", spec: "Робот + база", marketPrice: 16000,
            colorHex: "blue", secondaryHex: "mint", artwork: .vacuumJet,
            phoneStory: "История: умный помощник со станцией сбора пыли и вращающимися дисками.",
            quickCheckNote: "Проверка: навигация и док-станция работают без сбоев.", releaseTag: "УМНЫЙ ДОМ"
        )
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, salesCount: 38, city: "Мир lvzh_shop • Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, salesCount: 24, city: "Мир lvzh_shop • Парк", isScammer: false),
        SellerProfile(nickname: "clean_master", rating: 5.0, salesCount: 67, city: "Мир lvzh_shop • Дом-квартал", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.8, salesCount: 92, city: "Мир lvzh_shop • Автозона", isScammer: false),
        SellerProfile(nickname: "kira_gadget", rating: 4.9, salesCount: 51, city: "Мир lvzh_shop • VIP-плаза", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.5, salesCount: 3, city: "Мир lvzh_shop • Тёмный угол", isScammer: true),
        SellerProfile(nickname: "fake_pay_lvzh", rating: 2.8, salesCount: 2, city: "Мир lvzh_shop • Барахолка", isScammer: true)
    ]

    private let buyerPool: [(name: String, scammer: Bool, rating: Double)] = [
        ("pupsik_buyer", false, 4.9),
        ("kira_lvzh", false, 4.9),
        ("roman_torg", false, 4.7),
        ("vika_plus", false, 5.0),
        ("artem_kyiv", false, 4.8),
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
                || item.seller.nickname.lowercased().contains(q)
                || item.item.spec.lowercased().contains(q)

            return matchesCond && matchesPrice && matchesProfit && matchesHot && matchesRare && matchesQuery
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

    // MARK: - Google Account Actions

    public func signInWithGoogle(name: String, email: String, initials: String, colorHex: String) {
        googleAccount = GoogleAccountProfile(
            isSignedIn: true,
            fullName: name,
            email: email,
            avatarInitials: initials,
            badgeColorHex: colorHex,
            cloudSyncEnabled: true
        )
        if !googleBonusClaimed {
            googleBonusClaimed = true
            balance += 10000
            xp += 50
            bannerMessage = "Вход через Google (\(email))! Бонус +10 000 грн и +50 XP!"
        } else {
            bannerMessage = "Аккаунт Google подключён: \(email)"
        }
    }

    public func signOutGoogle() {
        googleAccount = GoogleAccountProfile(
            isSignedIn: false,
            fullName: "Гость lvzh_shop",
            email: "Войдите в Google для облака",
            avatarInitials: "G",
            badgeColorHex: "blue",
            cloudSyncEnabled: false
        )
        bannerMessage = "Вы вышли из Google-аккаунта (локальное сохранение активно)"
    }

    // MARK: - Mystery Box & Lucky Wheel

    public func openMysteryBox() {
        let cost = 9500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на Тайную посылку lvzh"
            return
        }
        balance -= cost
        mysteryOpenedCount += 1
        let item = catalog.randomElement()!
        let cond: LotCondition = [.good, .refurbished, .weakPart].randomElement()!
        let isNew = Bool.random()
        xp += 45
        inventory.insert(
            InventoryLot(
                item: item,
                buyPrice: cost,
                spentOnPrep: 0,
                condition: cond,
                isNewItem: isNew,
                deliveryInfo: currentDeliveryInfo()
            ),
            at: 0
        )
        refreshContracts()
        bannerMessage = "📦 Из тайной посылки выпал: \(item.title) (\(cond.rawValue))!"
    }

    public func spinLuckyWheel() {
        let cost = 2000
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на вращение колеса"
            return
        }
        balance -= cost
        spinsCount += 1
        let rewards: [(label: String, money: Int, xpGain: Int)] = [
            ("Джекпот lvzh_shop!", 12000, 60),
            ("Бонус на закупку", 5500, 30),
            ("Кэшбэк логистики", 3500, 20),
            ("Опыт мастера", 2500, 45),
            ("Удача перекупа", 7500, 35)
        ]
        let prize = rewards.randomElement()!
        balance += prize.money
        xp += prize.xpGain
        bannerMessage = "🎡 \(prize.label): +\(prize.money) грн и +\(prize.xpGain) XP!"
    }

    // MARK: - Business Empire

    private func setupDefaultBusiness() {
        businessBranches = [
            BusinessBranch(
                name: "Шоурум lvzh_shop #1",
                districtName: "Техно-квартал",
                level: 1,
                staffCount: 1,
                adLevel: 1,
                dailyIncome: 2800,
                pendingCash: 2800,
                isOpen: true
            ),
            BusinessBranch(
                name: "Авто-салон lvzh #2",
                districtName: "Авто-площадка",
                level: 1,
                staffCount: 0,
                adLevel: 0,
                dailyIncome: 4200,
                pendingCash: 0,
                isOpen: false
            ),
            BusinessBranch(
                name: "Чистый сервис lvzh #3",
                districtName: "Домашний район",
                level: 1,
                staffCount: 0,
                adLevel: 0,
                dailyIncome: 2500,
                pendingCash: 0,
                isOpen: false
            ),
            BusinessBranch(
                name: "VIP-галерея lvzh #4",
                districtName: "VIP-галерея",
                level: 1,
                staffCount: 0,
                adLevel: 0,
                dailyIncome: 5500,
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
        xp += 50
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
        businessBranches[idx].dailyIncome += 1800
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
        businessBranches[idx].dailyIncome += 1000
        xp += 25
        bannerMessage = "Нанят сотрудник в «\(businessBranches[idx].name)» (+1000/день)"
    }

    public func boostBranchAds(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 3500
        guard balance >= cost else {
            bannerMessage = "Нужно \(cost) грн на рекламу точки"
            return
        }
        balance -= cost
        businessBranches[idx].adLevel += 1
        businessBranches[idx].dailyIncome += 950
        xp += 25
        bannerMessage = "Реклама «\(businessBranches[idx].name)» запущена (+950/день)"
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
        xp += 30
        bannerMessage = "Собрана выручка с бизнеса: +\(total) грн!"
    }

    // MARK: - Contracts & Perks

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Совершить 2 покупки в lvzh_shop", rewardMoney: 3500, rewardXp: 40),
            ContractTask(title: "Забанить скамера по жалобе", rewardMoney: 4500, rewardXp: 50),
            ContractTask(title: "Заработать +25 000 грн чистого профита", rewardMoney: 6500, rewardXp: 75),
            ContractTask(title: "Открыть 1 тайную посылку lvzh", rewardMoney: 4000, rewardXp: 45),
            ContractTask(title: "Прокачать мастерскую до 2 уровня", rewardMoney: 4500, rewardXp: 50)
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
            case 4: if workshopLevel >= 2 { completeContract(at: i) }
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
        onlyRareDeals = false
        searchText = ""
        bannerMessage = "Фильтры сброшены"
    }

    public func switchDistrict(_ district: WorldDistrict) {
        selectedDistrict = district
        switch district {
        case .techHub: selectedCategory = .phones
        case .autoYard: selectedCategory = .cars
        case .homeDistrict: selectedCategory = .vacuums
        case .vipPlaza: selectedCategory = .tablets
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
        balance += 8000
        xp += 35
        bannerMessage = "Бонус от lvzh: +8 000 грн и +35 XP!"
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

    public func takeLoan(amount: Int = 15000) {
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

    // MARK: - World Refresh & Auctions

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
                let useScammer = !scamSellers.isEmpty && (Int.random(in: 1...100) <= 15)
                let seller = useScammer ? scamSellers.randomElement()! : fallbackClean.randomElement()!
                let isHot = Bool.random()
                let isRare = Int.random(in: 1...100) <= 22
                let factor = isHot ? Double.random(in: 0.77...0.88) : Double.random(in: 0.86...1.02)
                let newMult = isNew ? 1.09 : 1.0
                let ask = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor / 100) * 100)
                generated.append(MarketListing(
                    item: item,
                    askPrice: ask,
                    condition: cond,
                    isNewItem: isNew,
                    seller: seller,
                    storyDetail: "\(item.phoneStory) \(item.quickCheckNote)",
                    isHotDeal: isHot,
                    isRareEdition: isRare
                ))
            }
        }
        listings = generated

        auctionLots = catalog.shuffled().prefix(5).map { item in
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

    // MARK: - Rich Conversational Chats (Responds Naturally to ANY Message)

    public func openSellerChat(for listing: MarketListing) {
        if let existing = chats.first(where: {
            if case .buyingFromSeller(let id) = $0.kind { return id == listing.id && !$0.isClosed }
            return false
        }) {
            bannerMessage = "Чат с @\(existing.partnerName) уже открыт"
            return
        }

        let style: NegotiatorStyle = listing.seller.isScammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let floorFactor: Double = max(0.76, (style == .bargainHunter ? 0.85 : 0.90) - Double(perkTalk - 1) * 0.02)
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
            patience: (style == .hurrier) ? 3 : 5,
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
                        : "Здарова! \(listing.item.phoneStory) Прошу \(listing.askPrice) грн, дешевле \(floorPrice) грн не отдам. Пиши что думаешь, обсудим!",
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

    // MARK: - Workshop & Inventory Prep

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
        let useScammer = !scamBuyers.isEmpty && (Int.random(in: 1...100) <= 15)
        let buyer = useScammer ? scamBuyers.randomElement()! : (cleanBuyers.isEmpty ? buyerPool[0] : cleanBuyers.randomElement()!)
        let style: NegotiatorStyle = buyer.scammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let ceilingMult: Double = (style == .bargainHunter) ? 0.94 : 1.05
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
            patience: (style == .hurrier) ? 3 : 5,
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
            balance += 2000
            xp += 50
            reputation = min(5.0, (reputation + 0.1).rounded(toPlaces: 1))
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "🚨 Скамер @\(targetName) забанен в lvzh_shop! Награда +2 000 грн.", time: nowString()))
            bannerMessage = "Скамер @\(targetName) забанен! +2 000 грн и +50 XP"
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
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Чат уже закрыт, но я всегда на связи в lvzh_shop!", time: nowString()))
            return
        }

        let reply = intelligentConversationalReply(for: &chats[idx], message: trimmed)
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

    private func intelligentConversationalReply(for session: inout ChatSession, message: String) -> String {
        let lower = message.lowercased()
        let senderTag = googleAccount.isSignedIn ? googleAccount.fullName : "брат"

        // 1. Check if user typed a concrete price number
        let nums = lower.components(separatedBy: CharacterSet.decimalDigits.inverted).compactMap { Int($0) }.filter { $0 >= 1000 }
        if let n = nums.first {
            return evaluatePrice(&session, proposed: n)
        }

        // 2. Scammer reaction to safety/payment questions
        if session.isScammer && (lower.contains("предоплат") || lower.contains("оплат") || lower.contains("безопасн") || lower.contains("скам") || lower.contains("бан")) {
            session.mood = "Нервничает"
            return "Э, зачем проверки и предоплаты?! Кидай так, я же свой чел из lvzh_shop!"
        }

        // 3. Friendly / casual / "как дела пупсик" / jokes
        if lower.contains("пупсик") || lower.contains("как дела") || lower.contains("как ты") || lower.contains("дела") || lower.contains("жизнь") {
            session.mood = "На позитиве"
            switch session.style {
            case .friendlyPupsik:
                return "Ой, \(senderTag), дела просто пушка! Сижу в lvzh_shop, пью кофе. По \(session.title) держим \(session.currentOffer) грн — забираем?"
            case .bargainHunter:
                return "Дела по-деловому, \(senderTag)! Без лишней воды: \(session.title) за \(session.currentOffer) грн — берём или двигаем цену?"
            default:
                return "Всё ровно, пупсик! Движ в \(selectedDistrict.rawValue) кипит. По \(session.title) сейчас \(session.currentOffer) грн — что скажешь?"
            }
        }

        // 4. Greetings
        if lower.contains("привет") || lower.contains("здаров") || lower.contains("ку") || lower.contains("хай") || lower.contains("добр") {
            return "Привет, \(senderTag)! Рад пообщаться. Мы по поводу \(session.title) — сейчас цена \(session.currentOffer) грн. Какой у тебя план?"
        }

        // 5. Business / shop / Google / reputation questions
        if lower.contains("бизнес") || lower.contains("точк") || lower.contains("google") || lower.contains("гугл") || lower.contains("lvzh") {
            return "В мире lvzh_shop сейчас все качают свои точки и шоурумы! У тебя отличный темп, \(senderTag). А по \(session.title) фиксируем \(session.currentOffer) грн?"
        }

        // 6. Delivery / city / branch questions
        if lower.contains("достав") || lower.contains("город") || lower.contains("отделен") || lower.contains("почт") || lower.contains("отправ") {
            return "По доставке всё чётко: отправляем в \(selectedCity), \(selectedBranch). Упакуем надёжно! Цена \(session.currentOffer) грн устраивает?"
        }

        // 7. History / condition / battery / defects
        if lower.contains("истор") || lower.contains("состоян") || lower.contains("батаре") || lower.contains("экран") || lower.contains("дефект") || lower.contains("ремонт") {
            return "По \(session.title) всё прозрачно: категория «\(session.category.rawValue)», проверено перед сделкой. Текущий оффер \(session.currentOffer) грн — по рукам?"
        }

        // 8. Bargaining / discount requests
        if lower.contains("дорого") || lower.contains("скин") || lower.contains("дешев") || lower.contains("торг") || lower.contains("уступ") {
            let step = isBuying(session) ? -450 : 450
            session.currentOffer = max(1000, session.currentOffer + step)
            session.mood = "Уступает"
            return "Ладно, для тебя сделаю шаг навстречу — \(session.currentOffer) грн за \(session.title). Договорились?"
        }

        // 9. Confirmation / agreement
        if lower.contains("ок") || lower.contains("соглас") || lower.contains("беру") || lower.contains("забирай") || lower.contains("го") || lower.contains("давай") {
            return "Отлично, \(senderTag)! Фиксируем \(session.currentOffer) грн — жми кнопку «Сделка» вверху чата!"
        }

        // 10. Context-aware intelligent echo for ANY arbitrary sentence or question
        let isQuestion = message.contains("?")
        if isQuestion {
            return "Хороший вопрос про «\(message)»! Скажу прямо: в lvzh_shop всё решается честно. По \(session.title) сейчас \(session.currentOffer) грн — устраивает такой расклад?"
        } else {
            return "Услышал тебя насчёт «\(message)», \(senderTag)! 👍 По нашей теме с \(session.title) сейчас стоит \(session.currentOffer) грн — жмём по рукам или предложишь свою цифру?"
        }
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
                        ? "Хаха, я тебя заскамил! В посылке битый хлам. Можешь кинуть жалобу!"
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

    // MARK: - Persistence

    private func saveState() {
        let snapshot = SaveSnapshot(
            googleAccount: googleAccount,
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
            spinsCount: spinsCount,
            mysteryOpenedCount: mysteryOpenedCount,
            workshopLevel: workshopLevel,
            perkEye: perkEye,
            perkTalk: perkTalk,
            perkRadar: perkRadar,
            xp: xp,
            reputation: reputation,
            worldDay: worldDay,
            bonusClaimed: bonusClaimed,
            googleBonusClaimed: googleBonusClaimed,
            aggressiveBargain: aggressiveBargain,
            hapticsEnabled: hapticsEnabled,
            animationsEnabled: animationsEnabled,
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
        googleAccount = snap.googleAccount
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
        spinsCount = snap.spinsCount
        mysteryOpenedCount = snap.mysteryOpenedCount
        workshopLevel = snap.workshopLevel
        perkEye = snap.perkEye
        perkTalk = snap.perkTalk
        perkRadar = snap.perkRadar
        xp = snap.xp
        reputation = snap.reputation
        worldDay = snap.worldDay
        bonusClaimed = snap.bonusClaimed
        googleBonusClaimed = snap.googleBonusClaimed
        aggressiveBargain = snap.aggressiveBargain
        hapticsEnabled = snap.hapticsEnabled
        animationsEnabled = snap.animationsEnabled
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
        balance = 65000
        safeVault = 0
        debtAmount = 0
        totalProfit = 0
        bestDealProfit = 0
        purchasesCount = 0
        spinsCount = 0
        mysteryOpenedCount = 0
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

// MARK: - Root Content View

public struct ContentView: View {
    @StateObject private var vm = LvzhShopViewModel()
    @State private var showGoogleSheet: Bool = false

    public init() {}

    public var body: some View {
        let palette = ThemePalette(mode: vm.themeMode, preset: vm.accentPreset, design: vm.designMode)

        ZStack(alignment: .bottom) {
            TabView {
                MarketTabView(vm: vm, palette: palette, showGoogleSheet: $showGoogleSheet)
                    .tabItem { Label("Покупки", systemImage: "bag.fill") }

                StockTabView(vm: vm, palette: palette)
                    .tabItem { Label("Склад", systemImage: "wrench.and.screwdriver.fill") }

                ChatsTabView(vm: vm, palette: palette)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                BusinessAndLeadersTabView(vm: vm, palette: palette)
                    .tabItem { Label("Бизнес и топ", systemImage: "building.2.fill") }

                SettingsTabView(vm: vm, palette: palette, showGoogleSheet: $showGoogleSheet)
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
                        withAnimation(.spring()) { vm.bannerMessage = nil }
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
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showGoogleSheet) {
            GoogleAccountSheetView(vm: vm, palette: palette)
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
    }
}

// MARK: - Google Account Sheet

struct GoogleAccountSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var customName: String = ""
    @State private var customEmail: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.fromHex(vm.googleAccount.badgeColorHex))
                                .frame(width: 52, height: 52)
                            Text(vm.googleAccount.avatarInitials)
                                .font(.headline.weight(.black))
                                .foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(vm.googleAccount.fullName)
                                .font(.headline.weight(.black))
                                .foregroundColor(palette.textPrimary)
                            Text(vm.googleAccount.email)
                                .font(.caption)
                                .foregroundColor(palette.textSecondary)
                            Text(vm.googleAccount.isSignedIn ? "Google Cloud синхронизирован ✓" : "Гостевой режим")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(vm.googleAccount.isSignedIn ? .green : palette.accent)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(palette.card)
                    .cornerRadius(16)

                    Text("Быстрый вход через Google аккаунт")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(palette.textPrimary)

                    ForEach(vm.presetGoogleAccounts, id: \.email) { acc in
                        Button {
                            withAnimation(.spring()) {
                                vm.signInWithGoogle(name: acc.name, email: acc.email, initials: acc.initials, colorHex: acc.color)
                            }
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(Color.fromHex(acc.color))
                                    .frame(width: 38, height: 38)
                                    .overlay(Text(acc.initials).font(.caption.weight(.black)).foregroundColor(.white))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(acc.name)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(palette.textPrimary)
                                    Text(acc.email)
                                        .font(.caption)
                                        .foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundColor(palette.accent)
                            }
                            .padding(12)
                            .background(palette.card)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.border, lineWidth: 1.5))
                            .cornerRadius(14)
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Или введи свой Gmail")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(palette.textPrimary)

                        TextField("Твоё имя / ник", text: $customName)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.bg)
                            .cornerRadius(10)

                        TextField("example@gmail.com", text: $customEmail)
                            .foregroundColor(palette.textPrimary)
                            .padding(10)
                            .background(palette.bg)
                            .cornerRadius(10)

                        Button {
                            let name = customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Игрок lvzh_shop" : customName
                            let mail = customEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "player.lvzh@gmail.com" : customEmail
                            let initLetters = String(name.prefix(2)).uppercased()
                            withAnimation(.spring()) {
                                vm.signInWithGoogle(name: name, email: mail, initials: initLetters, colorHex: "indigo")
                            }
                            dismiss()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "globe")
                                Text("Войти с Google (+10 000 грн)")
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
                    .background(palette.card)
                    .cornerRadius(16)

                    if vm.googleAccount.isSignedIn {
                        Button(role: .destructive) {
                            vm.signOutGoogle()
                            dismiss()
                        } label: {
                            Text("Выйти из Google аккаунта")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(palette.card)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(14)
            }
            .background(palette.bg)
            .navigationTitle("Google Аккаунт")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
            }
        }
    }
}

// MARK: - Market Tab

struct MarketTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool

    @State private var selectedListing: MarketListing? = nil
    @State private var showFilterSheet: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Button {
                            showGoogleSheet = true
                        } label: {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(Color.fromHex(vm.googleAccount.badgeColorHex))
                                    .frame(width: 24, height: 24)
                                    .overlay(Text(vm.googleAccount.avatarInitials).font(.system(size: 10, weight: .black)).foregroundColor(.white))
                                Text(vm.googleAccount.isSignedIn ? "Google ✓" : "Войти")
                                    .font(.caption2.weight(.black))
                                    .foregroundColor(.white)
                                    .fixedSize()
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.16))
                            .cornerRadius(12)
                        }

                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 5) {
                                Text("lvzh_shop")
                                    .font(.subheadline.weight(.black))
                                    .foregroundColor(palette.mint)
                                    .fixedSize()
                                Text("Д.\(vm.worldDay)")
                                    .font(.caption2.weight(.black))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(palette.gold)
                                    .foregroundColor(.black)
                                    .cornerRadius(5)
                                    .fixedSize()
                            }
                            Text("Ур.\(vm.level) • Покупок: \(vm.purchasesCount)")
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
                            withAnimation(.spring()) { vm.refreshWorld() }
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

                // Category Selector
                VStack(alignment: .leading, spacing: 6) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(BuyCategory.allCases, id: \.self) { cat in
                                let active = (vm.selectedCategory == cat)
                                Button {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                                        vm.selectedCategory = cat
                                    }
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

                // Quick Filters & Fun Actions Bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button {
                            withAnimation(.spring()) { vm.openMysteryBox() }
                        } label: {
                            Text("📦 Посылка (9500)")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(palette.gold)
                                .foregroundColor(.black)
                                .cornerRadius(14)
                        }

                        Button {
                            withAnimation(.spring()) { vm.spinLuckyWheel() }
                        } label: {
                            Text("🎡 Колесо (2000)")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(palette.mint)
                                .foregroundColor(.black)
                                .cornerRadius(14)
                        }

                        Button {
                            showFilterSheet = true
                        } label: {
                            Text("Цена / Б/у / Новый")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(palette.card)
                                .foregroundColor(palette.textPrimary)
                                .cornerRadius(14)
                        }

                        Button {
                            vm.onlyProfitable.toggle()
                        } label: {
                            Text(vm.onlyProfitable ? "Профит ✓" : "Выгодные")
                                .font(.caption2.weight(.black))
                                .fixedSize()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(vm.onlyProfitable ? palette.accent : palette.card)
                                .foregroundColor(vm.onlyProfitable ? .white : palette.textPrimary)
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

                // Product Feed
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(vm.filteredListings) { listing in
                            Button {
                                selectedListing = listing
                            } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    StudioProductArtworkView(
                                        item: listing.item,
                                        condition: listing.condition,
                                        isNewItem: listing.isNewItem,
                                        palette: palette,
                                        animatedPulse: vm.animationsEnabled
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
                                            if listing.isRareEdition {
                                                Text("РЕДКИЙ")
                                                    .font(.system(size: 8, weight: .black))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(palette.accent)
                                                    .foregroundColor(.white)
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

                    Toggle("Только редкие издания", isOn: $vm.onlyRareDeals)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(palette.textPrimary)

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
                        Button("До 25 000") {
                            vm.minPriceFilterText = ""
                            vm.maxPriceFilterText = "25000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("25 000 – 60 000") {
                            vm.minPriceFilterText = "25000"
                            vm.maxPriceFilterText = "60000"
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(palette.card)
                        .cornerRadius(10)

                        Button("От 60 000") {
                            vm.minPriceFilterText = "60000"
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
                        StudioProductArtworkView(
                            item: current.item,
                            condition: current.condition,
                            isNewItem: current.isNewItem,
                            palette: palette,
                            width: 118,
                            height: 136,
                            zoomed: zoomPhoto,
                            animatedPulse: vm.animationsEnabled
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
                                withAnimation(.spring()) { zoomPhoto.toggle() }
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

// MARK: - Stock Tab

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
                        Text("На складе пока пусто. Выбери товар во вкладке «Покупки» или открой Тайную посылку.")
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
                StudioProductArtworkView(
                    item: lot.item,
                    condition: lot.condition,
                    isNewItem: lot.isNewItem,
                    palette: palette,
                    width: 82,
                    height: 94,
                    animatedPulse: vm.animationsEnabled
                )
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

// MARK: - Chats Tab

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
                            Text("Оффер: \(chat.currentOffer) грн • \(chat.mood) • Ходов: \(max(0, chat.patience))/5").font(.caption).foregroundColor(palette.accent)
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
                                ("Сделаешь скидку?", { vm.sendMessage(in: chatId, text: "Сделаешь хорошую скидку?") }),
                                ("Как доставка?", { vm.sendMessage(in: chatId, text: "Как с доставкой в отделение?") })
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

// MARK: - Business & Leaders Tab

struct BusinessAndLeadersTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Own Business Empire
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
                                Text("\(branch.districtName) • Команда: \(branch.staffCount) • Реклама ур.\(branch.adLevel) • Касса: \(branch.pendingCash) грн")
                                    .font(.caption2).foregroundColor(palette.textSecondary)

                                if branch.isOpen {
                                    HStack(spacing: 6) {
                                        Button { vm.upgradeBusinessBranch(branch.id) } label: {
                                            Text("Апгрейд (\(branch.level * 8000))")
                                                .font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 7)
                                                .background(palette.accent).foregroundColor(.white).cornerRadius(8)
                                        }
                                        Button { vm.hireBranchStaff(branch.id) } label: {
                                            Text("Команда (4000)")
                                                .font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 7)
                                                .background(palette.mint).foregroundColor(.black).cornerRadius(8)
                                        }
                                        Button { vm.boostBranchAds(branch.id) } label: {
                                            Text("Реклама (3500)")
                                                .font(.caption2.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 7)
                                                .background(palette.gold).foregroundColor(.black).cornerRadius(8)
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

                    // Dynamic Leaderboard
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

                    // Safe, Loans & Skills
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
                                    Text("Займ +15 000").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(10)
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

                    // Auction & Contracts
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Аукцион и контракты").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        ForEach(vm.auctionLots.filter { !$0.isClaimed }) { lot in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lot.item.title).font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text("Ставка: \(lot.currentBid) грн • Блиц: \(lot.buyNowPrice) грн").font(.caption2).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                Button("Блиц") { vm.placeAuctionBid(lot.id, amount: lot.buyNowPrice) }
                                    .font(.caption2.weight(.black)).padding(.horizontal, 10).padding(.vertical, 7).background(palette.accent).foregroundColor(.white).cornerRadius(8)
                            }
                            .padding(8).background(palette.bg).cornerRadius(10)
                        }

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

// MARK: - Settings Tab

struct SettingsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Google Account Card
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Аккаунт Google").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color.fromHex(vm.googleAccount.badgeColorHex))
                                .frame(width: 44, height: 44)
                                .overlay(Text(vm.googleAccount.avatarInitials).font(.subheadline.weight(.black)).foregroundColor(.white))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(vm.googleAccount.fullName).font(.subheadline.weight(.bold)).foregroundColor(palette.textPrimary)
                                Text(vm.googleAccount.email).font(.caption).foregroundColor(palette.textSecondary)
                            }
                            Spacer()
                            Button(vm.googleAccount.isSignedIn ? "Сменить" : "Войти") {
                                showGoogleSheet = true
                            }
                            .font(.caption.weight(.black))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(palette.accent)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    // Design & Animations
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Дизайн и анимации").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)

                        Picker("Режим дизайна", selection: $vm.designMode) {
                            ForEach(DesignStyleMode.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)

                        Picker("Тема", selection: $vm.themeMode) {
                            ForEach(AppThemeMode.allCases, id: \.self) { m in Text(m.rawValue).tag(m) }
                        }.pickerStyle(.segmented)

                        Picker("Акцент", selection: $vm.accentPreset) {
                            ForEach(CartoonAccentPreset.allCases, id: \.self) { p in Text(p.rawValue).tag(p) }
                        }.pickerStyle(.segmented)

                        Toggle("Живые анимации карточек и бликов", isOn: $vm.animationsEnabled)
                            .font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)

                        Toggle("Агрессивный торг (крупный шаг)", isOn: $vm.aggressiveBargain)
                            .font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)

                        Toggle("Виброотклик", isOn: $vm.hapticsEnabled)
                            .font(.caption.weight(.bold)).foregroundColor(palette.textPrimary)

                        if !vm.bonusClaimed {
                            Button { vm.claimLvzhDrop() } label: {
                                Text("Забрать бонус от lvzh (+8 000 грн)").font(.caption.weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(14).background(palette.card).cornerRadius(16)

                    // District & Delivery
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Район и адрес доставки").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Picker("Район мира", selection: $vm.selectedDistrict) {
                            ForEach(WorldDistrict.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)
                        Text("\(vm.selectedCity), \(vm.selectedStreet)").font(.caption).foregroundColor(palette.textSecondary)
                        Text(vm.selectedBranch).font(.caption.weight(.bold)).foregroundColor(palette.accent)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    // Save & Stats
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Сохранение и статистика").font(.headline.weight(.bold)).foregroundColor(palette.textPrimary)
                        Text("Автосохранение включено • Забанено скамеров: \(vm.bannedNicknames.count)").font(.caption).foregroundColor(palette.mint)
                        Text("Капитал: \(vm.netWorth) грн • Покупок: \(vm.purchasesCount) • Профит: \(vm.totalProfit >= 0 ? "+\(vm.totalProfit)" : "\(vm.totalProfit)") грн").font(.caption).foregroundColor(palette.textSecondary)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    // Credits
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

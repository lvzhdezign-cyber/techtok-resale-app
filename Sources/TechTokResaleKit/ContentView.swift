import SwiftUI
import AVFoundation
import AuthenticationServices

// MARK: - Helpers

private func formatGrn(_ value: Int) -> String {
    let absVal = abs(value)
    let sign = value < 0 ? "-" : ""
    if absVal >= 1_000_000 {
        let millions = Double(absVal) / 1_000_000.0
        return "\(sign)\(String(format: "%.1f", millions)) млн грн"
    }
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.groupingSeparator = " "
    let formatted = formatter.string(from: NSNumber(value: absVal)) ?? "\(absVal)"
    return "\(sign)\(formatted) грн"
}

private func hideKeyboard() {
    #if canImport(UIKit)
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
}

private func evaluateSimpleMathIfAny(_ text: String) -> String? {
    let cleaned = text.lowercased()
        .replacingOccurrences(of: "сколько будет", with: "")
        .replacingOccurrences(of: "посчитай", with: "")
        .replacingOccurrences(of: "×", with: "*")
        .replacingOccurrences(of: "х", with: "*")
        .replacingOccurrences(of: ":", with: "/")
        .replacingOccurrences(of: ",", with: ".")
        .trimmingCharacters(in: .whitespacesAndNewlines)

    let parts = cleaned.split(separator: " ")
    if parts.count == 3, let a = Double(parts[0]), let b = Double(parts[2]) {
        let op = String(parts[1])
        switch op {
        case "+": return "\(a + b)".replacingOccurrences(of: ".0", with: "")
        case "-": return "\(a - b)".replacingOccurrences(of: ".0", with: "")
        case "*": return "\(a * b)".replacingOccurrences(of: ".0", with: "")
        case "/":
            if b != 0 {
                return String(format: "%.2f", a / b)
            }
        default: break
        }
    }
    return nil
}

private func generateSmartReply(
    for question: String,
    contextTitle: String,
    offer: Int,
    city: String,
    branch: String,
    isScammer: Bool,
    isAiAssistant: Bool,
    playerName: String
) -> String {
    let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
    let low = trimmed.lowercased()

    if let mathAns = evaluateSimpleMathIfAny(trimmed) {
        if isAiAssistant {
            return "Будет \(mathAns). Нужен расчёт для покупки, ремонта или продажи в lvzh_shop?"
        } else {
            return "Посчитал — \(mathAns). По «\(contextTitle)» сейчас держим цену \(formatGrn(offer))."
        }
    }

    if isScammer && !isAiAssistant {
        if low.contains("кто") || low.contains("ты") {
            return "Некогда болтать, «\(contextTitle)» забирают за \(formatGrn(offer)). Кидай быстрее, пока не ушло."
        }
        return "Давай без лишних слов: \(formatGrn(offer)) прямо сейчас — и оформляем «\(contextTitle)»."
    }

    if isAiAssistant {
        if low.contains("создател") || low.contains("кто сделал") || low.contains("автор") || low.contains("максим") {
            return "Над lvzh_shop работали @\(playerName) и Максим. Можешь задать мне любой вопрос — про игру, технику, идею или любую тему."
        }
        if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("йо") {
            return "Привет! Я lvzh_AI. Подскажу по ценам, ремонту, бизнесу в игре или отвечу на любой обычный вопрос."
        }
        if low.contains("шут") || low.contains("прикол") || low.contains("анекдот") {
            return "Заходит перекуп в магазин, видит скидку 300 грн и по привычке говорит: «Дорого, давай за полцены и с доставкой до двери»."
        }
        if low.contains("как играт") || low.contains("совет") || low.contains("стратег") || low.contains("бизнес") {
            return "Простой план: бери лоты с хорошей разницей к рынку, подтяни состояние на складе, продавай в чате или через быстрый сбыт и открывай точки бизнеса."
        }
        if low.contains("небо") {
            return "Небо голубое, потому что солнечный свет рассеивается в атмосфере — синие лучи рассеиваются сильнее остальных."
        }
        if low.contains("ты кто") || low.contains("кто ты") {
            return "Я твой помощник lvzh_AI внутри приложения. Помогаю разобраться в механиках, ценах и отвечаю на разные вопросы."
        }
        return "Понял тебя! Уточни, что именно интересует по «\(trimmed)» — подскажу коротко и по делу."
    }

    if low.contains("ты кто") || low.contains("кто ты") {
        return "Я по «\(contextTitle)» на связи. Сейчас ориентир по цене — \(formatGrn(offer)). Торгуемся или берёшь?"
    }
    if low.contains("как дела") || low.contains("как сам") || low.contains("чо как") || low.contains("чё как") {
        return "Всё отлично, занимаюсь «\(contextTitle)». По цене сейчас \(formatGrn(offer)) — как тебе вариант?"
    }
    if low.contains("нет") || low.contains("неа") || low.contains("не хочу") || low.contains("дорого") {
        let lowerOffer = max(800, Int(Double(offer) * 0.92 / 100) * 100)
        return "Понял, давай тогда попробуем \(formatGrn(lowerOffer)) за «\(contextTitle)». Так устроит?"
    }
    if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("цена") || low.contains("сколько") {
        let nextOffer = max(800, Int(Double(offer) * 0.94 / 100) * 100)
        return "Могу скинуть до \(formatGrn(nextOffer)) за «\(contextTitle)». Подходит?"
    }
    if low.contains("состоян") || low.contains("батаре") || low.contains("экран") || low.contains("дефект") || low.contains("работает") {
        return "По «\(contextTitle)» всё как в описании: рабочий узел, можно довести до идеала на складе."
    }
    if low.contains("достав") || low.contains("город") || low.contains("отправ") || low.contains("почт") {
        return "Оформим доставку в \(city) через \(branch). Без проблем."
    }
    if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("добрый") {
        return "Привет! Обсуждаем «\(contextTitle)» за \(formatGrn(offer)). Какие вопросы есть?"
    }
    if low.contains("да") || low.contains("ок") || low.contains("окей") || low.contains("договорились") || low.contains("беру") {
        return "Супер! Фиксируем \(formatGrn(offer)) за «\(contextTitle)» и жмём сделку."
    }

    return "Понял! Если хочешь поторговаться или уточнить детали по «\(contextTitle)» (\(formatGrn(offer))) — напиши, решим."
}

// MARK: - Button Pointer Bot Guide

public enum ButtonPointerDirection: String, Sendable {
    case upLeft, upRight, downLeft, downRight, center
}

public struct ButtonGuideTip: Identifiable, Sendable {
    public let id: String
    public let buttonName: String
    public let explanation: String
    public let direction: ButtonPointerDirection
    public let xFraction: CGFloat
    public let yFraction: CGFloat
}

struct ButtonPointerBotOverlay: View {
    let tip: ButtonGuideTip
    let palette: ThemePalette
    let onNext: () -> Void
    let onClose: () -> Void

    @State private var pulse: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let targetX = max(44, min(w - 44, w * tip.xFraction))
            let targetY = max(64, min(h - 140, h * tip.yFraction))

            let placeCardBelow = targetY < h * 0.48
            let cardY = placeCardBelow
                ? min(h - 195, targetY + 88)
                : max(110, targetY - 165)

            ZStack {
                Color.black.opacity(0.32)
                    .ignoresSafeArea()
                    .onTapGesture { onNext() }

                // Точка наводки и палец бота на кнопку
                ZStack {
                    Circle()
                        .stroke(palette.gold, lineWidth: 3)
                        .frame(width: pulse ? 54 : 36, height: pulse ? 54 : 36)
                        .opacity(pulse ? 0.25 : 0.95)

                    Circle()
                        .fill(palette.gold.opacity(0.28))
                        .frame(width: 34, height: 34)

                    Image(systemName: fingerIcon(for: tip.direction))
                        .font(.system(size: 30, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [palette.gold, Color.white],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .black.opacity(0.65), radius: 4, x: 0, y: 2)
                        .offset(fingerOffset(for: tip.direction, pulse: pulse))
                }
                .position(x: targetX, y: targetY)
                .allowsHitTesting(false)

                // Карточка бота с объяснением кнопки
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [palette.mint, palette.accent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 40, height: 40)
                            Image(systemName: "sparkles")
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(.black)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("БОТ-ПОДСКАЗКА • КНОПКА")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundColor(palette.mint)
                            Text(tip.buttonName)
                                .font(.system(.subheadline, design: .rounded).weight(.black))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }

                        Spacer()

                        Button {
                            onClose()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.75))
                        }
                    }

                    Text(tip.explanation)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundColor(.white.opacity(0.95))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        Button {
                            onClose()
                        } label: {
                            Text("Выключить")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(Color.white.opacity(0.16))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }

                        Spacer()

                        Button {
                            onNext()
                        } label: {
                            HStack(spacing: 6) {
                                Text("Следующая кнопка")
                                Image(systemName: "arrow.right.circle.fill")
                            }
                            .font(.system(.caption, design: .rounded).weight(.black))
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(palette.gold)
                            .foregroundColor(.black)
                            .cornerRadius(10)
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: min(w - 28, 360))
                .background(
                    LinearGradient(
                        colors: [palette.headerTop, palette.headerBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(palette.mint.opacity(0.85), lineWidth: 2)
                )
                .cornerRadius(18)
                .shadow(color: .black.opacity(0.45), radius: 12, x: 0, y: 6)
                .position(x: w * 0.5, y: cardY)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
        .transaction { $0.animation = nil }
    }

    private func fingerIcon(for dir: ButtonPointerDirection) -> String {
        switch dir {
        case .upLeft, .upRight: return "hand.point.up.fill"
        case .downLeft, .downRight: return "hand.point.down.fill"
        case .center: return "hand.point.up.left.fill"
        }
    }

    private func fingerOffset(for dir: ButtonPointerDirection, pulse: Bool) -> CGSize {
        let delta: CGFloat = pulse ? -6 : 4
        switch dir {
        case .upLeft: return CGSize(width: -6, height: 18 + delta)
        case .upRight: return CGSize(width: 6, height: 18 + delta)
        case .downLeft: return CGSize(width: -6, height: -18 - delta)
        case .downRight: return CGSize(width: 6, height: -18 - delta)
        case .center: return CGSize(width: 10, height: 16 + delta)
        }
    }
}

// MARK: - Background Stripes & Vibrant Visuals

struct BackgroundStripesView: View {
    let palette: ThemePalette

    var body: some View {
        GeometryReader { geo in
            ZStack {
                palette.bg.ignoresSafeArea()

                ForEach(0..<6, id: \.self) { idx in
                    let offsetShift = CGFloat(idx - 2) * 110
                    let stripeColor: Color = {
                        switch idx % 3 {
                        case 0: return palette.accent.opacity(palette.isDark ? 0.14 : 0.11)
                        case 1: return palette.mint.opacity(palette.isDark ? 0.11 : 0.12)
                        default: return palette.gold.opacity(palette.isDark ? 0.10 : 0.11)
                        }
                    }()

                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(stripeColor)
                        .frame(width: geo.size.width * 1.4, height: 42)
                        .rotationEffect(.degrees(-22))
                        .offset(x: 0, y: offsetShift)
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

struct GlareHighlightOverlay: View {
    var cornerRadius: CGFloat = 16
    var tint: Color = .white
    var intensity: Double = 0.22

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: tint.opacity(0.0), location: 0.0),
                .init(color: tint.opacity(intensity), location: 0.22),
                .init(color: tint.opacity(0.03), location: 0.50),
                .init(color: tint.opacity(intensity * 0.72), location: 0.76),
                .init(color: tint.opacity(0.0), location: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

// MARK: - Proper Neural Emblem & App Icon

struct NeuralNetworkEmblemView: View {
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.22))
                        .frame(width: 22, height: 22)
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.black)
                }
                Text("AI")
                    .font(.system(.caption, design: .rounded).weight(.black))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                LinearGradient(
                    colors: [palette.mint, palette.gold],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(.black)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1.2)
            )
        }
        .transaction { $0.animation = nil }
    }
}

struct GameAppIconView: View {
    let palette: ThemePalette
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [palette.accent, Color(red: 0.98, green: 0.34, blue: 0.66), palette.gold, palette.mint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                        .stroke(Color.white.opacity(0.8), lineWidth: 2)
                )

            VStack(spacing: 1) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: size * 0.32, weight: .black))
                    .foregroundColor(.white)
                Text("LVZH")
                    .font(.system(size: max(8, size * 0.20), weight: .black, design: .rounded))
                    .foregroundColor(.black)
                    .padding(.horizontal, 4)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(4)
            }

            GlareHighlightOverlay(cornerRadius: size * 0.28, tint: .white, intensity: 0.24)
                .frame(width: size, height: size)
        }
        .transaction { $0.animation = nil }
    }
}

struct CartoonTermLabel: View {
    let term: String
    let meaning: String
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(term)
                .font(.system(.subheadline, design: .rounded).weight(.black))
                .foregroundColor(palette.textPrimary)
            Text(meaning)
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundColor(palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Enums & Bright Theme

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Яркий неон"
    var hint: String { "Светлый день или яркий вечерний неон" }
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неоновый взрыв"
    case cyberCrimson = "Рубиновый бум"
    case aquaSurge = "Бирюзовый неон"
    case mangoSplash = "Манго-поп"
    case limePulse = "Лайм-драйв"
    var hint: String { "Яркий цвет кнопок и акцентов" }
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Яркий поп"
    case neonCyber = "Неон-аркада"
    case cleanGlass = "Мягкий поп"
    var hint: String { "Стиль карточек в игре" }
}

public enum PriceTagTheme: String, CaseIterable, Codable, Sendable {
    case emerald = "Изумруд", gold = "Золото", violet = "Неон", ruby = "Рубин"
    case sky = "Небо", lime = "Лайм", coral = "Коралл", sunset = "Закат"

    var bg: Color {
        switch self {
        case .emerald: return Color(red: 0.06, green: 0.78, blue: 0.48)
        case .gold: return Color(red: 1.00, green: 0.80, blue: 0.14)
        case .violet: return Color(red: 0.62, green: 0.28, blue: 1.00)
        case .ruby: return Color(red: 0.98, green: 0.22, blue: 0.40)
        case .sky: return Color(red: 0.14, green: 0.66, blue: 1.00)
        case .lime: return Color(red: 0.54, green: 0.92, blue: 0.20)
        case .coral: return Color(red: 1.00, green: 0.46, blue: 0.30)
        case .sunset: return Color(red: 1.00, green: 0.36, blue: 0.68)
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
    case megaGlare = "GLARE PRO"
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
        case .phones: return "Смартфоны — быстрая перепродажа"
        case .computers: return "Ноутбуки и ПК — крупный чек"
        case .consoles: return "Консоли и геймпады — стабильный спрос"
        case .cars: return "Машины — крупные сделки"
        case .vacuums: return "Пылесосы и роботы — техника для дома"
        case .tablets: return "Планшеты — экраны и работа"
        case .audio: return "Наушники, колонки и камеры"
        case .wearables: return "Часы, браслеты и дроны"
        }
    }
}

public enum ItemConditionState: String, CaseIterable, Codable, Sendable {
    case all = "Все", used = "Б/у", newItem = "Новый"
}

public enum FeedSortMode: String, CaseIterable, Codable, Sendable {
    case smart = "По выгоде", priceLow = "Дешевле", priceHigh = "Дороже"
}

public enum MarketEvent: String, CaseIterable, Codable, Sendable {
    case phoneRush = "Спрос на телефоны (+10%)"
    case pcBoom = "Спрос на компы и консоли (+9%)"
    case autoWave = "Спрос на машины (+8%)"
    case cleanSeason = "Спрос на пылесосы (+9%)"
    case tabletTrend = "Спрос на планшеты (+8%)"
    case gadgetMania = "Спрос на аудио и гаджеты (+9%)"
    case calmWorld = "Ровный день на рынке"

    var simpleExplain: String {
        switch self {
        case .phoneRush: return "Телефоны оцениваются чуть выше обычного"
        case .pcBoom: return "Компьютеры и приставки берут охотнее"
        case .autoWave: return "На авто спрос повышенный"
        case .cleanSeason: return "Пылесосы и роботы продаются бодрее"
        case .tabletTrend: return "Планшеты в хорошем спросе"
        case .gadgetMania: return "Аудио, часы и дроны популярны"
        case .calmWorld: return "Обычные рыночные цены"
        }
    }
}

public enum VisualArtworkKind: String, Codable, Sendable {
    case phonePro, laptopPro, consolePad, sportCar, vacuumJet, tabletPro, audioGear, watchDrone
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
            self.accent = Color(red: 0.02, green: 0.78, blue: 0.64)
            self.mint = Color(red: 0.30, green: 1.00, blue: 0.85)
            self.gold = Color(red: 1.00, green: 0.82, blue: 0.18)
        case .goldRush:
            self.accent = Color(red: 1.00, green: 0.56, blue: 0.08)
            self.mint = Color(red: 1.00, green: 0.88, blue: 0.32)
            self.gold = Color(red: 0.25, green: 0.96, blue: 0.80)
        case .neonViolet:
            self.accent = Color(red: 0.64, green: 0.30, blue: 1.00)
            self.mint = Color(red: 0.40, green: 0.98, blue: 0.94)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.24)
        case .cyberCrimson:
            self.accent = Color(red: 0.98, green: 0.20, blue: 0.42)
            self.mint = Color(red: 0.32, green: 0.98, blue: 0.88)
            self.gold = Color(red: 1.00, green: 0.82, blue: 0.22)
        case .aquaSurge:
            self.accent = Color(red: 0.06, green: 0.68, blue: 1.00)
            self.mint = Color(red: 0.42, green: 0.98, blue: 1.00)
            self.gold = Color(red: 1.00, green: 0.82, blue: 0.26)
        case .mangoSplash:
            self.accent = Color(red: 1.00, green: 0.44, blue: 0.18)
            self.mint = Color(red: 1.00, green: 0.86, blue: 0.28)
            self.gold = Color(red: 1.00, green: 0.30, blue: 0.70)
        case .limePulse:
            self.accent = Color(red: 0.32, green: 0.84, blue: 0.20)
            self.mint = Color(red: 0.70, green: 1.00, blue: 0.30)
            self.gold = Color(red: 1.00, green: 0.86, blue: 0.20)
        }

        if mode == .dark {
            self.bg = Color(red: 0.08, green: 0.10, blue: 0.18)
            self.card = Color(red: 0.15, green: 0.18, blue: 0.29)
            self.elevatedCard = Color(red: 0.21, green: 0.25, blue: 0.38)
            self.headerTop = Color(red: 0.09, green: 0.15, blue: 0.28)
            self.headerBottom = Color(red: 0.06, green: 0.56, blue: 0.66)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.80, green: 0.85, blue: 0.94)
            self.border = Color.white.opacity(0.25)
        } else {
            self.bg = Color(red: 0.95, green: 0.97, blue: 1.00)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.98, green: 0.99, blue: 1.00)
            self.headerTop = Color(red: 0.09, green: 0.24, blue: 0.44)
            self.headerBottom = Color(red: 0.05, green: 0.62, blue: 0.72)
            self.textPrimary = Color(red: 0.07, green: 0.10, blue: 0.18)
            self.textSecondary = Color(red: 0.34, green: 0.40, blue: 0.50)
            self.border = Color(red: 0.08, green: 0.12, blue: 0.20).opacity(0.16)
        }
    }
}

public enum LotCondition: String, CaseIterable, Codable, Sendable {
    case broken = "Битый / Ремонт"
    case weakPart = "Слабая батарея"
    case dirtyBug = "Нужна чистка"
    case good = "Хорошее"
    case refurbished = "Восстановлен"

    // Реалистичная стоимость ремонта в гривнах
    public var baseRepairCost: Int {
        switch self {
        case .broken: return 3200
        case .weakPart: return 1400
        case .dirtyBug: return 700
        case .good, .refurbished: return 0
        }
    }

    // Реалистичный коэффициент цены к рынку
    public var priceMultiplier: Double {
        switch self {
        case .broken: return 0.62
        case .weakPart: return 0.80
        case .dirtyBug: return 0.86
        case .good: return 0.96
        case .refurbished: return 1.06
        }
    }

    var badgeColor: Color {
        switch self {
        case .broken: return Color(red: 0.98, green: 0.26, blue: 0.34)
        case .weakPart: return Color(red: 1.00, green: 0.58, blue: 0.12)
        case .dirtyBug: return Color(red: 0.68, green: 0.36, blue: 1.00)
        case .good: return Color(red: 0.16, green: 0.64, blue: 1.00)
        case .refurbished: return Color(red: 0.08, green: 0.80, blue: 0.52)
        }
    }

    var plainExplanation: String {
        switch self {
        case .broken: return "Требует ремонта — можно починить на складе"
        case .weakPart: return "Слабый аккумулятор — замена поднимет цену"
        case .dirtyBug: return "Запылился или сбоит — быстрая чистка"
        case .good: return "Рабочий товар в хорошем состоянии"
        case .refurbished: return "Проверен и восстановлен — высокая оценка"
        }
    }
}

public enum NegotiatorStyle: String, CaseIterable, Codable, Sendable {
    case bargainHunter = "Любит поторговаться"
    case friendlyPupsik = "Дружелюбный"
    case pickyBuyer = "Внимательный"
    case hurrier = "Спешит"
    case collector = "Ценитель"
    case scammer = "Подозрительный"
}

// MARK: - Data Models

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
    public var hasGlareWrap: Bool = false
    public var editionBadge: CustomEditionBadge = .none
    public var listedPrice: Int? = nil
    public var deliveryInfo: DeliveryInfo? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    private var badgeMultiplier: Double {
        switch editionBadge {
        case .none: return 1.0
        case .lvzhGold: return 1.04
        case .cyberWave: return 1.03
        case .proVerified: return 1.03
        case .turboSticker: return 1.05
        case .megaGlare: return 1.04
        }
    }

    private var extrasMultiplier: Double {
        1.0
            + (isPolished ? 0.03 : 0.0)
            + (hasBatterySwap ? 0.05 : 0.0)
            + (hasGlassOrProtect ? 0.02 : 0.0)
            + (hasExtraKit ? 0.03 : 0.0)
            + (isBoosted ? 0.02 : 0.0)
            + (isInsured ? 0.02 : 0.0)
            + (hasGlareWrap ? 0.02 : 0.0)
    }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.06 : 1.0
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.06 : 1.0
        return Int(Double(item.marketPrice) * LotCondition.refurbished.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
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
    public var mood: String = "На связи"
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

public struct AiChatEntry: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let fromUser: Bool
    public let text: String
}

struct SaveSnapshot: Codable {
    var googleAccount: GoogleAccountProfile
    var guideCompleted: Bool
    var buttonBotEnabled: Bool
    var themeMode: AppThemeMode
    var accentPreset: CartoonAccentPreset
    var designMode: DesignStyleMode
    var musicTrack: MusicTrack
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
    var funActionsUsed: Int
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
    var aiHistory: [AiChatEntry]
}

extension Color {
    static func fromHex(_ hex: String) -> Color {
        switch hex.lowercased() {
        case "purple": return Color(red: 0.62, green: 0.30, blue: 1.00)
        case "blue": return Color(red: 0.16, green: 0.56, blue: 1.00)
        case "teal": return Color(red: 0.06, green: 0.76, blue: 0.72)
        case "pink": return Color(red: 1.00, green: 0.32, blue: 0.64)
        case "indigo": return Color(red: 0.34, green: 0.38, blue: 0.96)
        case "red": return Color(red: 0.98, green: 0.24, blue: 0.32)
        case "green": return Color(red: 0.12, green: 0.78, blue: 0.46)
        case "cyan": return Color(red: 0.10, green: 0.80, blue: 1.00)
        case "orange": return Color(red: 1.00, green: 0.54, blue: 0.12)
        case "gold": return Color(red: 1.00, green: 0.76, blue: 0.16)
        case "graphite": return Color(red: 0.32, green: 0.36, blue: 0.44)
        default: return Color(red: 0.18, green: 0.60, blue: 1.00)
        }
    }
}

// MARK: - Studio Product Artwork

struct StudioProductArtworkView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    var editionBadge: CustomEditionBadge = .none
    var hasGlareWrap: Bool = false
    let palette: ThemePalette
    var width: CGFloat = 94
    var height: CGFloat = 112
    var zoomed: Bool = false
    var phoneAnimationsEnabled: Bool = false

    var body: some View {
        let scale: CGFloat = zoomed ? 1.05 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 16 : 18, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            item.accentColor.opacity(palette.isDark ? 0.58 : 0.36),
                            item.secondaryColor.opacity(palette.isDark ? 0.32 : 0.18),
                            palette.card
                        ],
                        center: .topLeading,
                        startRadius: 6,
                        endRadius: max(width, height)
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: palette.designMode == .cleanGlass ? 16 : 18, style: .continuous)
                        .stroke(
                            editionBadge == .lvzhGold
                                ? palette.gold
                                : (palette.designMode == .neonCyber ? palette.mint : palette.textPrimary.opacity(0.24)),
                            lineWidth: 2
                        )
                )
                .frame(width: width, height: height)

            artworkBody(scale: scale)

            if hasGlareWrap || editionBadge == .megaGlare || zoomed {
                GlareHighlightOverlay(cornerRadius: palette.designMode == .cleanGlass ? 16 : 18, tint: palette.mint, intensity: 0.24)
                    .frame(width: width, height: height)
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
    private func artworkBody(scale: CGFloat) -> some View {
        switch item.artwork {
        case .phonePro: phoneArtwork(scale: scale)
        case .laptopPro: laptopArtwork(scale: scale)
        case .consolePad: consoleArtwork(scale: scale)
        case .sportCar: carArtwork(scale: scale)
        case .vacuumJet: vacuumArtwork(scale: scale)
        case .tabletPro: tabletArtwork(scale: scale)
        case .audioGear: audioArtwork(scale: scale)
        case .watchDrone: watchDroneArtwork(scale: scale)
        }
    }

    @ViewBuilder
    private func phoneArtwork(scale: CGFloat) -> some View {
        let w = min(width * 0.54, height * 0.68) * scale
        let h = height * 0.68 * scale
        let brightScreen = phoneAnimationsEnabled
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor, Color.black.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(brightScreen ? palette.mint : Color.white.opacity(0.45), lineWidth: 1.6))

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.15, blue: 0.28), item.accentColor.opacity(brightScreen ? 0.60 : 0.36), item.secondaryColor.opacity(0.36)], startPoint: .topLeading, endPoint: .bottomTrailing))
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
            .fill(RadialGradient(colors: [bright ? palette.mint : Color.cyan.opacity(0.75), Color.black], center: .center, startRadius: 0.5, endRadius: 4))
            .frame(width: 8, height: 8)
            .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
    }

    @ViewBuilder
    private func laptopArtwork(scale: CGFloat) -> some View {
        let w = width * 0.74 * scale
        let h = height * 0.42 * scale
        VStack(spacing: 2) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.16, blue: 0.30), item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w, height: h)
                Image(systemName: "sparkles").font(.system(size: 12, weight: .bold)).foregroundColor(.white.opacity(0.95))
                conditionOverlay(w: w, h: h)
            }
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Color.gray.opacity(0.7), Color.white.opacity(0.9)], startPoint: .leading, endPoint: .trailing))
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
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(LinearGradient(colors: [item.accentColor, Color.black.opacity(0.55)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: w, height: 19 * scale)
                HStack {
                    Circle().fill(palette.gold).frame(width: 5.5, height: 5.5).padding(.leading, 5)
                    Spacer()
                    Circle().fill(Color.red).frame(width: 5.5, height: 5.5).padding(.trailing, 5)
                }
                .frame(width: w)
            }
            HStack(spacing: w * 0.42) {
                Circle().fill(Color.black).frame(width: 12, height: 12)
                Circle().fill(Color.black).frame(width: 12, height: 12)
            }
        }
    }

    @ViewBuilder
    private func vacuumArtwork(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [item.accentColor, item.secondaryColor], center: .center, startRadius: 3, endRadius: 27 * scale))
                .frame(width: 50 * scale, height: 50 * scale)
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
}

// MARK: - Music & SFX Engine

public enum MusicTrack: String, CaseIterable, Codable, Sendable {
    case cheerfulPop = "Весёлый поп"
    case neonArcade = "Неон-драйв"
    case chillMarket = "Чилл-маркет"

    var hint: String {
        switch self {
        case .cheerfulPop: return "Бодрый мажорный перебор"
        case .neonArcade: return "Аркадный ритм с басом"
        case .chillMarket: return "Спокойные мягкие аккорды"
        }
    }
}

@MainActor
final class CartoonSoundEngine: ObservableObject {
    static let shared = CartoonSoundEngine()

    @Published var soundEffectsEnabled: Bool = true
    @Published var musicEnabled: Bool = true
    @Published var selectedTrack: MusicTrack = .cheerfulPop

    private var bgmPlayer: AVAudioPlayer?
    private var sfxPlayer: AVAudioPlayer?

    private init() {}

    func configureAudioSession() {
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {}
        #endif
    }

    func switchTrack(_ track: MusicTrack) {
        selectedTrack = track
        bgmPlayer?.stop()
        bgmPlayer = nil
        if musicEnabled {
            startBackgroundMusic()
        }
    }

    func syncMusicState() {
        configureAudioSession()
        if musicEnabled {
            startBackgroundMusic()
        } else {
            stopBackgroundMusic()
        }
    }

    func startBackgroundMusic() {
        guard musicEnabled else { return }
        if bgmPlayer == nil, let wavData = buildDistinctTrackWavData(track: selectedTrack) {
            bgmPlayer = try? AVAudioPlayer(data: wavData)
            bgmPlayer?.numberOfLoops = -1
            bgmPlayer?.volume = 0.20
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
        sfxPlayer?.volume = 0.42
        sfxPlayer?.play()
    }

    enum SfxKind {
        case click, coin, spin, win, lose, chat, repair, alert, ai, fun
    }

    private func buildDistinctTrackWavData(track: MusicTrack) -> Data? {
        let sampleRate = 22050
        let duration: Double
        let freqs: [Double]
        let decay: Double
        let usePulse: Bool

        switch track {
        case .cheerfulPop:
            duration = 3.2
            freqs = [523.25, 659.25, 783.99, 1046.50, 880.00, 783.99, 659.25, 783.99]
            decay = 3.6
            usePulse = false
        case .neonArcade:
            duration = 2.8
            freqs = [220.00, 440.00, 293.66, 587.33, 329.63, 659.25, 392.00, 783.99]
            decay = 5.2
            usePulse = true
        case .chillMarket:
            duration = 4.8
            freqs = [261.63, 329.63, 392.00, 493.88, 293.66, 349.23, 440.00, 523.25]
            decay = 1.6
            usePulse = false
        }

        let totalSamples = Int(Double(sampleRate) * duration)
        var samples = [Float](repeating: 0, count: totalSamples)
        let stepSamples = max(1, totalSamples / freqs.count)

        for i in 0..<totalSamples {
            let noteIdx = min(freqs.count - 1, i / stepSamples)
            let localIdx = i % stepSamples
            let env = Float(exp(-Double(localIdx) / Double(stepSamples) * decay))
            let freq = freqs[noteIdx]
            let t = Double(i) / Double(sampleRate)

            let mainWave: Double
            if usePulse {
                let sq = sin(2.0 * .pi * freq * t) >= 0 ? 0.22 : -0.22
                let sub = 0.24 * sin(2.0 * .pi * (freq * 0.5) * t)
                mainWave = sq + sub
            } else if track == .chillMarket {
                let pad1 = 0.22 * sin(2.0 * .pi * freq * t)
                let pad2 = 0.14 * sin(2.0 * .pi * (freq * 1.5) * t)
                mainWave = pad1 + pad2
            } else {
                mainWave = 0.24 * sin(2.0 * .pi * freq * t) + 0.10 * sin(2.0 * .pi * (freq * 2.0) * t)
            }
            samples[i] = Float(mainWave * Double(env))
        }
        return encodeWav(samples: samples, sampleRate: sampleRate)
    }

    private func buildToneWavData(for kind: SfxKind) -> Data {
        let sampleRate = 22050
        let freqs: [Double]
        let noteLen: Double
        switch kind {
        case .click: freqs = [680]; noteLen = 0.055
        case .coin: freqs = [987.77, 1318.51]; noteLen = 0.08
        case .spin: freqs = [440, 554.37, 659.25, 880, 659.25, 1046.50]; noteLen = 0.06
        case .win: freqs = [523.25, 659.25, 783.99, 1046.50, 1318.51]; noteLen = 0.09
        case .lose: freqs = [349.23, 311.13, 261.63]; noteLen = 0.09
        case .chat: freqs = [587.33, 880.00]; noteLen = 0.07
        case .repair: freqs = [392.0, 523.25, 659.25]; noteLen = 0.08
        case .alert: freqs = [330.0, 261.63]; noteLen = 0.10
        case .ai: freqs = [783.99, 1046.50, 1318.51]; noteLen = 0.07
        case .fun: freqs = [659.25, 880.00, 1174.66, 1567.98]; noteLen = 0.065
        }
        let perNote = max(1, Int(Double(sampleRate) * noteLen))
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
        data.append(littleEndian: UInt16(1))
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

struct PressBounceStyle: ButtonStyle {
    var scaleAmount: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
            .brightness(configuration.isPressed ? 0.08 : 0.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

public enum GameTabSelection: Int, CaseIterable, Codable, Sendable {
    case market = 0
    case stock = 1
    case chats = 2
    case business = 3
    case roulette = 4
}

// MARK: - ViewModel

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_bright_clean_v30"

    @Published public var googleAccount: GoogleAccountProfile = GoogleAccountProfile(
        isSignedIn: false,
        fullName: "Гость lvzh_shop",
        nickname: "lvzh_player",
        email: "Вход в один клик",
        avatarInitials: "LV",
        badgeColorHex: "blue",
        cloudSyncEnabled: true,
        isRealUserGoogle: false
    )

    @Published public var guideCompleted: Bool = true
    @Published public var buttonBotEnabled: Bool = false
    @Published public var buttonTipIndex: Int = 0
    @Published public var selectedTab: GameTabSelection = .market
    @Published public var themeMode: AppThemeMode = .dark
    @Published public var accentPreset: CartoonAccentPreset = .mintPop
    @Published public var designMode: DesignStyleMode = .cartoonPop
    @Published public var musicTrack: MusicTrack = .cheerfulPop
    @Published public var selectedCategory: BuyCategory = .phones
    @Published public var marketEvent: MarketEvent = .phoneRush

    @Published public var sortMode: FeedSortMode = .smart
    @Published public var onlyProfitable: Bool = false
    @Published public var onlyHotDeals: Bool = false
    @Published public var onlyRareDeals: Bool = false
    @Published public var conditionFilter: ItemConditionState = .all
    @Published public var minPriceFilterText: String = ""
    @Published public var maxPriceFilterText: String = ""

    @Published public var aggressiveBargain: Bool = false
    @Published public var hapticsEnabled: Bool = true
    @Published public var phoneAnimationsEnabled: Bool = true
    @Published public var soundEffectsEnabled: Bool = true
    @Published public var musicEnabled: Bool = true

    @Published public var selectedCity: String = "Киев"
    @Published public var selectedStreet: String = "ул. Саксаганского, 42"
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (250 грн)"

    @Published public var balance: Int = 95000
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var totalProfit: Int = 0
    @Published public var bestDealProfit: Int = 0
    @Published public var purchasesCount: Int = 0
    @Published public var spinsCount: Int = 0
    @Published public var dailyRouletteClaimedDay: Int = 0
    @Published public var rouletteStreak: Int = 0
    @Published public var mysteryOpenedCount: Int = 0
    @Published public var customBadgeCount: Int = 0
    @Published public var miniGamesPlayed: Int = 0
    @Published public var funActionsUsed: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var perkEye: Int = 1
    @Published public var perkTalk: Int = 1
    @Published public var perkRadar: Int = 1
    @Published public var xp: Int = 0
    @Published public var reputation: Double = 4.9
    @Published public var worldDay: Int = 1
    @Published public var onlinePlayersCount: Int = 148
    @Published public var bonusClaimed: Bool = false
    @Published public var googleBonusClaimed: Bool = false

    @Published public var searchText: String = ""
    @Published public var bannedNicknames: [String] = []

    @Published public var businessBranches: [BusinessBranch] = []
    @Published public var catalog: [CatalogLotItem] = []
    @Published public var listings: [MarketListing] = []
    @Published public var auctionLots: [AuctionLot] = []
    @Published public var inventory: [InventoryLot] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var contracts: [ContractTask] = []
    @Published public var spinHistory: [SpinHistoryEntry] = []
    @Published public var aiHistory: [AiChatEntry] = []
    @Published public var bannerMessage: String? = nil

    public let cities = ["Киев", "Львов", "Одесса", "Днепр", "Харьков"]
    public let streets = ["ул. Саксаганского, 42", "пр. Победы, 18", "ул. Большая Васильковская, 91", "ул. Дерибасовская, 12", "пр. Свободы, 24"]
    public let branches = [
        "Отделение №14 • lvzh_shop (250 грн)",
        "Почтомат №7 • Центральный (150 грн)",
        "Авто-бокс №3 • Складской (400 грн)",
        "Точка выдачи lvzh_hub (200 грн)"
    ]

    public var activeDisplayName: String {
        let nick = googleAccount.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return nick.isEmpty ? googleAccount.fullName : nick
    }

    public var level: Int { 1 + (xp / 150) }
    public var levelTitle: String {
        switch level {
        case 1: return "Новичок lvzh_shop"
        case 2: return "Предприниматель"
        case 3: return "Мастер сделок"
        case 4: return "Акула рынка"
        default: return "Владелец сети lvzh"
        }
    }

    public var currentDeliveryFee: Int {
        let baseFee: Int
        if selectedBranch.contains("400") { baseFee = 400 }
        else if selectedBranch.contains("250") { baseFee = 250 }
        else if selectedBranch.contains("200") { baseFee = 200 }
        else { baseFee = 150 }
        let discount = min(0.4, Double(perkRadar - 1) * 0.10)
        return max(100, Int(Double(baseFee) * (1.0 - discount) / 50) * 50)
    }

    public var businessPendingTotal: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + $1.pendingCash }
    }

    public var businessValuation: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + ($1.level * 12000) + ($1.adLevel * 4000) }
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue + businessValuation + businessPendingTotal - debtAmount
    }

    public var leaderboard: [LeaderboardEntry] {
        let rivals: [(String, String, Int, Int)] = [
            ("lvzh_prime", "Сеть магазинов", 135000 + worldDay * 3200, 14 + worldDay),
            ("kira_pro", "Техно-точка", 104000 + worldDay * 2400, 10 + worldDay),
            ("auto_max", "Авто-площадка", 118000 + worldDay * 2600, 8 + worldDay),
            ("pupsik_torg", "Перекуп у парка", 62000 + worldDay * 1500, 6 + worldDay),
            ("clean_boss", "Сервис чистоты", 48000 + worldDay * 1100, 4 + worldDay)
        ]

        let playerDisplayName = "@\(activeDisplayName) (Вы)"
        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append((playerDisplayName, levelTitle, netWorth, purchasesCount, true))

        let sorted = all.sorted { ($0.2 + ($0.3 * 3000)) > ($1.2 + ($1.3 * 3000)) }

        return sorted.enumerated().map { idx, row in
            LeaderboardEntry(
                rank: idx + 1,
                nickname: row.0,
                roleTitle: row.1,
                capital: row.2,
                purchasesCount: row.3,
                score: row.2 + (row.3 * 3000),
                isPlayer: row.4
            )
        }
    }

    public func currentButtonTips() -> [ButtonGuideTip] {
        switch selectedTab {
        case .market:
            return [
                ButtonGuideTip(id: "m1", buttonName: "Вход Google / Профиль", explanation: "Открывает вход в Google в один клик и даёт бонус +10 000 грн.", direction: .upLeft, xFraction: 0.16, yFraction: 0.08),
                ButtonGuideTip(id: "m2", buttonName: "AI (Нейросеть)", explanation: "Спроси бота о ценах, тактике или на любую обычную тему.", direction: .upRight, xFraction: 0.62, yFraction: 0.08),
                ButtonGuideTip(id: "m3", buttonName: "Гид по кнопкам", explanation: "Включает и выключает этого бота-указчика с пальцем на кнопках.", direction: .upRight, xFraction: 0.75, yFraction: 0.08),
                ButtonGuideTip(id: "m4", buttonName: "Фильтр", explanation: "Помогает выбрать новый или б/у товар и задать диапазон цены.", direction: .upRight, xFraction: 0.86, yFraction: 0.19),
                ButtonGuideTip(id: "m5", buttonName: "Посылка (9 500)", explanation: "Покупает случайный товар сразу на склад по фиксированной цене.", direction: .upLeft, xFraction: 0.20, yFraction: 0.34)
            ]
        case .stock:
            return [
                ButtonGuideTip(id: "s1", buttonName: "Апгрейд мастерской", explanation: "Снижает цену ремонта и повышает уровень мастерской.", direction: .upRight, xFraction: 0.80, yFraction: 0.16),
                ButtonGuideTip(id: "s2", buttonName: "Ремонт / Батарея / Блик", explanation: "Улучшают состояние и внешний вид вещи перед продажей.", direction: .upLeft, xFraction: 0.32, yFraction: 0.44),
                ButtonGuideTip(id: "s3", buttonName: "В чат на продажу", explanation: "Выставляет товар по твоей цене и открывает чат с покупателем.", direction: .upRight, xFraction: 0.76, yFraction: 0.56)
            ]
        case .chats:
            return [
                ButtonGuideTip(id: "c1", buttonName: "Сделка", explanation: "Завершает покупку или продажу по текущей согласованной цене.", direction: .upRight, xFraction: 0.80, yFraction: 0.14),
                ButtonGuideTip(id: "c2", buttonName: "Забанить скамера", explanation: "Блокирует подозрительного собеседника и начисляет +2 000 грн.", direction: .center, xFraction: 0.50, yFraction: 0.21),
                ButtonGuideTip(id: "c3", buttonName: "Кнопки торга (-500 / +500)", explanation: "Быстро меняют сумму предложения в чате без долгого набора.", direction: .downLeft, xFraction: 0.28, yFraction: 0.72)
            ]
        case .business:
            return [
                ButtonGuideTip(id: "b1", buttonName: "Забрать кассу", explanation: "Собирает накопленную выручку со всех открытых точек на баланс.", direction: .upRight, xFraction: 0.82, yFraction: 0.16),
                ButtonGuideTip(id: "b2", buttonName: "Открыть точку / Ур. / Штат", explanation: "Открывает новые филиалы и увеличивает ежедневный доход.", direction: .center, xFraction: 0.50, yFraction: 0.48),
                ButtonGuideTip(id: "b3", buttonName: "В сейф / Займ", explanation: "Позволяет отложить деньги в сейф или взять займ на старт.", direction: .downLeft, xFraction: 0.24, yFraction: 0.78)
            ]
        case .roulette:
            return [
                ButtonGuideTip(id: "r1", buttonName: "Ежедневный", explanation: "Раз в игровой день даёт бонус к прокруту рулетки (40% / 60%).", direction: .downLeft, xFraction: 0.28, yFraction: 0.56),
                ButtonGuideTip(id: "r2", buttonName: "Крутить (2 000)", explanation: "Запускает рулетку: 40% шанс выиграть приз, 60% — проигрыш ставки.", direction: .downRight, xFraction: 0.72, yFraction: 0.56)
            ]
        }
    }

    public func toggleButtonBot() {
        buttonBotEnabled.toggle()
        buttonTipIndex = 0
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func nextButtonTip() {
        let tips = currentButtonTips()
        if tips.isEmpty {
            buttonBotEnabled = false
            return
        }
        buttonTipIndex = (buttonTipIndex + 1) % tips.count
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func eventMultiplier(for item: CatalogLotItem) -> Double {
        switch marketEvent {
        case .phoneRush: return item.category == .phones ? 1.10 : 1.0
        case .pcBoom: return (item.category == .computers || item.category == .consoles) ? 1.09 : 1.0
        case .autoWave: return item.category == .cars ? 1.08 : 1.0
        case .cleanSeason: return item.category == .vacuums ? 1.09 : 1.0
        case .tabletTrend: return item.category == .tablets ? 1.08 : 1.0
        case .gadgetMania: return (item.category == .audio || item.category == .wearables) ? 1.09 : 1.0
        case .calmWorld: return 1.0
        }
    }

    public func adjustedMarketPrice(for item: CatalogLotItem) -> Int {
        Int(Double(item.marketPrice) * eventMultiplier(for: item))
    }

    public func effectiveRepairCost(for condition: LotCondition) -> Int {
        guard condition.baseRepairCost > 0 else { return 0 }
        let discount = max(0.60, 1.0 - Double(workshopLevel - 1) * 0.08)
        return max(300, Int(Double(condition.baseRepairCost) * discount / 50) * 50)
    }

    // Реалистичная оценка чистой выгоды после покупки, ремонта и доставки
    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let targetSell = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.refurbished.priceMultiplier)
        return targetSell - listing.askPrice - effectiveRepairCost(for: listing.condition) - currentDeliveryFee
    }

    // Реалистичные рыночные цены на товары
    private func buildRealisticCatalog() -> [CatalogLotItem] {
        let catSpecs: [(BuyCategory, VisualArtworkKind, [(String, String, String, Int, String, String)])] = [
            (.phones, .phonePro, [
                ("Apple", "iPhone 16 Pro", "256 ГБ • Титан", 46000, "gold", "graphite"),
                ("Apple", "iPhone 15 Pro", "128 ГБ • Титан", 36000, "indigo", "cyan"),
                ("Apple", "iPhone 14", "128 ГБ • Midnight", 24000, "blue", "purple"),
                ("Apple", "iPhone 13", "128 ГБ • Starlight", 18500, "blue", "teal"),
                ("Samsung", "Galaxy S24 Ultra", "256 ГБ • AI", 41000, "teal", "gold"),
                ("Samsung", "Galaxy S23", "128 ГБ • Phantom", 22500, "blue", "graphite"),
                ("Google", "Pixel 8 Pro", "128 ГБ • Tensor", 23000, "cyan", "indigo"),
                ("Xiaomi", "Xiaomi 14", "256 ГБ • Leica", 24500, "graphite", "orange")
            ]),
            (.computers, .laptopPro, [
                ("Apple", "MacBook Pro 14 M3", "16/512 ГБ", 58000, "graphite", "indigo"),
                ("Apple", "MacBook Air M2", "16/256 ГБ", 36000, "blue", "cyan"),
                ("ASUS", "ROG Zephyrus G14", "RTX 4060 • 16 ГБ", 46000, "red", "purple"),
                ("Lenovo", "Legion 5", "RTX 4060 • 16 ГБ", 41000, "blue", "gold"),
                ("HP", "Victus 15", "RTX 3050 • 16 ГБ", 27000, "cyan", "blue"),
                ("Dell", "XPS 13", "16 ГБ • 512 ГБ SSD", 35000, "indigo", "teal"),
                ("Acer", "Nitro 5", "RTX 4050 • 144Hz", 31000, "teal", "purple"),
                ("Apple", "Mac mini M2", "16/256 ГБ", 24000, "graphite", "mint")
            ]),
            (.consoles, .consolePad, [
                ("Sony", "PlayStation 5 Slim", "1 ТБ • Диск", 20500, "blue", "cyan"),
                ("Sony", "PlayStation 5 Digital", "1 ТБ", 17500, "blue", "indigo"),
                ("Microsoft", "Xbox Series X", "1 ТБ • 4K", 19000, "green", "graphite"),
                ("Microsoft", "Xbox Series S", "512 ГБ", 11500, "teal", "cyan"),
                ("Nintendo", "Switch OLED", "64 ГБ • 7\"", 12000, "red", "blue"),
                ("Valve", "Steam Deck", "512 ГБ • OLED", 22500, "purple", "orange"),
                ("Sony", "DualSense", "Беспроводной геймпад", 2800, "blue", "cyan"),
                ("8BitDo", "Ultimate Controller", "2.4G + Док", 2200, "orange", "gold")
            ]),
            (.cars, .sportCar, [
                ("Volkswagen", "Golf VII", "1.4 TSI • Автомат", 260000, "cyan", "blue"),
                ("Toyota", "Corolla", "1.6 • Надёжный", 240000, "blue", "teal"),
                ("BMW", "320i F30", "2.0 Turbo • Седан", 310000, "blue", "cyan"),
                ("Audi", "A4 B8", "2.0 TFSI • Комфорт", 275000, "red", "graphite"),
                ("Mazda", "Mazda 3", "2.0 • Хэтчбек", 225000, "red", "orange"),
                ("Hyundai", "Elantra", "1.6 • Эконом", 195000, "blue", "pink"),
                ("Ford", "Focus ST-Line", "1.5 EcoBoost", 210000, "indigo", "gold"),
                ("Tesla", "Model 3", "Standard Range", 340000, "teal", "cyan")
            ]),
            (.vacuums, .vacuumJet, [
                ("Dyson", "Dyson V12 Slim", "Беспроводной", 17500, "teal", "purple"),
                ("Dyson", "Dyson V15 Detect", "240 AW", 23000, "purple", "gold"),
                ("Roborock", "Roborock Q8 Max", "Робот-пылесос", 13500, "blue", "cyan"),
                ("Dreame", "Dreame L10s Ultra", "Робот + Станция", 21500, "gold", "teal"),
                ("Xiaomi", "Robot Vacuum X10", "Авто-очистка", 12500, "cyan", "blue"),
                ("Philips", "SpeedPro Max", "Вертикальный", 8900, "blue", "green"),
                ("Kärcher", "WD 3", "Хозяйственный", 3600, "gold", "graphite"),
                ("Bosch", "Unlimited 6", "Аккумуляторный", 7800, "green", "blue")
            ]),
            (.tablets, .tabletPro, [
                ("Apple", "iPad Air M2", "128 ГБ • 11\"", 25500, "blue", "pink"),
                ("Apple", "iPad 10-го поколения", "64 ГБ • Wi-Fi", 14500, "teal", "blue"),
                ("Apple", "iPad mini", "64 ГБ • Компакт", 16500, "purple", "cyan"),
                ("Samsung", "Galaxy Tab S9 FE", "128 ГБ • S-Pen", 14000, "green", "teal"),
                ("Samsung", "Galaxy Tab S9", "256 ГБ • AMOLED", 27500, "indigo", "purple"),
                ("Lenovo", "Tab P11 Gen 2", "128 ГБ • 120Hz", 9500, "cyan", "indigo"),
                ("Xiaomi", "Pad 6", "8/256 ГБ • 144Hz", 12500, "orange", "gold"),
                ("Huawei", "MatePad 11.5", "128 ГБ • PaperMatte", 11000, "purple", "blue")
            ]),
            (.audio, .audioGear, [
                ("Apple", "AirPods Pro 2", "USB-C • Шумодав", 8500, "cyan", "blue"),
                ("Apple", "AirPods Max", "Накладные • ANC", 17500, "pink", "purple"),
                ("Sony", "WH-1000XM5", "Беспроводные ANC", 10500, "graphite", "teal"),
                ("Bose", "QuietComfort", "Комфорт + ANC", 9800, "indigo", "pink"),
                ("JBL", "Charge 5", "Портативная колонка", 5200, "orange", "red"),
                ("Marshall", "Emberton II", "Компактная колонка", 5600, "gold", "graphite"),
                ("Shure", "MV7 Podcast Mic", "USB / XLR микрофон", 7400, "purple", "orange"),
                ("Sony", "ZV-E10", "Камера для съёмки", 24500, "red", "indigo")
            ]),
            (.wearables, .watchDrone, [
                ("DJI", "DJI Mini 3", "Дрон • 4K камера", 16500, "cyan", "green"),
                ("DJI", "DJI Mini 4 Pro", "Дрон • Fly More", 29500, "orange", "red"),
                ("Apple", "Watch Series 9", "45 мм • GPS", 13500, "pink", "blue"),
                ("Apple", "Watch SE 2", "40 мм • Спорт", 9200, "blue", "cyan"),
                ("Samsung", "Galaxy Watch 6", "44 мм • AMOLED", 8400, "teal", "orange"),
                ("Garmin", "Forerunner 265", "Спортивные часы", 14800, "green", "graphite"),
                ("DJI", "Osmo Action 4", "Экшн-камера", 12200, "blue", "cyan"),
                ("Insta360", "X3", "Панорамная камера", 13900, "purple", "pink")
            ])
        ]

        let editions = ["Обычный", "LVZH-LOT", "VERIFIED", "PLUS"]
        var result: [CatalogLotItem] = []

        for (cat, art, baseList) in catSpecs {
            for idx in 0..<24 {
                let template = baseList[idx % baseList.count]
                let packNum = (idx / baseList.count) + 1
                let suffix = packNum == 1 ? "" : " #\(packNum)"
                let priceDelta = ((idx % 3) - 1) * 400
                let finalPrice = max(2000, template.3 + priceDelta)
                let ed = editions[idx % editions.count]
                let code = "LVZH-\(cat.rawValue.prefix(2).uppercased())-\(10 + idx)"
                let title = "\(template.1)\(suffix)"
                result.append(CatalogLotItem(
                    category: cat,
                    brand: template.0,
                    title: title,
                    spec: "\(template.2) • \(ed)",
                    marketPrice: finalPrice,
                    colorHex: template.4,
                    secondaryHex: template.5,
                    artwork: art,
                    phoneStory: "Лот \(title) проверен в lvzh_shop (код \(code)).",
                    quickCheckNote: "Основные функции проверены.",
                    releaseTag: ed,
                    uniqueCode: code
                ))
            }
        }
        return result
    }

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, salesCount: 38, city: "Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, salesCount: 24, city: "Парк", isScammer: false),
        SellerProfile(nickname: "clean_master", rating: 5.0, salesCount: 67, city: "Район", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.8, salesCount: 92, city: "Автозона", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.3, salesCount: 2, city: "Без отзывов", isScammer: true)
    ]

    private let buyerPool: [(name: String, scammer: Bool, rating: Double)] = [
        ("pupsik_buyer", false, 4.9),
        ("kira_lvzh", false, 4.9),
        ("roman_torg", false, 4.7),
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
                || item.item.uniqueCode.lowercased().contains(q)
                || item.seller.nickname.lowercased().contains(q)

            return matchesCond && matchesPrice && matchesProfit && matchesHot && matchesRare && matchesQuery
        }

        switch sortMode {
        case .smart: return base.sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
        case .priceLow: return base.sorted { $0.askPrice < $1.askPrice }
        case .priceHigh: return base.sorted { $0.askPrice > $1.askPrice }
        }
    }

    public init() {
        catalog = buildRealisticCatalog()
        if !loadState() {
            setupDefaultBusiness()
            setupContracts()
            setupDefaultAi()
            refreshWorld(showBanner: false)
            persist()
        } else {
            if businessBranches.isEmpty { setupDefaultBusiness() }
            if aiHistory.isEmpty { setupDefaultAi() }
            if listings.isEmpty { refreshWorld(showBanner: false) }
        }
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.selectedTrack = musicTrack
        CartoonSoundEngine.shared.syncMusicState()
    }

    public func syncAudioSettings() {
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.switchTrack(musicTrack)
        persist()
    }

    private func setupDefaultAi() {
        aiHistory = [
            AiChatEntry(fromUser: false, text: "Привет! Я lvzh_AI. Спрашивай про цены, ремонт, бизнес в игре или на любую свободную тему.")
        ]
    }

    public func askGameAi(_ rawQuestion: String) {
        let q = rawQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        aiHistory.append(AiChatEntry(fromUser: true, text: q))

        let reply = generateSmartReply(
            for: q,
            contextTitle: selectedCategory.rawValue,
            offer: balance,
            city: selectedCity,
            branch: selectedBranch,
            isScammer: false,
            isAiAssistant: true,
            playerName: activeDisplayName
        )

        aiHistory.append(AiChatEntry(fromUser: false, text: reply))
        persist()
        CartoonSoundEngine.shared.playSfx(.ai)
    }

    public func clearAiHistory() {
        setupDefaultAi()
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func quickTipFromAi() {
        if let top = filteredListings.first {
            let profit = estimatedNetProfit(for: top)
            bannerMessage = "lvzh_AI: \(top.item.title) за \(formatGrn(top.askPrice)) (выгода \(profit >= 0 ? "+" : "")\(formatGrn(profit)))"
        } else {
            bannerMessage = "lvzh_AI: проверь склад — там можно подготовить лоты к продаже"
        }
        CartoonSoundEngine.shared.playSfx(.ai)
    }

    public func triggerFunTrick() {
        funActionsUsed += 1
        let bonus = 1000
        balance += bonus
        xp += 15
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: 2...7))
        let tricks = [
            "✨ Бонус удачи! +1 000 грн на баланс.",
            "🎉 Счастливый импульс! +1 000 грн и +15 XP.",
            "🔥 Заряд на кассе! +1 000 грн."
        ]
        bannerMessage = tricks[funActionsUsed % tricks.count]
        persist()
        CartoonSoundEngine.shared.playSfx(.fun)
    }

    public func handleIncomingUrl(_ url: URL) {
        guard url.scheme?.lowercased() == "lvzhshop" else { return }
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let email = comps?.queryItems?.first(where: { $0.name == "email" })?.value ?? ""
        let name = comps?.queryItems?.first(where: { $0.name == "name" })?.value ?? ""
        let nick = comps?.queryItems?.first(where: { $0.name == "nick" })?.value ?? ""
        if !email.isEmpty {
            saveRealGoogleAccount(email: email, name: name, nick: nick)
        } else {
            bannerMessage = "Возврат в lvzh_shop выполнен!"
            CartoonSoundEngine.shared.playSfx(.win)
        }
    }

    public func saveRealGoogleAccount(email: String, name: String, nick: String) {
        let cleanMail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let fallbackName = cleanMail.components(separatedBy: "@").first ?? "Игрок"
        let finalName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? fallbackName : name.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawNick = nick.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "@", with: "")
        let finalNick = rawNick.isEmpty ? fallbackName.replacingOccurrences(of: ".", with: "_") : rawNick
        let initials = String(finalName.prefix(2)).uppercased()

        googleAccount = GoogleAccountProfile(
            isSignedIn: true,
            fullName: finalName,
            nickname: finalNick,
            email: cleanMail,
            avatarInitials: initials,
            badgeColorHex: "blue",
            cloudSyncEnabled: true,
            isRealUserGoogle: true
        )
        if !googleBonusClaimed {
            googleBonusClaimed = true
            balance += 10000
            xp += 50
            bannerMessage = "Google подключён! +10 000 грн"
        } else {
            bannerMessage = "Аккаунт \(cleanMail) активен"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func signOutGoogle() {
        googleAccount = GoogleAccountProfile(
            isSignedIn: false,
            fullName: "Гость lvzh_shop",
            nickname: googleAccount.nickname,
            email: "Вход в один клик",
            avatarInitials: String(googleAccount.nickname.prefix(2)).uppercased(),
            badgeColorHex: "blue",
            cloudSyncEnabled: false,
            isRealUserGoogle: false
        )
        bannerMessage = "Выход из Google выполнен"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func playQuickFlipMiniGame(guessHigher: Bool) {
        _ = guessHigher
        let cost = 1500
        guard balance >= cost else { bannerMessage = "Нужно 1 500 грн"; return }
        balance -= cost
        miniGamesPlayed += 1
        let won = Int.random(in: 1...100) <= 40
        if won {
            let prize = 3000
            balance += prize
            totalProfit += (prize - cost)
            xp += 25
            bannerMessage = "🎯 Победа (40%): +\(prize - cost) грн!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
        } else {
            totalProfit -= cost
            bannerMessage = "🎲 Мимо (60%): -1 500 грн"
            persist()
            CartoonSoundEngine.shared.playSfx(.lose)
        }
    }

    public func openMysteryBox() {
        let cost = 9500
        guard balance >= cost else { bannerMessage = "Нужно 9 500 грн на посылку"; return }
        balance -= cost; mysteryOpenedCount += 1
        let item = catalog.randomElement()!
        let cond: LotCondition = [.good, .refurbished, .weakPart, .broken].randomElement()!
        let isNew = Bool.random()
        xp += 45
        inventory.insert(InventoryLot(item: item, buyPrice: cost, spentOnPrep: 0, condition: cond, isNewItem: isNew, hasGlareWrap: Bool.random(), deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "📦 На складе: \(item.title)"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    @discardableResult
    public func spinLuckyWheel(extraBonus: Int = 0, labelPrefix: String = "Колесо удачи") -> (won: Bool, title: String, desc: String) {
        let cost = 2000
        guard balance >= cost else {
            bannerMessage = "Нужно 2 000 грн на прокрут"
            return (false, "Не хватает средств", "Нужно 2 000 грн для прокрута")
        }
        balance -= cost
        spinsCount += 1
        let won = Int.random(in: 1...100) <= 40

        if won {
            let rewards = [4000, 5500, 7500, 10000]
            let safeBonus = max(0, min(extraBonus, 3000))
            let prize = (rewards.randomElement() ?? 5500) + safeBonus
            balance += prize
            let net = prize - cost
            totalProfit += net
            xp += 35
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Выигрыш", rewardText: "+\(formatGrn(prize))", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "🎉 Выигрыш (40%): \(formatGrn(prize))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
            return (true, "Выигрыш \(formatGrn(prize))!", "Начислено \(formatGrn(prize)) (ставка 2 000 грн)")
        } else {
            totalProfit -= cost
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Проигрыш", rewardText: "-\(formatGrn(cost))", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "😅 Проигрыш (60%): -2 000 грн"
            persist()
            CartoonSoundEngine.shared.playSfx(.lose)
            return (false, "Проигрыш (-2 000 грн)", "Шанс выигрыша 40%, проигрыша 60% — списано 2 000 грн")
        }
    }

    public func rerollListingPriceTag(listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }) else { return }
        let all = PriceTagTheme.allCases
        let currentIdx = all.firstIndex(of: listings[idx].priceTagTheme) ?? 0
        let nextTheme = all[(currentIdx + 1) % all.count]
        listings[idx].priceTagTheme = nextTheme
        bannerMessage = "Ценник: \(nextTheme.rawValue)"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func setupDefaultBusiness() {
        businessBranches = [
            BusinessBranch(name: "Точка lvzh_shop #1", districtName: "Центр", whatItDoes: "Приносит ежедневную кассу и повышает рейтинг сети.", level: 1, staffCount: 1, adLevel: 1, dailyIncome: 2200, pendingCash: 2200, isOpen: true),
            BusinessBranch(name: "Авто-точка lvzh #2", districtName: "Автозона", whatItDoes: "Дополнительный филиал с повышенной выручкой.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 3400, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Сервис чистоты #3", districtName: "Жилой квартал", whatItDoes: "Чистка и настройка техники для клиентов.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2000, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Галерея lvzh #4", districtName: "Деловой центр", whatItDoes: "Витрина популярных гаджетов с крупной кассой.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 4200, pendingCash: 0, isOpen: false)
        ]
    }

    public func renameBusinessBranch(_ branchId: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let idx = businessBranches.firstIndex(where: { $0.id == branchId }) else { return }
        businessBranches[idx].name = cleaned
        bannerMessage = "Название: «\(cleaned)»"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), !businessBranches[idx].isOpen else { return }
        let openCost = 14000
        guard balance >= openCost else { bannerMessage = "Нужно 14 000 грн"; return }
        balance -= openCost; businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome; xp += 50
        bannerMessage = "Открыта «\(businessBranches[idx].name)»!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = businessBranches[idx].level * 7000
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; businessBranches[idx].level += 1; businessBranches[idx].dailyIncome += 1400; xp += 35
        bannerMessage = "Точка ур. \(businessBranches[idx].level)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func hireBranchStaff(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 3500
        guard balance >= cost else { bannerMessage = "Нужно 3 500 грн"; return }
        balance -= cost; businessBranches[idx].staffCount += 1; businessBranches[idx].dailyIncome += 800; xp += 25
        bannerMessage = "Сотрудник нанят (+800/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func boostBranchAds(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 3000
        guard balance >= cost else { bannerMessage = "Нужно 3 000 грн"; return }
        balance -= cost; businessBranches[idx].adLevel += 1; businessBranches[idx].dailyIncome += 750; xp += 25
        bannerMessage = "Реклама запущена (+750/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else { bannerMessage = "В кассах пока 0 грн"; return }
        balance += total; totalProfit += total
        for i in businessBranches.indices { businessBranches[i].pendingCash = 0 }
        xp += 30
        bannerMessage = "Собрано +\(formatGrn(total))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Сделать 2 покупки", hint: "Купи 2 любых товара", rewardMoney: 3000, rewardXp: 40),
            ContractTask(title: "Забанить скамера", hint: "Нажми жалобу в чате с подозрительным продавцом", rewardMoney: 4000, rewardXp: 50),
            ContractTask(title: "Заработать +20 000 грн прибыли", hint: "Продавай выгодно и забирай кассу бизнеса", rewardMoney: 5500, rewardXp: 75),
            ContractTask(title: "Открыть 1 посылку", hint: "Нажми «Посылка» в покупках", rewardMoney: 3500, rewardXp: 45),
            ContractTask(title: "Наклеить бейдж на складе", hint: "Выбери бейдж для товара на складе", rewardMoney: 3000, rewardXp: 45)
        ]
        refreshContracts()
    }

    public func refreshContracts() {
        for i in contracts.indices where !contracts[i].isCompleted {
            switch i {
            case 0: if purchasesCount >= 2 { completeContract(at: i) }
            case 1: if bannedNicknames.count >= 1 { completeContract(at: i) }
            case 2: if totalProfit >= 20000 { completeContract(at: i) }
            case 3: if mysteryOpenedCount >= 1 { completeContract(at: i) }
            case 4: if customBadgeCount >= 1 { completeContract(at: i) }
            default: break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Цель выполнена: +\(formatGrn(contracts[idx].rewardMoney))!"
    }

    public func upgradePerk(_ kind: String) {
        let cost = 2500
        guard balance >= cost else { bannerMessage = "Нужно 2 500 грн"; return }
        balance -= cost; xp += 20
        switch kind {
        case "eye": perkEye += 1; bannerMessage = "Осмотр ур. \(perkEye)!"
        case "talk": perkTalk += 1; bannerMessage = "Торг ур. \(perkTalk)!"
        default: perkRadar += 1; bannerMessage = "Доставка ур. \(perkRadar)!"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func resetFilters() {
        conditionFilter = .all; minPriceFilterText = ""; maxPriceFilterText = ""
        onlyProfitable = false; onlyHotDeals = false; onlyRareDeals = false; searchText = ""
        bannerMessage = "Фильтры сброшены"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func claimLvzhDrop() {
        guard !bonusClaimed else { bannerMessage = "Бонус уже получен"; return }
        bonusClaimed = true; balance += 8000; xp += 35
        bannerMessage = "Бонус от lvzh: +8 000 грн!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func moveToSafe(amount: Int) {
        let safe = min(balance, max(0, amount))
        guard safe > 0 else { return }
        balance -= safe; safeVault += safe
        bannerMessage = "В сейф: \(formatGrn(safe))"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take; balance += take
        bannerMessage = "Из сейфа: \(formatGrn(take))"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func takeLoan(amount: Int = 15000) {
        guard debtAmount == 0 else { bannerMessage = "Сначала верни текущий займ"; return }
        balance += amount; debtAmount = Int(Double(amount) * 1.12)
        bannerMessage = "Займ \(formatGrn(amount)) получен"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func repayLoan() {
        guard debtAmount > 0, balance >= debtAmount else { bannerMessage = "Не хватает средств"; return }
        balance -= debtAmount; debtAmount = 0; xp += 25
        bannerMessage = "Займ погашен!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeWorkshop() {
        let cost = workshopLevel * 4000
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; workshopLevel += 1; xp += 50
        refreshContracts()
        bannerMessage = "Мастерская ур. \(workshopLevel)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: -8...15))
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
        let tagThemes = PriceTagTheme.allCases

        var generated: [MarketListing] = []
        for cat in BuyCategory.allCases {
            let pool = catalog.filter { $0.category == cat }
            for (idx, item) in pool.enumerated() {
                let isNew = (idx % 3 == 0)
                let cond: LotCondition = isNew ? .good : LotCondition.allCases[idx % LotCondition.allCases.count]
                let useScammer = !scamSellers.isEmpty && (idx % 8 == 0)
                let seller = useScammer ? scamSellers[idx % scamSellers.count] : fallbackClean[idx % fallbackClean.count]
                let isHot = (idx % 2 == 0)
                let isRare = (idx % 4 == 0)
                let factor = isHot ? 0.84 : 0.95
                let newMult = isNew ? 1.06 : 1.0
                let ask = max(1000, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor / 100) * 100)
                let tagTheme = tagThemes[(idx + worldDay) % tagThemes.count]
                generated.append(MarketListing(
                    item: item, askPrice: ask, condition: cond, isNewItem: isNew, seller: seller,
                    storyDetail: "\(item.phoneStory) \(item.quickCheckNote) Код: \(item.uniqueCode).",
                    priceTagTheme: tagTheme, editionBadge: isRare ? .proVerified : .none,
                    isHotDeal: isHot, isRareEdition: isRare
                ))
            }
        }
        listings = generated

        auctionLots = catalog.shuffled().prefix(3).map { item in
            let cond: LotCondition = [.broken, .weakPart, .dirtyBug, .good].randomElement()!
            let startBid = max(1000, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.76 / 100) * 100)
            let buyNow = max(startBid + 1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.94 / 100) * 100)
            return AuctionLot(item: item, condition: cond, currentBid: startBid, buyNowPrice: buyNow)
        }

        if showBanner {
            bannerMessage = "День \(worldDay)!"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
        }
    }

    public func placeAuctionBid(_ lotId: UUID, amount: Int) {
        guard let idx = auctionLots.firstIndex(where: { $0.id == lotId }), !auctionLots[idx].isClaimed else { return }
        let total = amount + currentDeliveryFee
        guard balance >= total else { bannerMessage = "Нужно \(formatGrn(total))"; return }
        balance -= total; purchasesCount += 1; auctionLots[idx].isClaimed = true; xp += 35
        inventory.insert(InventoryLot(item: auctionLots[idx].item, buyPrice: amount, spentOnPrep: currentDeliveryFee, condition: auctionLots[idx].condition, isNewItem: false, deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "Куплено: \(auctionLots[idx].item.title)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно 250 грн"; return }
        balance -= cost; listings[idx].isChecked = true
        bannerMessage = "Проверено: \(listings[idx].item.uniqueCode)"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openSellerChat(for listing: MarketListing) {
        if let existing = chats.first(where: {
            if case .buyingFromSeller(let id) = $0.kind { return id == listing.id && !$0.isClosed }
            return false
        }) {
            selectedTab = .chats
            return
        }
        let style: NegotiatorStyle = listing.seller.isScammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let floorPrice = max(800, Int(Double(listing.askPrice) * 0.88 / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.85 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title, category: listing.item.category,
            partnerName: listing.seller.nickname, partnerRating: listing.seller.rating,
            isScammer: listing.seller.isScammer, style: style,
            askingPrice: listing.askPrice, currentOffer: startOffer, priceLimit: floorPrice,
            patience: (style == .hurrier) ? 3 : 5,
            mood: listing.seller.isScammer ? "Подозрительный" : "На связи",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(isFromUser: true, text: "Привет! Подойдёт \(listing.item.title) за \(startOffer) грн?", time: nowString()),
                ChatMessage(isFromUser: false, text: "Привет! Отдам за \(listing.askPrice) грн, ниже \(floorPrice) грн вряд ли.", time: nowString())
            ]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
        bannerMessage = "Чат с @\(listing.seller.nickname)"
        persist()
        CartoonSoundEngine.shared.playSfx(.chat)
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }), !listings[idx].isSold else { return }
        let totalCost = price + currentDeliveryFee
        guard balance >= totalCost else { bannerMessage = "Нужно \(formatGrn(totalCost))"; return }
        balance -= totalCost; purchasesCount += 1; listings[idx].isSold = true; xp += 25
        inventory.insert(InventoryLot(item: listing.item, buyPrice: price, spentOnPrep: currentDeliveryFee, condition: listing.condition, isNewItem: listing.isNewItem, editionBadge: listing.editionBadge, deliveryInfo: currentDeliveryInfo()), at: 0)
        refreshContracts()
        bannerMessage = "Куплено \(listing.item.title)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func applyEditionBadge(_ badge: CustomEditionBadge, to lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = (badge == .none) ? 0 : 600
        guard balance >= cost else { bannerMessage = "Нужно 600 грн"; return }
        if cost > 0 { balance -= cost; inventory[idx].spentOnPrep += cost; customBadgeCount += 1; xp += 25 }
        inventory[idx].editionBadge = badge
        if badge == .megaGlare { inventory[idx].hasGlareWrap = true }
        refreshContracts()
        bannerMessage = "Бейдж «\(badge.rawValue)»"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func toggleGlareWrap(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        if inventory[idx].hasGlareWrap {
            inventory[idx].hasGlareWrap = false
            bannerMessage = "Блик снят"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
            return
        }
        let cost = 350
        guard balance >= cost else { bannerMessage = "Нужно 350 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlareWrap = true; xp += 15
        bannerMessage = "Блик добавлен!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func repairLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = effectiveRepairCost(for: inventory[idx].condition)
        guard cost > 0 else { bannerMessage = "Ремонт не нужен"; return }
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].condition = .refurbished; xp += 35
        bannerMessage = "Отремонтировано за \(formatGrn(cost))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func swapBattery(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasBatterySwap else { return }
        let cost = 550
        guard balance >= cost else { bannerMessage = "Нужно 550 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasBatterySwap = true; xp += 20
        bannerMessage = "Батарея заменена"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func polishLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isPolished else { return }
        let cost = 300
        guard balance >= cost else { bannerMessage = "Нужно 300 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isPolished = true; xp += 15
        bannerMessage = "Чистка выполнена"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func addProtection(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasGlassOrProtect else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно 250 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlassOrProtect = true; xp += 10
        bannerMessage = "Защита добавлена"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func addKit(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasExtraKit else { return }
        let cost = 400
        guard balance >= cost else { bannerMessage = "Нужно 400 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasExtraKit = true; xp += 15
        bannerMessage = "Комплект собран"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func boostLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isBoosted else { return }
        let cost = 450
        guard balance >= cost else { bannerMessage = "Нужно 450 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isBoosted = true; xp += 15
        bannerMessage = "Лот в ТОПе"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func insureLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isInsured else { return }
        let cost = 300
        guard balance >= cost else { bannerMessage = "Нужно 300 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isInsured = true; xp += 10
        bannerMessage = "Страховка подключена"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func quickFlipLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let quickPrice = max(800, Int(Double(lot.currentValue) * 0.92 / 100) * 100)
        let profit = quickPrice - lot.totalInvested
        balance += quickPrice; totalProfit += profit
        if profit > bestDealProfit { bestDealProfit = profit }
        xp += 20
        dealsHistory.insert(DealRecord(title: "\(lot.item.title) (опт)", category: lot.item.category, buyPrice: lot.totalInvested, sellPrice: quickPrice, netProfit: profit, partnerName: "lvzh_opt", deliveryBranch: lot.deliveryInfo?.branchName ?? selectedBranch), at: 0)
        inventory.remove(at: idx)
        refreshContracts()
        bannerMessage = "Продано за \(formatGrn(quickPrice))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let maxReasonablePrice = max(4000, Int(Double(max(lot.currentValue, lot.item.marketPrice)) * 1.35))
        let clampedPrice = max(800, min(price, maxReasonablePrice))

        inventory[idx].listedPrice = clampedPrice
        let buyer = buyerPool.randomElement()!
        let style: NegotiatorStyle = buyer.scammer ? .scammer : .friendlyPupsik
        let ceiling = max(1000, min(maxReasonablePrice, Int(Double(clampedPrice) * 1.02 / 100) * 100))
        let initial = max(800, Int(Double(clampedPrice) * 0.88 / 100) * 100)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id), title: lot.item.title, category: lot.item.category,
            partnerName: buyer.name, partnerRating: buyer.rating, isScammer: buyer.scammer, style: style,
            askingPrice: clampedPrice, currentOffer: initial, priceLimit: ceiling,
            messages: [ChatMessage(isFromUser: false, text: "Привет! Готов взять за \(initial) грн — по рукам?", time: nowString())]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
        bannerMessage = "Выставлено за \(formatGrn(clampedPrice))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.chat)
    }

    public func reportScammer(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }
        let targetName = chats[idx].partnerName
        if !bannedNicknames.contains(targetName) { bannedNicknames.append(targetName) }
        chats[idx].isClosed = true; chats[idx].mood = "Забанен"
        balance += 2000; xp += 50
        refreshContracts()
        bannerMessage = "@\(targetName) забанен! +2 000 грн"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: trimmed, time: nowString()))

        if !chats[idx].isClosed {
            let low = trimmed.lowercased()
            if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("дорого") {
                chats[idx].currentOffer = max(800, chats[idx].currentOffer - 300)
            }
            let replyText = generateSmartReply(
                for: trimmed,
                contextTitle: chats[idx].title,
                offer: chats[idx].currentOffer,
                city: selectedCity,
                branch: selectedBranch,
                isScammer: chats[idx].isScammer,
                isAiAssistant: false,
                playerName: activeDisplayName
            )
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: replyText, time: nowString()))
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.chat)
    }

    public func adjustOffer(in chatId: UUID, delta: Int) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let step = aggressiveBargain ? Int(Double(delta) * 1.25) : delta
        let maxCap = max(4000, Int(Double(chats[idx].askingPrice) * 1.3))
        let updated = max(800, min(maxCap, chats[idx].currentOffer + step))
        chats[idx].currentOffer = updated
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: "Предлагаю \(formatGrn(updated))", time: nowString()))
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Принято, \(formatGrn(updated)) — закрываем сделку?", time: nowString()))
        persist()
        CartoonSoundEngine.shared.playSfx(.chat)
    }

    public func completeDeal(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let price = chats[idx].currentOffer
        switch chats[idx].kind {
        case .buyingFromSeller(let listingId):
            let total = price + currentDeliveryFee
            guard balance >= total else { bannerMessage = "Нужно \(formatGrn(total))"; return }
            balance -= total; purchasesCount += 1; xp += 30
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                inventory.insert(InventoryLot(item: listings[lIdx].item, buyPrice: price, spentOnPrep: currentDeliveryFee, condition: listings[lIdx].condition, isNewItem: listings[lIdx].isNewItem, editionBadge: listings[lIdx].editionBadge, deliveryInfo: currentDeliveryInfo()), at: 0)
            }
            chats[idx].isClosed = true
            refreshContracts()
            bannerMessage = "Куплено за \(formatGrn(price))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.coin)

        case .sellingToBuyer(let lotId):
            let lot = inventory.first(where: { $0.id == lotId })
            let profit = price - (lot?.totalInvested ?? 0)
            balance += price; totalProfit += profit; xp += 60
            chats[idx].isClosed = true
            dealsHistory.insert(DealRecord(title: chats[idx].title, category: chats[idx].category, buyPrice: lot?.totalInvested ?? 0, sellPrice: price, netProfit: profit, partnerName: chats[idx].partnerName, deliveryBranch: selectedBranch), at: 0)
            inventory.removeAll { $0.id == lotId }
            refreshContracts()
            bannerMessage = "Продано за \(formatGrn(price))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
        }
    }

    public func clearClosedChats() {
        chats.removeAll { $0.isClosed }
        bannerMessage = "Закрытые чаты удалены"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func currentDeliveryInfo() -> DeliveryInfo {
        DeliveryInfo(city: selectedCity, streetAddress: selectedStreet, branchName: selectedBranch, deliveryFee: currentDeliveryFee, statusText: "Доставка • \(selectedCity)")
    }

    public func persist() {
        let snap = SaveSnapshot(
            googleAccount: googleAccount, guideCompleted: guideCompleted, buttonBotEnabled: buttonBotEnabled,
            themeMode: themeMode, accentPreset: accentPreset, designMode: designMode, musicTrack: musicTrack,
            selectedCategory: selectedCategory, marketEvent: marketEvent, balance: balance,
            safeVault: safeVault, debtAmount: debtAmount, totalProfit: totalProfit,
            bestDealProfit: bestDealProfit, purchasesCount: purchasesCount, spinsCount: spinsCount,
            dailyRouletteClaimedDay: dailyRouletteClaimedDay, rouletteStreak: rouletteStreak,
            mysteryOpenedCount: mysteryOpenedCount, customBadgeCount: customBadgeCount,
            miniGamesPlayed: miniGamesPlayed, funActionsUsed: funActionsUsed, workshopLevel: workshopLevel,
            perkEye: perkEye, perkTalk: perkTalk, perkRadar: perkRadar, xp: xp, reputation: reputation,
            worldDay: worldDay, bonusClaimed: bonusClaimed, googleBonusClaimed: googleBonusClaimed,
            aggressiveBargain: aggressiveBargain, hapticsEnabled: hapticsEnabled,
            phoneAnimationsEnabled: phoneAnimationsEnabled, soundEffectsEnabled: soundEffectsEnabled,
            musicEnabled: musicEnabled, selectedCity: selectedCity, selectedStreet: selectedStreet,
            selectedBranch: selectedBranch, bannedNicknames: bannedNicknames,
            businessBranches: businessBranches, inventory: inventory, chats: chats,
            dealsHistory: dealsHistory, contracts: contracts, spinHistory: spinHistory, aiHistory: aiHistory
        )
        if let encoded = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadState() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let snap = try? JSONDecoder().decode(SaveSnapshot.self, from: data) else {
            return false
        }
        googleAccount = snap.googleAccount; guideCompleted = snap.guideCompleted; buttonBotEnabled = snap.buttonBotEnabled
        themeMode = snap.themeMode; accentPreset = snap.accentPreset; designMode = snap.designMode
        musicTrack = snap.musicTrack; selectedCategory = snap.selectedCategory; marketEvent = snap.marketEvent
        balance = snap.balance; safeVault = snap.safeVault; debtAmount = snap.debtAmount; totalProfit = snap.totalProfit
        bestDealProfit = snap.bestDealProfit; purchasesCount = snap.purchasesCount; spinsCount = snap.spinsCount
        dailyRouletteClaimedDay = snap.dailyRouletteClaimedDay; rouletteStreak = snap.rouletteStreak
        mysteryOpenedCount = snap.mysteryOpenedCount; customBadgeCount = snap.customBadgeCount
        miniGamesPlayed = snap.miniGamesPlayed; funActionsUsed = snap.funActionsUsed; workshopLevel = snap.workshopLevel
        perkEye = snap.perkEye; perkTalk = snap.perkTalk; perkRadar = snap.perkRadar; xp = snap.xp
        reputation = snap.reputation; worldDay = snap.worldDay; bonusClaimed = snap.bonusClaimed
        googleBonusClaimed = snap.googleBonusClaimed; aggressiveBargain = snap.aggressiveBargain
        hapticsEnabled = snap.hapticsEnabled; phoneAnimationsEnabled = snap.phoneAnimationsEnabled
        soundEffectsEnabled = snap.soundEffectsEnabled; musicEnabled = snap.musicEnabled
        selectedCity = snap.selectedCity; selectedStreet = snap.selectedStreet; selectedBranch = snap.selectedBranch
        bannedNicknames = snap.bannedNicknames; businessBranches = snap.businessBranches; inventory = snap.inventory
        chats = snap.chats; dealsHistory = snap.dealsHistory; contracts = snap.contracts
        spinHistory = snap.spinHistory; aiHistory = snap.aiHistory
        return true
    }

    public func resetGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        balance = 95000; safeVault = 0; debtAmount = 0; totalProfit = 0; bestDealProfit = 0; purchasesCount = 0
        spinsCount = 0; dailyRouletteClaimedDay = 0; rouletteStreak = 0; mysteryOpenedCount = 0; customBadgeCount = 0; miniGamesPlayed = 0; funActionsUsed = 0
        workshopLevel = 1; perkEye = 1; perkTalk = 1; perkRadar = 1
        xp = 0; reputation = 4.9; worldDay = 1; bonusClaimed = false; buttonBotEnabled = false
        bannedNicknames.removeAll(); inventory.removeAll(); chats.removeAll(); dealsHistory.removeAll(); spinHistory.removeAll()
        setupDefaultBusiness(); setupContracts(); setupDefaultAi(); refreshWorld(showBanner: false); persist()
        bannerMessage = "Прогресс сброшен!"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func nowString() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: Date())
    }
}

// MARK: - Root Content View

public struct ContentView: View {
    @StateObject private var vm = LvzhShopViewModel()
    @State private var showGoogleSheet: Bool = false
    @State private var showGameAiSheet: Bool = false
    @State private var showSettingsSheet: Bool = false

    public init() {}

    public var body: some View {
        let palette = ThemePalette(mode: vm.themeMode, preset: vm.accentPreset, design: vm.designMode)

        ZStack(alignment: .bottom) {
            TabView(selection: $vm.selectedTab) {
                MarketTabView(
                    vm: vm, palette: palette,
                    showGoogleSheet: $showGoogleSheet,
                    showGameAiSheet: $showGameAiSheet,
                    showSettingsSheet: $showSettingsSheet
                )
                .tag(GameTabSelection.market)
                .tabItem { Label("Покупки", systemImage: "bag.fill") }

                StockTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.stock)
                    .tabItem { Label("Склад", systemImage: "shippingbox.fill") }

                ChatsTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.chats)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                BusinessTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.business)
                    .tabItem { Label("Бизнес", systemImage: "storefront.fill") }

                DailyRouletteTabView(
                    vm: vm, palette: palette,
                    showGameAiSheet: $showGameAiSheet,
                    showSettingsSheet: $showSettingsSheet
                )
                .tag(GameTabSelection.roulette)
                .tabItem { Label("Рулетка", systemImage: "die.face.5.fill") }
            }
            .buttonStyle(PressBounceStyle())
            .tint(palette.accent)
            .preferredColorScheme(palette.isDark ? .dark : .light)
            .transaction { $0.animation = nil }

            if vm.buttonBotEnabled {
                let tips = vm.currentButtonTips()
                if !tips.isEmpty {
                    let tip = tips[vm.buttonTipIndex % tips.count]
                    ButtonPointerBotOverlay(
                        tip: tip,
                        palette: palette,
                        onNext: { vm.nextButtonTip() },
                        onClose: { vm.toggleButtonBot() }
                    )
                    .zIndex(60)
                }
            }

            if let msg = vm.bannerMessage {
                HStack(spacing: 10) {
                    Image(systemName: "bolt.fill").foregroundColor(palette.gold)
                    Text(msg)
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(.white).lineLimit(2)
                    Spacer()
                    Button { vm.bannerMessage = nil } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
                .background(Color.black.opacity(0.92))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.mint.opacity(0.75), lineWidth: 2))
                .cornerRadius(16)
                .padding(.horizontal, 16).padding(.bottom, 60)
                .zIndex(70)
            }
        }
        .onChange(of: vm.selectedTab) { _ in
            vm.buttonTipIndex = 0
        }
        .onOpenURL { incomingURL in
            vm.handleIncomingUrl(incomingURL)
        }
        .sheet(isPresented: $showGoogleSheet) {
            EasyGoogleSignInSheet(vm: vm, palette: palette)
        }
        .sheet(isPresented: $showGameAiSheet) {
            GameOnlyAiSheetView(vm: vm, palette: palette)
        }
        .sheet(isPresented: $showSettingsSheet) {
            NavigationStack {
                SettingsContentView(vm: vm, palette: palette, showGoogleSheet: $showGoogleSheet, showGameAiSheet: $showGameAiSheet)
                    .navigationTitle("Настройки")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { showSettingsSheet = false } } }
            }
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
    }
}

// MARK: - Easy One-Tap Google Sign-In & AI Sheet

struct EasyGoogleSignInSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var quickEmail: String = ""
    @State private var errorMsg: String? = nil

    private let oneTapAccounts: [(name: String, nick: String, email: String, color: Color)] = [
        ("Максим", "maksim_lvzh", "maksim.lvzh@gmail.com", .blue),
        ("Игрок lvzh", "lvzh_pro", "player.lvzh@gmail.com", .teal),
        ("Перекуп №1", "torg_master", "torg.lvzh@gmail.com", .orange)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            GameAppIconView(palette: palette, size: 46)
                            CartoonTermLabel(
                                term: "Вход в Google в один клик",
                                meaning: "Выбери готовый профиль ниже — вводить всё вручную не обязательно. Первый вход даёт +10 000 грн.",
                                palette: palette
                            )
                        }
                        .padding(16).background(palette.card).cornerRadius(18)

                        ForEach(oneTapAccounts, id: \.email) { acc in
                            Button {
                                vm.saveRealGoogleAccount(email: acc.email, name: acc.name, nick: acc.nick)
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Circle().fill(acc.color).frame(width: 42, height: 42)
                                        .overlay(Text(String(acc.name.prefix(1))).font(.headline.bold()).foregroundColor(.white))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(acc.name).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                        Text(acc.email).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                    }
                                    Spacer()
                                    Text("Войти")
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(palette.mint).foregroundColor(.black).cornerRadius(10)
                                }
                                .padding(14).background(palette.card).cornerRadius(16)
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Или укажи только почту").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textSecondary)
                            HStack(spacing: 10) {
                                TextField("name@gmail.com", text: $quickEmail)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .foregroundColor(palette.textPrimary)
                                    .padding(12).background(palette.bg).cornerRadius(12)

                                Button("ОК") {
                                    hideKeyboard()
                                    let m = quickEmail.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard m.contains("@"), m.contains(".") else {
                                        errorMsg = "Укажи почту вида name@gmail.com"
                                        return
                                    }
                                    errorMsg = nil
                                    vm.saveRealGoogleAccount(email: m, name: "", nick: "")
                                    dismiss()
                                }
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 16).padding(.vertical, 12)
                                .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                            }
                            if let err = errorMsg {
                                Text(err).font(.system(.caption2, design: .rounded).weight(.bold)).foregroundColor(.red)
                            }
                        }
                        .padding(14).background(palette.card).cornerRadius(16)

                        if vm.googleAccount.isSignedIn {
                            Button(role: .destructive) {
                                vm.signOutGoogle()
                                dismiss()
                            } label: {
                                Text("Выйти из аккаунта")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(palette.card).cornerRadius(12)
                            }
                        }
                    }
                    .padding(18).padding(.bottom, 28)
                }
            }
            .navigationTitle("Google-аккаунт")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

struct GameOnlyAiSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss
    @State private var question: String = ""

    private let quickQuestions = [
        "1200 + 850",
        "Придумай шутку",
        "Как лучше играть?",
        "Кто ты?"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            ZStack {
                                Circle().fill(palette.mint).frame(width: 38, height: 38)
                                Image(systemName: "point.3.connected.trianglepath.dotted")
                                    .font(.system(size: 16, weight: .black)).foregroundColor(.black)
                            }
                            CartoonTermLabel(
                                term: "Нейросеть lvzh_AI",
                                meaning: "Отвечает по игре и на свободные вопросы",
                                palette: palette
                            )
                            Spacer()
                            Button("Очистить") { vm.clearAiHistory() }
                                .font(.system(.caption2, design: .rounded).weight(.bold))
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .background(palette.bg).cornerRadius(8)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(quickQuestions, id: \.self) { q in
                                    Button(q) { vm.askGameAi(q) }
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(16).background(palette.card)

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(vm.aiHistory) { msg in
                                HStack {
                                    if msg.fromUser { Spacer() }
                                    Text(msg.text)
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundColor(msg.fromUser ? .white : palette.textPrimary)
                                        .padding(13)
                                        .background(msg.fromUser ? palette.accent : palette.card)
                                        .cornerRadius(15)
                                    if !msg.fromUser { Spacer() }
                                }
                            }
                        }
                        .padding(16)
                    }
                    .scrollDismissesKeyboard(.interactively)

                    HStack(spacing: 10) {
                        TextField("Напиши вопрос...", text: $question)
                            .foregroundColor(palette.textPrimary)
                            .padding(12).background(palette.bg).cornerRadius(12)
                        Button("Готово") { hideKeyboard() }
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundColor(palette.textSecondary)
                        Button {
                            vm.askGameAi(question)
                            question = ""
                        } label: {
                            Image(systemName: "paperplane.fill").foregroundColor(.black)
                                .padding(11).background(palette.mint).clipShape(Circle())
                        }
                    }
                    .padding(14).background(palette.card)
                }
            }
            .navigationTitle("lvzh_AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

// MARK: - Market Tab

struct MarketTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool
    @Binding var showGameAiSheet: Bool
    @Binding var showSettingsSheet: Bool

    @State private var selectedListing: MarketListing? = nil
    @State private var showFilterSheet: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Button { showGoogleSheet = true } label: {
                                HStack(spacing: 6) {
                                    GameAppIconView(palette: palette, size: 30)
                                    Text(vm.googleAccount.isSignedIn ? "@\(vm.activeDisplayName)" : "Google")
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.8)
                                }
                                .padding(.horizontal, 9).padding(.vertical, 6)
                                .background(Color.white.opacity(0.18)).cornerRadius(11)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 5) {
                                    Text("lvzh_shop")
                                        .font(.system(.headline, design: .rounded).weight(.black))
                                        .foregroundColor(palette.mint).lineLimit(1)
                                    Text("Д.\(vm.worldDay)")
                                        .font(.system(.caption2, design: .rounded).weight(.black))
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(palette.gold).foregroundColor(.black).cornerRadius(5)
                                }
                                Text(formatGrn(vm.balance))
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .foregroundColor(.white).lineLimit(1)
                            }

                            Spacer(minLength: 4)

                            HStack(spacing: 6) {
                                NeuralNetworkEmblemView(palette: palette) {
                                    showGameAiSheet = true
                                    CartoonSoundEngine.shared.playSfx(.ai)
                                }
                                Button { vm.toggleButtonBot() } label: {
                                    Image(systemName: vm.buttonBotEnabled ? "hand.point.up.left.fill" : "hand.raised.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(vm.buttonBotEnabled ? .black : .white)
                                        .padding(8)
                                        .background(vm.buttonBotEnabled ? palette.gold : Color.white.opacity(0.18))
                                        .clipShape(Circle())
                                }
                                Button { showSettingsSheet = true } label: {
                                    Image(systemName: "gearshape.fill")
                                        .font(.body).foregroundColor(.white)
                                        .padding(7).background(Color.white.opacity(0.18)).clipShape(Circle())
                                }
                                Button { vm.refreshWorld() } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.caption.weight(.bold)).foregroundColor(.black)
                                        .padding(8).background(palette.gold).clipShape(Circle())
                                }
                            }
                        }

                        HStack(spacing: 8) {
                            Circle().fill(Color.green).frame(width: 8, height: 8)
                            Text("Лотов: \(vm.filteredListings.count) • В сети: \(vm.onlinePlayersCount)")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(.white.opacity(0.95)).lineLimit(1)
                            Spacer()
                            Button("Гид кнопок") { vm.toggleButtonBot() }
                                .font(.system(.caption2, design: .rounded).weight(.black))
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .background(palette.mint).foregroundColor(.black).cornerRadius(7)
                            Button("+1 000") { vm.triggerFunTrick() }
                                .font(.system(.caption2, design: .rounded).weight(.black))
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(7)
                        }

                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass").foregroundColor(palette.accent)
                            TextField("Поиск товара...", text: $vm.searchText)
                                .foregroundColor(palette.textPrimary)

                            Button { showFilterSheet = true } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                    Text("Фильтр")
                                }
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(palette.accent).foregroundColor(.white).cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 12).padding(.vertical, 9).background(palette.card).cornerRadius(13)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 14)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))

                    VStack(alignment: .leading, spacing: 8) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(BuyCategory.allCases, id: \.self) { cat in
                                    let active = (vm.selectedCategory == cat)
                                    Button {
                                        vm.selectedCategory = cat
                                        CartoonSoundEngine.shared.playSfx(.click)
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: cat.icon)
                                            Text(cat.rawValue)
                                        }
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 13).padding(.vertical, 9)
                                        .background(active ? palette.accent : palette.card)
                                        .foregroundColor(active ? .white : palette.textPrimary)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.border, lineWidth: 1.5))
                                        .cornerRadius(12)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        Text(vm.selectedCategory.shortHint)
                            .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary).lineLimit(1)
                            .padding(.horizontal, 16)
                    }
                    .padding(.top, 10)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            Button { vm.openMysteryBox() } label: {
                                Text("📦 Посылка (9 500)")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                            Button { vm.spinLuckyWheel() } label: {
                                Text("🎡 Колесо 40/60 (2 000)")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(palette.mint).foregroundColor(.black).cornerRadius(12)
                            }
                            Button { vm.onlyProfitable.toggle() } label: {
                                Text(vm.onlyProfitable ? "С плюсом ✓" : "Выгодные")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(vm.onlyProfitable ? palette.accent : palette.card)
                                    .foregroundColor(vm.onlyProfitable ? .white : palette.textPrimary).cornerRadius(12)
                            }
                            ForEach(FeedSortMode.allCases, id: \.self) { mode in
                                let active = (vm.sortMode == mode)
                                Button { vm.sortMode = mode } label: {
                                    Text(mode.rawValue)
                                        .font(.system(.caption, design: .rounded).weight(.bold))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(active ? palette.accent : palette.card)
                                        .foregroundColor(active ? .white : palette.textPrimary).cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                    }

                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(vm.filteredListings) { listing in
                                Button { selectedListing = listing } label: {
                                    HStack(alignment: .top, spacing: 14) {
                                        StudioProductArtworkView(
                                            item: listing.item, condition: listing.condition, isNewItem: listing.isNewItem,
                                            editionBadge: listing.editionBadge, hasGlareWrap: listing.isRareEdition,
                                            palette: palette, width: 92, height: 108,
                                            phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                                        )

                                        VStack(alignment: .leading, spacing: 7) {
                                            HStack(spacing: 6) {
                                                Text(listing.item.title)
                                                    .font(.system(.subheadline, design: .rounded).weight(.black))
                                                    .foregroundColor(palette.textPrimary).lineLimit(1).minimumScaleFactor(0.85)
                                                if listing.isHotDeal {
                                                    Text("ВЫГОДА")
                                                        .font(.system(size: 8.5, weight: .black, design: .rounded))
                                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                                        .background(palette.gold).foregroundColor(.black).cornerRadius(5)
                                                }
                                            }

                                            Text("\(listing.item.spec)")
                                                .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary).lineLimit(1)

                                            HStack(spacing: 8) {
                                                Text(formatGrn(listing.askPrice))
                                                    .font(.system(.caption, design: .rounded).weight(.black))
                                                    .padding(.horizontal, 9).padding(.vertical, 4)
                                                    .background(listing.priceTagTheme.bg)
                                                    .foregroundColor(listing.priceTagTheme.fg)
                                                    .cornerRadius(8)

                                                let p = vm.estimatedNetProfit(for: listing)
                                                Text(p >= 0 ? "+\(formatGrn(p))" : formatGrn(p))
                                                    .font(.system(.caption2, design: .rounded).weight(.black))
                                                    .padding(.horizontal, 7).padding(.vertical, 4)
                                                    .background(p >= 0 ? Color.green.opacity(0.22) : Color.red.opacity(0.18))
                                                    .foregroundColor(p >= 0 ? Color(red: 0.16, green: 0.88, blue: 0.48) : Color(red: 0.98, green: 0.36, blue: 0.42))
                                                    .cornerRadius(7)
                                            }

                                            Text("\(listing.isNewItem ? "Новый" : "Б/у") • \(listing.condition.rawValue)")
                                                .font(.system(.caption, design: .rounded).weight(.bold))
                                                .foregroundColor(listing.condition.badgeColor).lineLimit(1)

                                            Text(listing.condition.plainExplanation)
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundColor(palette.textSecondary).lineLimit(2)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .padding(14).background(palette.card)
                                    .overlay(RoundedRectangle(cornerRadius: 17).stroke(palette.border, lineWidth: 2))
                                    .cornerRadius(17)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 8).padding(.bottom, 28)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedListing) { listing in
                ListingDetailSheet(vm: vm, listing: listing, palette: palette)
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheetView(vm: vm, palette: palette)
            }
        }
        .transaction { $0.animation = nil }
    }
}

struct FilterSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        CartoonTermLabel(term: "Состояние товара", meaning: "Новый — из коробки; Б/у — с рук", palette: palette)
                        Picker("Состояние", selection: $vm.conditionFilter) {
                            ForEach(ItemConditionState.allCases, id: \.self) { st in Text(st.rawValue).tag(st) }
                        }.pickerStyle(.segmented)

                        Toggle("Только редкие", isOn: $vm.onlyRareDeals)
                            .font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)

                        Text("Цена от и до (грн)").font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                        HStack(spacing: 12) {
                            TextField("От", text: $vm.minPriceFilterText)
                                .keyboardType(.numberPad)
                                .foregroundColor(palette.textPrimary).padding(12).background(palette.card).cornerRadius(12)
                            TextField("До", text: $vm.maxPriceFilterText)
                                .keyboardType(.numberPad)
                                .foregroundColor(palette.textPrimary).padding(12).background(palette.card).cornerRadius(12)
                        }

                        HStack(spacing: 12) {
                            Button("Сбросить") { vm.resetFilters() }
                                .font(.system(.subheadline, design: .rounded).weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(palette.card).cornerRadius(12)
                            Button("Применить") { hideKeyboard(); dismiss() }
                                .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Фильтр")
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

    private var current: MarketListing { vm.listings.first(where: { $0.id == listing.id }) ?? listing }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 14) {
                            StudioProductArtworkView(
                                item: current.item, condition: current.condition, isNewItem: current.isNewItem,
                                editionBadge: current.editionBadge, hasGlareWrap: true, palette: palette, width: 106, height: 122,
                                zoomed: zoomPhoto, phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                            )
                            VStack(alignment: .leading, spacing: 7) {
                                Text(current.item.title)
                                    .font(.system(.title3, design: .rounded).weight(.black))
                                    .foregroundColor(palette.textPrimary).lineLimit(2)
                                Text(formatGrn(current.askPrice))
                                    .font(.system(.headline, design: .rounded).weight(.black))
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(current.priceTagTheme.bg).foregroundColor(current.priceTagTheme.fg).cornerRadius(8)
                                let est = vm.estimatedNetProfit(for: current)
                                Text("Выгода: \(est >= 0 ? "+" : "")\(formatGrn(est))")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .foregroundColor(est >= 0 ? palette.mint : palette.textSecondary)
                                Button("Сменить цвет ценника") { vm.rerollListingPriceTag(listingId: current.id) }
                                    .font(.system(.caption, design: .rounded).weight(.bold)).padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(palette.card).cornerRadius(8)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            CartoonTermLabel(term: "Состояние и описание", meaning: current.condition.plainExplanation, palette: palette)
                            Text(current.storyDetail).font(.system(.caption, design: .rounded)).foregroundColor(palette.textPrimary)
                        }
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                        VStack(alignment: .leading, spacing: 10) {
                            CartoonTermLabel(term: "Доставка (\(formatGrn(vm.currentDeliveryFee)))", meaning: "Куда привезти покупку", palette: palette)
                            Picker("Город", selection: $vm.selectedCity) {
                                ForEach(vm.cities, id: \.self) { Text($0).tag($0) }
                            }.pickerStyle(.segmented)
                            Picker("Отделение", selection: $vm.selectedBranch) {
                                ForEach(vm.branches, id: \.self) { Text($0).tag($0) }
                            }
                        }
                        .padding(16).background(palette.card).cornerRadius(16)

                        HStack(spacing: 12) {
                            Button { vm.inspectListing(current.id) } label: {
                                Text(current.isChecked ? "Проверено ✓" : "Осмотр (250)")
                                    .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                            Button { vm.openSellerChat(for: current); dismiss() } label: {
                                Text("Торг в чате")
                                    .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                            }
                        }

                        Button { vm.buyListing(current, price: current.askPrice); dismiss() } label: {
                            Text("Купить за \(formatGrn(current.askPrice + vm.currentDeliveryFee))")
                                .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 15)
                                .background(Color.black).foregroundColor(palette.mint).cornerRadius(14)
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Товар")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

// MARK: - Stock Tab

struct StockTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Мастерская ур. \(vm.workshopLevel)")
                                    .font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Баланс: \(formatGrn(vm.balance))")
                                    .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button { vm.upgradeWorkshop() } label: {
                                Text("Апгрейд (\(formatGrn(vm.workshopLevel * 4000)))")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 12).padding(.vertical, 10)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(11)
                            }
                        }
                        .padding(16)
                        .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(18)

                        if vm.inventory.isEmpty {
                            Text("Склад пока пуст. Купи товар в «Покупках» или открой посылку.")
                                .font(.system(.subheadline, design: .rounded)).foregroundColor(palette.textSecondary)
                                .padding(24).frame(maxWidth: .infinity).background(palette.card).cornerRadius(16)
                        } else {
                            ForEach(vm.inventory) { lot in
                                StockLotCard(vm: vm, lot: lot, palette: palette)
                            }
                        }
                    }
                    .padding(18).padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Склад")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { vm.toggleButtonBot() } label: {
                        Image(systemName: "hand.point.up.left.fill").foregroundColor(palette.gold)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralNetworkEmblemView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
            }
        }
        .transaction { $0.animation = nil }
    }
}

struct StockLotCard: View {
    @ObservedObject var vm: LvzhShopViewModel
    let lot: InventoryLot
    let palette: ThemePalette
    @State private var priceText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                StudioProductArtworkView(
                    item: lot.item, condition: lot.condition, isNewItem: lot.isNewItem,
                    editionBadge: lot.editionBadge, hasGlareWrap: lot.hasGlareWrap,
                    palette: palette, width: 86, height: 100,
                    phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                )
                VStack(alignment: .leading, spacing: 5) {
                    Text(lot.item.title).font(.system(.headline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                    Text("Вложено: \(formatGrn(lot.totalInvested))").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                    Text("Оценка сейчас: ~\(formatGrn(lot.currentValue))").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.accent)
                    let diff = lot.refurbishedValue - lot.totalInvested
                    Text("После ребилда: ~\(formatGrn(lot.refurbishedValue)) (\(diff >= 0 ? "+" : "")\(formatGrn(diff)))")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(diff >= 0 ? palette.mint : palette.textSecondary)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    Button { vm.toggleGlareWrap(lot.id) } label: {
                        Text(lot.hasGlareWrap ? "Блик ✓" : "Блик (350)")
                            .font(.system(.caption, design: .rounded).weight(.black))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(palette.mint).foregroundColor(.black).cornerRadius(10)
                    }
                    let rep = vm.effectiveRepairCost(for: lot.condition)
                    if rep > 0 {
                        Button { vm.repairLot(lot.id) } label: {
                            Text("Ремонт (\(rep))").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.hasBatterySwap {
                        Button { vm.swapBattery(lot.id) } label: {
                            Text("Батарея (550)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isPolished {
                        Button { vm.polishLot(lot.id) } label: {
                            Text("Чистка (300)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
                        }
                    }
                    Button { vm.quickFlipLot(lot.id) } label: {
                        Text("Продать быстро").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("Цена продажи", text: $priceText)
                    .keyboardType(.numberPad)
                    .foregroundColor(palette.textPrimary).padding(12).background(palette.bg).cornerRadius(11)
                    .onAppear { if priceText.isEmpty { priceText = "\(lot.currentValue)" } }
                Button("Готово") { hideKeyboard() }
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundColor(palette.textSecondary)
                Button("В чат на продажу") {
                    hideKeyboard()
                    let p = Int(priceText) ?? lot.currentValue
                    vm.listLotForSale(lot.id, price: max(800, p))
                }
                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 13).padding(.vertical, 12).background(palette.accent).foregroundColor(.white).cornerRadius(11)
            }
        }
        .padding(16).background(palette.card).overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.border, lineWidth: 2)).cornerRadius(18)
    }
}

// MARK: - Simplified Chats Tab

struct ChatsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(spacing: 12) {
                        if vm.chats.isEmpty {
                            Text("Чатов пока нет. Выбери товар в «Покупках» или выставь вещь со «Склада».")
                                .font(.system(.subheadline, design: .rounded)).foregroundColor(palette.textSecondary)
                                .padding(24).frame(maxWidth: .infinity).background(palette.card).cornerRadius(16)
                        } else {
                            ForEach(vm.chats) { session in
                                NavigationLink {
                                    ChatRoomView(vm: vm, chatId: session.id, palette: palette, showGameAiSheet: $showGameAiSheet)
                                } label: {
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(session.isScammer ? Color.red : palette.accent)
                                            .frame(width: 44, height: 44)
                                            .overlay(
                                                Text(String(session.partnerName.prefix(2)).uppercased())
                                                    .font(.system(.caption, design: .rounded).weight(.black))
                                                    .foregroundColor(.white)
                                            )

                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Text("@\(session.partnerName)")
                                                    .font(.system(.subheadline, design: .rounded).weight(.black))
                                                    .foregroundColor(palette.textPrimary)
                                                Spacer()
                                                Text(session.isClosed ? "Закрыто" : formatGrn(session.currentOffer))
                                                    .font(.system(.caption, design: .rounded).weight(.black))
                                                    .foregroundColor(session.isClosed ? palette.textSecondary : palette.mint)
                                            }
                                            Text(session.title)
                                                .font(.system(.caption, design: .rounded).weight(.bold))
                                                .foregroundColor(palette.accent).lineLimit(1)
                                            Text(session.messages.last?.text ?? "")
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundColor(palette.textSecondary).lineLimit(1)
                                        }
                                    }
                                    .padding(14).background(palette.card).cornerRadius(16)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16).padding(.bottom, 28)
                }
            }
            .navigationTitle("Чаты")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { vm.toggleButtonBot() } label: {
                        Image(systemName: "hand.point.up.left.fill").foregroundColor(palette.gold)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralNetworkEmblemView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
                if vm.chats.contains(where: { $0.isClosed }) {
                    ToolbarItem(placement: .topBarTrailing) { Button("Очистить") { vm.clearClosedChats() } }
                }
            }
        }
        .transaction { $0.animation = nil }
    }
}

struct ChatRoomView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let chatId: UUID
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @State private var draft: String = ""

    private var chat: ChatSession? { vm.chats.first(where: { $0.id == chatId }) }

    var body: some View {
        ZStack {
            BackgroundStripesView(palette: palette)

            VStack(spacing: 0) {
                if let chat = chat {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("@\(chat.partnerName)")
                                .font(.system(.subheadline, design: .rounded).weight(.black))
                                .foregroundColor(palette.textPrimary)
                            Text("Цена: \(formatGrn(chat.currentOffer))")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(palette.mint)
                        }
                        Spacer()
                        if !chat.isClosed {
                            Button("Сделка") { vm.completeDeal(in: chatId) }
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(10)

                            Button("Бан") { vm.reportScammer(in: chatId) }
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .background(Color.red.opacity(0.22)).foregroundColor(.red).cornerRadius(10)
                        }
                    }
                    .padding(14).background(palette.card)

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(chat.messages) { msg in
                                HStack(alignment: .bottom) {
                                    if msg.isFromUser { Spacer() }
                                    VStack(alignment: msg.isFromUser ? .trailing : .leading, spacing: 4) {
                                        Text(msg.text).font(.system(.subheadline, design: .rounded)).foregroundColor(msg.isFromUser ? .white : palette.textPrimary)
                                        Text(msg.time).font(.system(size: 10, design: .rounded)).foregroundColor(msg.isFromUser ? .white.opacity(0.75) : palette.textSecondary)
                                    }
                                    .padding(12).background(msg.isFromUser ? palette.accent : palette.card).cornerRadius(14)
                                    if !msg.isFromUser { Spacer() }
                                }
                            }
                        }
                        .padding(16)
                    }
                    .scrollDismissesKeyboard(.interactively)

                    if !chat.isClosed {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 9) {
                                ForEach(["-500 грн", "+500 грн", "Скидку?", "Состояние?", "Привет"], id: \.self) { label in
                                    Button {
                                        switch label {
                                        case "-500 грн": vm.adjustOffer(in: chatId, delta: -500)
                                        case "+500 грн": vm.adjustOffer(in: chatId, delta: 500)
                                        default: vm.sendMessage(in: chatId, text: label)
                                        }
                                    } label: {
                                        Text(label).font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                    }
                                }
                            }
                            .padding(.horizontal, 16).padding(.vertical, 8)
                        }
                    }

                    HStack(spacing: 10) {
                        TextField("Сообщение...", text: $draft)
                            .foregroundColor(palette.textPrimary).padding(11).background(palette.bg).cornerRadius(12)
                        Button("Готово") { hideKeyboard() }
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundColor(palette.textSecondary)
                        Button {
                            vm.sendMessage(in: chatId, text: draft)
                            draft = ""
                        } label: {
                            Image(systemName: "paperplane.fill").foregroundColor(.white).padding(11).background(palette.accent).clipShape(Circle())
                        }
                    }
                    .padding(12).background(palette.card)
                }
            }
        }
        .navigationTitle(chat?.title ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NeuralNetworkEmblemView(palette: palette) {
                    showGameAiSheet = true
                    CartoonSoundEngine.shared.playSfx(.ai)
                }
            }
        }
    }
}

// MARK: - Simplified Business & Leaders Tab

struct BusinessTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @State private var branchRenameDrafts: [UUID: String] = [:]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(spacing: 16) {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Касса: \(formatGrn(vm.businessPendingTotal))")
                                    .font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text(vm.marketEvent.rawValue)
                                    .font(.system(.caption, design: .rounded)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button { vm.collectBusinessCash() } label: {
                                Text("Забрать")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 14).padding(.vertical, 10)
                                    .background(palette.gold).foregroundColor(.black).cornerRadius(10)
                            }
                        }
                        .padding(16)
                        .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .cornerRadius(18)

                        ForEach(vm.businessBranches) { branch in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(branch.name)
                                        .font(.system(.subheadline, design: .rounded).weight(.black))
                                        .foregroundColor(palette.textPrimary)
                                    Spacer()
                                    Text(branch.isOpen ? "Ур. \(branch.level) • +\(formatGrn(branch.dailyIncome))/д" : "Закрыто")
                                        .font(.system(.caption2, design: .rounded).weight(.black))
                                        .foregroundColor(branch.isOpen ? palette.mint : palette.textSecondary)
                                }
                                Text(branch.whatItDoes)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(palette.textSecondary)

                                if branch.isOpen {
                                    HStack(spacing: 8) {
                                        TextField("Название точки", text: Binding(
                                            get: { branchRenameDrafts[branch.id] ?? "" },
                                            set: { branchRenameDrafts[branch.id] = $0 }
                                        ))
                                        .font(.system(.caption, design: .rounded)).foregroundColor(palette.textPrimary)
                                        .padding(.horizontal, 10).padding(.vertical, 8).background(palette.bg).cornerRadius(9)

                                        Button("Ок") {
                                            hideKeyboard()
                                            let n = branchRenameDrafts[branch.id] ?? ""
                                            vm.renameBusinessBranch(branch.id, newName: n)
                                            branchRenameDrafts[branch.id] = ""
                                        }
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 12).padding(.vertical, 8).background(palette.mint).foregroundColor(.black).cornerRadius(9)
                                    }

                                    HStack(spacing: 8) {
                                        Button { vm.upgradeBusinessBranch(branch.id) } label: {
                                            Text("Ур. (\(branch.level * 7000))").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.accent).foregroundColor(.white).cornerRadius(9)
                                        }
                                        Button { vm.hireBranchStaff(branch.id) } label: {
                                            Text("Штат (3500)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.mint).foregroundColor(.black).cornerRadius(9)
                                        }
                                        Button { vm.boostBranchAds(branch.id) } label: {
                                            Text("Реклама (3000)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                                        }
                                    }
                                } else {
                                    Button { vm.openBusinessBranch(branch.id) } label: {
                                        Text("Открыть за 14 000 грн (+\(formatGrn(branch.dailyIncome))/день)")
                                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                                    }
                                }
                            }
                            .padding(14).background(palette.card).cornerRadius(16)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Сейф и займ").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                            Text("Сейф: \(formatGrn(vm.safeVault)) • Долг: \(formatGrn(vm.debtAmount))")
                                .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                            HStack(spacing: 8) {
                                Button { vm.moveToSafe(amount: 5000) } label: {
                                    Text("В сейф 5 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                                }
                                Button { vm.withdrawFromSafe(amount: 5000) } label: {
                                    Text("Снять 5 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).foregroundColor(palette.textPrimary).cornerRadius(10)
                                }
                                if vm.debtAmount == 0 {
                                    Button { vm.takeLoan() } label: {
                                        Text("Займ 15 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                    }
                                } else {
                                    Button { vm.repayLoan() } label: {
                                        Text("Вернуть").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding(14).background(palette.card).cornerRadius(16)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Топ игроков").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                            ForEach(vm.leaderboard) { entry in
                                HStack {
                                    Text("#\(entry.rank)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(entry.rank <= 3 ? palette.gold : palette.textSecondary).frame(width: 28)
                                    Text(entry.nickname).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(entry.isPlayer ? palette.mint : palette.textPrimary)
                                    Spacer()
                                    Text(formatGrn(entry.capital)).font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                }
                                .padding(10).background(entry.isPlayer ? palette.accent.opacity(0.18) : palette.bg).cornerRadius(10)
                            }
                        }
                        .padding(14).background(palette.card).cornerRadius(16)
                    }
                    .padding(16).padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Бизнес")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { vm.toggleButtonBot() } label: {
                        Image(systemName: "hand.point.up.left.fill").foregroundColor(palette.gold)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralNetworkEmblemView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
            }
        }
        .transaction { $0.animation = nil }
    }
}

// MARK: - Daily Roulette Tab (40% / 60%)

struct DailyRouletteTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @Binding var showSettingsSheet: Bool

    @State private var resultTitle: String = "Рулетка 40% / 60%"
    @State private var resultDesc: String = "40% шанс выиграть, 60% — проигрыш ставки 2 000 грн"

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)

                ScrollView {
                    VStack(spacing: 16) {
                        HStack(spacing: 10) {
                            GameAppIconView(palette: palette, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Рулетка (40% / 60%)")
                                    .font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Баланс: \(formatGrn(vm.balance)) • День \(vm.worldDay)")
                                    .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button { vm.toggleButtonBot() } label: {
                                Image(systemName: "hand.point.up.left.fill").foregroundColor(palette.gold)
                                    .padding(7).background(Color.white.opacity(0.16)).clipShape(Circle())
                            }
                            NeuralNetworkEmblemView(palette: palette) {
                                showGameAiSheet = true
                                CartoonSoundEngine.shared.playSfx(.ai)
                            }
                            Button { showSettingsSheet = true } label: {
                                Image(systemName: "gearshape.fill").foregroundColor(.white)
                                    .padding(7).background(Color.white.opacity(0.16)).clipShape(Circle())
                            }
                        }
                        .padding(16)
                        .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .cornerRadius(18)

                        VStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(AngularGradient(colors: [palette.accent, palette.gold, palette.mint, Color.pink, Color.cyan, palette.accent], center: .center))
                                    .frame(width: 142, height: 142)
                                Circle()
                                    .fill(palette.card)
                                    .frame(width: 78, height: 78)
                                    .overlay(
                                        VStack(spacing: 2) {
                                            Text("40 / 60").font(.system(.caption2, design: .rounded).weight(.black)).foregroundColor(palette.accent)
                                            Text("LVZH").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                        }
                                    )
                            }

                            Text(resultTitle).font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary).multilineTextAlignment(.center)
                            Text(resultDesc).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary).multilineTextAlignment(.center)

                            let canDaily = vm.dailyRouletteClaimedDay != vm.worldDay

                            HStack(spacing: 12) {
                                Button {
                                    CartoonSoundEngine.shared.playSfx(.spin)
                                    if canDaily {
                                        vm.dailyRouletteClaimedDay = vm.worldDay
                                        vm.rouletteStreak += 1
                                        let res = vm.spinLuckyWheel(extraBonus: 2000, labelPrefix: "Ежедневный")
                                        resultTitle = res.title
                                        resultDesc = res.desc
                                    } else {
                                        let res = vm.spinLuckyWheel(extraBonus: 0, labelPrefix: "Колесо")
                                        resultTitle = res.title
                                        resultDesc = res.desc
                                    }
                                } label: {
                                    Text(canDaily ? "Ежедневный" : "Ежедневный ✓")
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                                        .background(canDaily ? palette.mint : palette.elevatedCard)
                                        .foregroundColor(canDaily ? .black : palette.textSecondary)
                                        .cornerRadius(12)
                                }

                                Button {
                                    CartoonSoundEngine.shared.playSfx(.spin)
                                    let res = vm.spinLuckyWheel(extraBonus: 0, labelPrefix: "Колесо")
                                    resultTitle = res.title
                                    resultDesc = res.desc
                                } label: {
                                    Text("Крутить (2 000)")
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                                        .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                                }
                            }
                        }
                        .padding(18).background(palette.card).overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.border, lineWidth: 2)).cornerRadius(18)

                        VStack(alignment: .leading, spacing: 11) {
                            CartoonTermLabel(term: "Фоновая мелодия", meaning: vm.musicTrack.hint, palette: palette)
                            Picker("Мелодия", selection: $vm.musicTrack) {
                                ForEach(MusicTrack.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
                            }.pickerStyle(.segmented)
                            .onChange(of: vm.musicTrack) { _ in vm.syncAudioSettings() }
                        }
                        .padding(16).background(palette.card).cornerRadius(18)

                        if !vm.spinHistory.isEmpty {
                            VStack(alignment: .leading, spacing: 11) {
                                Text("История прокрутов").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                ForEach(vm.spinHistory.prefix(5)) { item in
                                    HStack {
                                        Text("\(item.prizeTitle) (\(item.dayLabel))").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                        Spacer()
                                        Text(item.rewardText).font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(item.rewardText.hasPrefix("+") ? palette.accent : .red)
                                    }
                                    .padding(11).background(palette.bg).cornerRadius(11)
                                }
                            }
                            .padding(16).background(palette.card).cornerRadius(18)
                        }
                    }
                    .padding(18).padding(.bottom, 28)
                }
            }
            .navigationTitle("Рулетка")
        }
        .transaction { $0.animation = nil }
    }
}

// MARK: - Settings View

struct SettingsContentView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool
    @Binding var showGameAiSheet: Bool

    var body: some View {
        ZStack {
            BackgroundStripesView(palette: palette)

            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            GameAppIconView(palette: palette, size: 46)
                            CartoonTermLabel(
                                term: "Профиль и Google",
                                meaning: "Быстрый вход в один клик и бонус +10 000 грн",
                                palette: palette
                            )
                        }
                        HStack(spacing: 12) {
                            Circle().fill(Color.fromHex(vm.googleAccount.badgeColorHex)).frame(width: 42, height: 42)
                                .overlay(Text(vm.googleAccount.avatarInitials).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(.white))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("@\(vm.activeDisplayName)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                Text(vm.googleAccount.email).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                            }
                            Spacer()
                            Button("Google") { showGoogleSheet = true }
                                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }

                        Button { vm.toggleButtonBot() } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "hand.point.up.left.fill")
                                Text(vm.buttonBotEnabled ? "Бот-указчик включён ✓" : "Включить бота на каждую кнопку")
                            }
                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                        }

                        Button { showGameAiSheet = true; CartoonSoundEngine.shared.playSfx(.ai) } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "point.3.connected.trianglepath.dotted")
                                Text("Открыть lvzh_AI")
                            }
                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.mint).foregroundColor(.black).cornerRadius(12)
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 13) {
                        CartoonTermLabel(term: "Яркость, цвета и звук", meaning: "Настрой тему, акценты и мелодии", palette: palette)

                        Picker("Режим дизайна", selection: $vm.designMode) {
                            ForEach(DesignStyleMode.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.designMode) { _ in vm.persist() }

                        Picker("Тема", selection: $vm.themeMode) {
                            ForEach(AppThemeMode.allCases, id: \.self) { m in Text(m.rawValue).tag(m) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.themeMode) { _ in vm.persist() }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 9) {
                                ForEach(CartoonAccentPreset.allCases, id: \.self) { p in
                                    let active = (vm.accentPreset == p)
                                    Button(p.rawValue) { vm.accentPreset = p; vm.persist(); CartoonSoundEngine.shared.playSfx(.click) }
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 11).padding(.vertical, 8)
                                        .background(active ? palette.accent : palette.bg)
                                        .foregroundColor(active ? .white : palette.textPrimary)
                                        .cornerRadius(10)
                                }
                            }
                        }

                        Picker("Мелодия", selection: $vm.musicTrack) {
                            ForEach(MusicTrack.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.musicTrack) { _ in vm.syncAudioSettings() }

                        Toggle("Музыка в фоне", isOn: $vm.musicEnabled)
                            .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                            .onChange(of: vm.musicEnabled) { _ in vm.syncAudioSettings() }

                        Toggle("Звуковые эффекты", isOn: $vm.soundEffectsEnabled)
                            .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                            .onChange(of: vm.soundEffectsEnabled) { _ in vm.syncAudioSettings() }

                        Toggle("Яркие экраны", isOn: $vm.phoneAnimationsEnabled)
                            .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                            .onChange(of: vm.phoneAnimationsEnabled) { _ in vm.persist() }

                        if !vm.bonusClaimed {
                            Button { vm.claimLvzhDrop() } label: {
                                Text("Забрать бонус от lvzh (+8 000 грн)").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("О приложении").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        Text("Создатели: @\(vm.activeDisplayName) и Максим").font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.accent)
                        Text("Версия 1.1").font(.system(.caption, design: .rounded).weight(.semibold)).foregroundColor(palette.textSecondary)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(18)

                    Button(role: .destructive) { vm.resetGame() } label: {
                        Text("Сбросить прогресс").font(.system(.caption, design: .rounded).weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 14).background(palette.card).cornerRadius(12)
                    }
                }
                .padding(18).padding(.bottom, 28)
            }
        }
    }
}

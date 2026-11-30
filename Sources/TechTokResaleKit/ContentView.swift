import SwiftUI
import AVFoundation

// MARK: - Formatting & Helpers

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

private func roundToHundreds(_ value: Int, minFloor: Int = 500) -> Int {
    let rounded = Int((Double(value) / 100.0).rounded()) * 100
    return max(minFloor, rounded)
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
        case "+": return formatNumberClean(a + b)
        case "-": return formatNumberClean(a - b)
        case "*": return formatNumberClean(a * b)
        case "/":
            if b != 0 {
                return formatNumberClean(a / b)
            }
        default: break
        }
    }
    return nil
}

private func formatNumberClean(_ val: Double) -> String {
    if abs(val.rounded() - val) < 0.0001 {
        return "\(Int(val.rounded()))"
    }
    return String(format: "%.2f", val)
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
            return "Будет \(mathAns). Нужен расчёт по закупке, ремонту или сюжету в lvzh_shop?"
        } else {
            return "Посчитал — \(mathAns). По «\(contextTitle)» сейчас цена \(formatGrn(offer))."
        }
    }

    if isScammer && !isAiAssistant {
        if low.contains("кто") || low.contains("ты") {
            return "Некогда болтать, «\(contextTitle)» забирают за \(formatGrn(offer)). Решай быстрее, пока не ушло."
        }
        return "Давай без лишних слов: \(formatGrn(offer)) прямо сейчас — и оформляем «\(contextTitle)»."
    }

    if isAiAssistant {
        if low.contains("создател") || low.contains("кто сделал") || low.contains("автор") || low.contains("максим") {
            return "Над lvzh_shop работали @\(playerName) и Максим. Спрашивай про сюжет, сложную экономику, ремонт или на любую обычную тему."
        }
        if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("йо") {
            return "Привет! Я lvzh_AI. Подскажу, как раскрутиться с мелочи, пройти сюжет или отвечу на обычный вопрос."
        }
        if low.contains("шут") || low.contains("прикол") || low.contains("анекдот") {
            return "Заходит начинающий перекуп с 6 500 грн в кармане, видит уценённый телефон и говорит: «Скинь ещё 500, мне на зарядку и сюжет»."
        }
        if low.contains("как играт") || low.contains("совет") || low.contains("стратег") || low.contains("бизнес") || low.contains("сюжет") {
            return "Стартовый капитал небольшой: бери дешёвые лоты с плюсом после ремонта и доставки, не переплачивай в торге и двигайся по главам сюжета."
        }
        if low.contains("небо") {
            return "Небо голубое из-за рэлеевского рассеяния солнечного света в атмосфере: короткие синие волны рассеиваются сильнее длинных красных."
        }
        if low.contains("ты кто") || low.contains("кто ты") {
            return "Я твой помощник lvzh_AI внутри lvzh_shop. Помогаю с расчётами, сюжетом и отвечаю на разные вопросы."
        }
        return "Понял тебя! Уточни вопрос по «\(trimmed)» — отвечу коротко и по делу."
    }

    if low.contains("ты кто") || low.contains("кто ты") {
        return "Я по «\(contextTitle)» на связи. Сейчас ориентир по цене — \(formatGrn(offer)). Торгуемся или берёшь?"
    }
    if low.contains("как дела") || low.contains("как сам") || low.contains("чо как") || low.contains("чё как") {
        return "Всё в норме, держу «\(contextTitle)» за \(formatGrn(offer)). Как тебе вариант?"
    }
    if low.contains("нет") || low.contains("неа") || low.contains("не хочу") || low.contains("дорого") {
        let lowerOffer = roundToHundreds(Int(Double(offer) * 0.94), minFloor: 500)
        return "Понял, тогда могу предложить \(formatGrn(lowerOffer)) за «\(contextTitle)». Так устроит?"
    }
    if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("цена") || low.contains("сколько") {
        let nextOffer = roundToHundreds(Int(Double(offer) * 0.95), minFloor: 500)
        return "Могу уступить до \(formatGrn(nextOffer)) за «\(contextTitle)». Подходит?"
    }
    if low.contains("состоян") || low.contains("батаре") || low.contains("экран") || low.contains("дефект") || low.contains("работает") {
        return "По «\(contextTitle)» всё честно: состояние как указано в лоте, можно довести на складе."
    }
    if low.contains("достав") || low.contains("город") || low.contains("отправ") || low.contains("почт") {
        return "Отправим в \(city) через \(branch)."
    }
    if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("добрый") {
        return "Привет! Обсуждаем «\(contextTitle)» за \(formatGrn(offer)). Что скажешь?"
    }
    if low.contains("да") || low.contains("ок") || low.contains("окей") || low.contains("договорились") || low.contains("беру") || low.contains("норм") || low.contains("дава") {
        return "Договорились! Фиксируем \(formatGrn(offer)) за «\(contextTitle)» и жмём «Сделка»."
    }

    return "Понял! По «\(contextTitle)» сейчас цена \(formatGrn(offer)) — напиши, если хочешь поторговаться или закрыть сделку."
}

// MARK: - Button Pointer Bot Guide (Mandatory Onboarding + Interactive Button Guide)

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
    public let actionButtonTitle: String
    public let targetTab: GameTabSelection?
    public let buyFirstPhoneAction: Bool
    public let finishOnboardingAction: Bool
}

struct ButtonPointerBotOverlay: View {
    let tip: ButtonGuideTip
    let palette: ThemePalette
    let isOnboarding: Bool
    let stepIndex: Int
    let totalSteps: Int
    let onPrimaryAction: () -> Void
    let onSkipOrClose: () -> Void

    @State private var pulse: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let targetX = max(44, min(w - 44, w * tip.xFraction))
            let targetY = max(68, min(h - 150, h * tip.yFraction))

            let placeCardBelow = targetY < h * 0.45
            let cardY = placeCardBelow
                ? min(h - 215, targetY + 92)
                : max(125, targetY - 178)

            ZStack {
                // Слегка прозрачный фон, чтобы интерфейс игры был хорошо виден
                Color.black.opacity(isOnboarding ? 0.16 : 0.22)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                // Точка наводки и палец бота на конкретную кнопку
                ZStack {
                    Circle()
                        .stroke(palette.gold, lineWidth: 3)
                        .frame(width: pulse ? 54 : 38, height: pulse ? 54 : 38)
                        .opacity(pulse ? 0.35 : 0.95)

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
                        .shadow(color: .black.opacity(0.75), radius: 4, x: 0, y: 2)
                        .offset(fingerOffset(for: tip.direction, pulse: pulse))
                }
                .position(x: targetX, y: targetY)
                .allowsHitTesting(false)

                // Полупрозрачная карточка бота-помощника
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
                                .frame(width: 38, height: 38)
                            Text("AI")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundColor(.black)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(isOnboarding ? "ПОМОЩНИК • ШАГ \(stepIndex + 1)/\(totalSteps)" : "ПОДСКАЗКА ПО КНОПКЕ")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundColor(palette.mint)
                            Text(tip.buttonName)
                                .font(.system(.subheadline, design: .rounded).weight(.black))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }

                        Spacer()

                        if !isOnboarding {
                            Button {
                                onSkipOrClose()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }

                    Text(tip.explanation)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundColor(.white.opacity(0.96))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        if isOnboarding {
                            Button {
                                onSkipOrClose()
                            } label: {
                                Text("Пропустить")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 11).padding(.vertical, 8)
                                    .background(Color.white.opacity(0.16))
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }

                        Spacer()

                        Button {
                            onPrimaryAction()
                        } label: {
                            HStack(spacing: 6) {
                                Text(tip.actionButtonTitle)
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
                        colors: [palette.headerTop.opacity(0.90), palette.headerBottom.opacity(0.90)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(palette.mint.opacity(0.85), lineWidth: 2)
                )
                .cornerRadius(18)
                .shadow(color: .black.opacity(0.38), radius: 10, x: 0, y: 5)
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
        case .upLeft: return CGSize(width: -5, height: 18 + delta)
        case .upRight: return CGSize(width: 5, height: 18 + delta)
        case .downLeft: return CGSize(width: -5, height: -18 - delta)
        case .downRight: return CGSize(width: 5, height: -18 - delta)
        case .center: return CGSize(width: 8, height: 16 + delta)
        }
    }
}

// MARK: - Background Styles & Glare Styles

public enum BackgroundStripeStyle: String, CaseIterable, Codable, Sendable {
    case diagonal = "Полосы"
    case waves = "Волны"
    case grid = "Сетка"
    case minimal = "Чистый фон"

    var hint: String { "Узор фона на экранах игры" }
}

public enum GlareEffectStyle: String, CaseIterable, Codable, Sendable {
    case classic = "Классика"
    case prism = "Призма"
    case neonBeam = "Неон-луч"
    case soft = "Мягкий"

    var hint: String { "Стиль бликов на карточках и товарах" }
}

struct BackgroundStripesView: View {
    let palette: ThemePalette
    var style: BackgroundStripeStyle = .diagonal

    var body: some View {
        GeometryReader { geo in
            ZStack {
                palette.bg.ignoresSafeArea()

                switch style {
                case .diagonal:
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

                case .waves:
                    ForEach(0..<5, id: \.self) { idx in
                        let yPos = CGFloat(idx) * 160 + 60
                        Capsule()
                            .fill(idx % 2 == 0 ? palette.accent.opacity(0.12) : palette.mint.opacity(0.12))
                            .frame(width: geo.size.width * 1.2, height: 54)
                            .offset(x: idx % 2 == 0 ? -24 : 24, y: yPos - geo.size.height * 0.45)
                    }

                case .grid:
                    VStack(spacing: 48) {
                        ForEach(0..<12, id: \.self) { _ in
                            HStack(spacing: 48) {
                                ForEach(0..<7, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(palette.textPrimary.opacity(0.08), lineWidth: 1)
                                        .frame(width: 36, height: 36)
                                }
                            }
                        }
                    }

                case .minimal:
                    Circle()
                        .fill(palette.accent.opacity(0.10))
                        .frame(width: 280, height: 280)
                        .offset(x: geo.size.width * 0.3, y: -geo.size.height * 0.25)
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
    var style: GlareEffectStyle = .classic

    var body: some View {
        Group {
            switch style {
            case .classic:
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

            case .prism:
                LinearGradient(
                    colors: [
                        Color.cyan.opacity(intensity * 0.85),
                        Color.pink.opacity(intensity * 0.65),
                        Color.yellow.opacity(intensity * 0.75),
                        Color.clear
                    ],
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                )

            case .neonBeam:
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.0),
                        .init(color: .clear, location: 0.35),
                        .init(color: tint.opacity(intensity * 1.15), location: 0.50),
                        .init(color: .clear, location: 0.65),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

            case .soft:
                RadialGradient(
                    colors: [tint.opacity(intensity * 0.8), .clear],
                    center: .topLeading,
                    startRadius: 4,
                    endRadius: 110
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

// MARK: - Clean Centered "AI" Emblem & App Icon

struct NeuralNetworkEmblemView: View {
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [palette.mint, palette.gold],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 34, height: 34)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.75), lineWidth: 1.4)
                    )

                Text("AI")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(.black)
            }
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
                Image(systemName: "bag.fill")
                    .font(.system(size: size * 0.28, weight: .black))
                    .foregroundColor(.white)
                Text("LVZH")
                    .font(.system(size: max(8, size * 0.20), weight: .black, design: .rounded))
                    .foregroundColor(.black)
                    .padding(.horizontal, 4)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(4)
            }

            GlareHighlightOverlay(cornerRadius: size * 0.28, tint: .white, intensity: 0.22)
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

// MARK: - Enums & Theme

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Яркий неон"
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неоновый взрыв"
    case cyberCrimson = "Рубиновый бум"
    case aquaSurge = "Бирюзовый неон"
    case mangoSplash = "Манго-поп"
    case limePulse = "Лайм-драйв"
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Яркий поп"
    case neonCyber = "Неон-аркада"
    case cleanGlass = "Мягкий поп"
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
    case turboSticker = "TURBO"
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
    case phoneRush = "Спрос на телефоны (+8%)"
    case pcBoom = "Спрос на компы и консоли (+8%)"
    case autoWave = "Спрос на машины (+7%)"
    case cleanSeason = "Спрос на пылесосы (+8%)"
    case tabletTrend = "Спрос на планшеты (+7%)"
    case gadgetMania = "Спрос на аудио и гаджеты (+8%)"
    case calmWorld = "Ровный день на рынке"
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

    public var baseRepairCost: Int {
        switch self {
        case .broken: return 3800
        case .weakPart: return 1900
        case .dirtyBug: return 1100
        case .good, .refurbished: return 0
        }
    }

    public var priceMultiplier: Double {
        switch self {
        case .broken: return 0.58
        case .weakPart: return 0.76
        case .dirtyBug: return 0.82
        case .good: return 0.94
        case .refurbished: return 1.03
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
        case .dirtyBug: return "Запылился или сбоит — нужна чистка"
        case .good: return "Рабочий товар в хорошем состоянии"
        case .refurbished: return "Проверен и восстановлен"
        }
    }
}

public enum NegotiatorStyle: String, CaseIterable, Codable, Sendable {
    case bargainHunter = "Торгуется"
    case friendlyPupsik = "Спокойный"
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

public struct StoryChapter: Identifiable, Codable, Sendable {
    public var id: Int
    public let chapterTitle: String
    public let goalDescription: String
    public let rewardCash: Int
    public let rewardXp: Int
    public var isClaimed: Bool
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
        case .lvzhGold: return 1.03
        case .cyberWave: return 1.02
        case .proVerified: return 1.02
        case .turboSticker: return 1.04
        case .megaGlare: return 1.03
        }
    }

    private var extrasMultiplier: Double {
        1.0
            + (isPolished ? 0.02 : 0.0)
            + (hasBatterySwap ? 0.04 : 0.0)
            + (hasGlassOrProtect ? 0.02 : 0.0)
            + (hasExtraKit ? 0.02 : 0.0)
            + (isBoosted ? 0.02 : 0.0)
            + (isInsured ? 0.02 : 0.0)
            + (hasGlareWrap ? 0.02 : 0.0)
    }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.05 : 1.0
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.05 : 1.0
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
    var onboardingCompleted: Bool
    var onboardingStepIndex: Int
    var buttonBotEnabled: Bool
    var themeMode: AppThemeMode
    var accentPreset: CartoonAccentPreset
    var designMode: DesignStyleMode
    var backgroundStyle: BackgroundStripeStyle
    var glareStyle: GlareEffectStyle
    var musicTrack: MusicTrack
    var selectedCategory: BuyCategory
    var marketEvent: MarketEvent
    var balance: Int
    var safeVault: Int
    var debtAmount: Int
    var totalProfit: Int
    var bestDealProfit: Int
    var purchasesCount: Int
    var salesCount: Int
    var spinsCount: Int
    var dailyRouletteClaimedDay: Int
    var rouletteStreak: Int
    var mysteryOpenedCount: Int
    var customBadgeCount: Int
    var workshopLevel: Int
    var xp: Int
    var worldDay: Int
    var bonusClaimed: Bool
    var googleBonusClaimed: Bool
    var phoneAnimationsEnabled: Bool
    var soundEffectsEnabled: Bool
    var musicEnabled: Bool
    var selectedCity: String
    var selectedStreet: String
    var selectedBranch: String
    var bannedNicknames: [String]
    var storyChapters: [StoryChapter]
    var businessBranches: [BusinessBranch]
    var inventory: [InventoryLot]
    var chats: [ChatSession]
    var dealsHistory: [DealRecord]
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

// MARK: - Realistic Hardware Artwork (Phones, PCs, Consoles, Cars, Gear)

struct StudioProductArtworkView: View {
    let item: CatalogLotItem
    let condition: LotCondition
    let isNewItem: Bool
    var editionBadge: CustomEditionBadge = .none
    var hasGlareWrap: Bool = false
    var glareStyle: GlareEffectStyle = .classic
    let palette: ThemePalette
    var width: CGFloat = 94
    var height: CGFloat = 112
    var zoomed: Bool = false
    var phoneAnimationsEnabled: Bool = true

    var body: some View {
        let scale: CGFloat = zoomed ? 1.05 : 1.0
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.11, green: 0.14, blue: 0.22),
                            Color(red: 0.18, green: 0.22, blue: 0.34)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            editionBadge == .lvzhGold
                                ? palette.gold
                                : Color.white.opacity(0.22),
                            lineWidth: 1.6
                        )
                )
                .frame(width: width, height: height)

            hardwareBody(scale: scale)

            if hasGlareWrap || editionBadge == .megaGlare || zoomed {
                GlareHighlightOverlay(
                    cornerRadius: 16,
                    tint: palette.mint,
                    intensity: 0.22,
                    style: glareStyle
                )
                .frame(width: width, height: height)
            }

            VStack {
                HStack {
                    Text(isNewItem ? "НОВЫЙ" : "Б/У")
                        .font(.system(size: 7.5, weight: .black, design: .rounded))
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(isNewItem ? palette.mint : Color.black.opacity(0.82))
                        .foregroundColor(isNewItem ? .black : .white).cornerRadius(5)
                    Spacer()
                    if editionBadge != .none {
                        Text(editionBadge.rawValue)
                            .font(.system(size: 6.5, weight: .black, design: .rounded))
                            .padding(.horizontal, 4).padding(.vertical, 2)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(4)
                    }
                }
                .padding(5)

                Spacer()

                Text(item.brand.uppercased())
                    .font(.system(size: 7, weight: .black, design: .rounded))
                    .tracking(0.6)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color.black.opacity(0.82)).foregroundColor(.white).cornerRadius(5)
                    .padding(.bottom, 5)
            }
            .frame(width: width, height: height)
        }
        .transaction { $0.animation = nil }
    }

    @ViewBuilder
    private func hardwareBody(scale: CGFloat) -> some View {
        switch item.artwork {
        case .phonePro: realisticPhoneBody(scale: scale)
        case .laptopPro: realisticLaptopBody(scale: scale)
        case .consolePad: realisticConsoleBody(scale: scale)
        case .sportCar: realisticCarBody(scale: scale)
        case .vacuumJet: realisticVacuumBody(scale: scale)
        case .tabletPro: realisticTabletBody(scale: scale)
        case .audioGear: realisticAudioBody(scale: scale)
        case .watchDrone: realisticWatchBody(scale: scale)
        }
    }

    @ViewBuilder
    private func realisticPhoneBody(scale: CGFloat) -> some View {
        let w = min(width * 0.50, height * 0.64) * scale
        let h = height * 0.64 * scale
        ZStack {
            // Металлическая рамка корпуса смартфона
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.9), item.secondaryColor.opacity(0.8), Color.white.opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w, height: h)
                .shadow(color: .black.opacity(0.45), radius: 4, x: 0, y: 2)

            // Дисплей с обоями и строкой состояния
            RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.06, green: 0.09, blue: 0.16), item.accentColor.opacity(0.42), Color(red: 0.08, green: 0.12, blue: 0.22)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: w - 4.5, height: h - 4.5)

            // Dynamic Island / вырез камеры
            Capsule()
                .fill(Color.black)
                .frame(width: w * 0.34, height: 4)
                .offset(y: -h * 0.37)

            // Блок камер с линзами
            VStack(spacing: 2.5) {
                HStack(spacing: 2.5) {
                    realLens()
                    realLens()
                }
                realLens()
            }
            .padding(3)
            .background(Color.black.opacity(0.68))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.25), lineWidth: 0.8))
            .cornerRadius(6)
            .offset(x: -w * 0.16, y: -h * 0.15)

            // Нижняя полоска жеста домой
            Capsule()
                .fill(Color.white.opacity(0.75))
                .frame(width: w * 0.36, height: 2)
                .offset(y: h * 0.40)

            conditionWear(w: w, h: h)
        }
    }

    private func realLens() -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(red: 0.18, green: 0.42, blue: 0.78), Color(red: 0.05, green: 0.08, blue: 0.16), .black],
                    center: .topLeading,
                    startRadius: 0.5,
                    endRadius: 4.5
                )
            )
            .frame(width: 7.5, height: 7.5)
            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.8))
    }

    @ViewBuilder
    private func realisticLaptopBody(scale: CGFloat) -> some View {
        let w = width * 0.72 * scale
        let h = height * 0.40 * scale
        VStack(spacing: 1.5) {
            ZStack {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.black)
                    .frame(width: w, height: h)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.35), lineWidth: 1))

                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [item.accentColor.opacity(0.75), Color(red: 0.10, green: 0.16, blue: 0.30), item.secondaryColor.opacity(0.65)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: w - 5, height: h - 5)

                Circle()
                    .fill(Color.white.opacity(0.4))
                    .frame(width: 3, height: 3)
                    .offset(y: -h * 0.42)

                conditionWear(w: w, h: h)
            }

            // Основание корпуса с клавиатурой/выемкой
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.68, green: 0.72, blue: 0.78), Color(red: 0.45, green: 0.49, blue: 0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: w * 1.14, height: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(Color.black.opacity(0.35))
                        .frame(width: w * 0.22, height: 2)
                        .offset(y: 1)
                )
        }
    }

    @ViewBuilder
    private func realisticConsoleBody(scale: CGFloat) -> some View {
        let w = width * 0.68 * scale
        let h = height * 0.44 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.92), Color(red: 0.75, green: 0.79, blue: 0.86)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.35), lineWidth: 1.2))

            HStack(spacing: 12) {
                // Аналоговый стик слева
                Circle()
                    .fill(Color(red: 0.14, green: 0.16, blue: 0.22))
                    .frame(width: 11, height: 11)
                    .overlay(Circle().stroke(Color.black.opacity(0.5), lineWidth: 1.5))

                // Кнопки действий справа
                VStack(spacing: 2) {
                    Circle().fill(Color.cyan).frame(width: 4.5, height: 4.5)
                    HStack(spacing: 4) {
                        Circle().fill(Color.pink).frame(width: 4.5, height: 4.5)
                        Circle().fill(Color.green).frame(width: 4.5, height: 4.5)
                    }
                    Circle().fill(Color.purple).frame(width: 4.5, height: 4.5)
                }
            }
        }
    }

    @ViewBuilder
    private func realisticCarBody(scale: CGFloat) -> some View {
        let w = width * 0.76 * scale
        VStack(spacing: -2.5) {
            // Кабина и стёкла
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.16, green: 0.24, blue: 0.36), Color(red: 0.08, green: 0.12, blue: 0.20)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: w * 0.62, height: 17 * scale)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(item.accentColor.opacity(0.8), lineWidth: 1.2))

            // Кузов авто
            ZStack {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [item.accentColor, item.secondaryColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: w, height: 18 * scale)

                HStack {
                    RoundedRectangle(cornerRadius: 2).fill(Color.yellow.opacity(0.9)).frame(width: 6, height: 4).padding(.leading, 4)
                    Spacer()
                    RoundedRectangle(cornerRadius: 2).fill(Color.red.opacity(0.9)).frame(width: 6, height: 4).padding(.trailing, 4)
                }
            }

            // Колёса с дисками
            HStack(spacing: w * 0.44) {
                wheelView()
                wheelView()
            }
        }
    }

    private func wheelView() -> some View {
        ZStack {
            Circle().fill(Color(red: 0.10, green: 0.11, blue: 0.14)).frame(width: 12, height: 12)
            Circle().fill(Color.gray.opacity(0.75)).frame(width: 5, height: 5)
        }
    }

    @ViewBuilder
    private func realisticVacuumBody(scale: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.22, green: 0.25, blue: 0.32), Color(red: 0.10, green: 0.12, blue: 0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48 * scale, height: 48 * scale)
                .overlay(Circle().stroke(item.accentColor, lineWidth: 1.8))

            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                .frame(width: 34 * scale, height: 34 * scale)

            Circle()
                .fill(palette.mint)
                .frame(width: 7, height: 7)
                .offset(y: -10 * scale)
        }
    }

    @ViewBuilder
    private func realisticTabletBody(scale: CGFloat) -> some View {
        let w = width * 0.62 * scale
        let h = height * 0.64 * scale
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color(red: 0.14, green: 0.16, blue: 0.22))
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.32), lineWidth: 1.2))

            RoundedRectangle(cornerRadius: 6.5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.65), Color(red: 0.09, green: 0.14, blue: 0.26), item.secondaryColor.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w - 5, height: h - 5)

            Circle().fill(Color.black).frame(width: 3.5, height: 3.5).offset(x: -w * 0.42)
            conditionWear(w: w, h: h)
        }
    }

    @ViewBuilder
    private func realisticAudioBody(scale: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), item.accentColor],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 4 * scale
                )
                .frame(width: 42 * scale, height: 38 * scale)
                .offset(y: -4 * scale)

            HStack(spacing: 24 * scale) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.14, green: 0.16, blue: 0.22))
                    .frame(width: 11 * scale, height: 22 * scale)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(item.accentColor, lineWidth: 1.2))
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.14, green: 0.16, blue: 0.22))
                    .frame(width: 11 * scale, height: 22 * scale)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(item.accentColor, lineWidth: 1.2))
            }
            .offset(y: 4 * scale)
        }
    }

    @ViewBuilder
    private func realisticWatchBody(scale: CGFloat) -> some View {
        ZStack {
            // Ремешок
            RoundedRectangle(cornerRadius: 4)
                .fill(item.accentColor.opacity(0.85))
                .frame(width: 24 * scale, height: 54 * scale)

            // Корпус часов
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(red: 0.12, green: 0.14, blue: 0.20))
                .frame(width: 34 * scale, height: 40 * scale)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.45), lineWidth: 1.4))

            // Колёсико Digital Crown
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.white.opacity(0.7))
                .frame(width: 3, height: 9)
                .offset(x: 18 * scale, y: -6)

            Text("10:09")
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func conditionWear(w: CGFloat, h: CGFloat) -> some View {
        if condition == .broken {
            Path { p in
                p.move(to: CGPoint(x: w * 0.72, y: h * 0.14))
                p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.40))
                p.addLine(to: CGPoint(x: w * 0.58, y: h * 0.58))
                p.addLine(to: CGPoint(x: w * 0.24, y: h * 0.84))
            }
            .stroke(Color.white.opacity(0.9), lineWidth: 1.5)
            .frame(width: w - 6, height: h - 6)
        } else if condition == .dirtyBug {
            Circle().fill(Color.brown.opacity(0.5)).frame(width: 10, height: 10).offset(x: w * 0.14, y: h * 0.14)
        }
    }
}

// MARK: - Music & SFX Engine

public enum MusicTrack: String, CaseIterable, Codable, Sendable {
    case cheerfulPop = "Весёлый поп"
    case neonArcade = "Неон-драйв"
    case chillMarket = "Чилл-маркет"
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

// MARK: - ViewModel (5x Harder Economy + Storyline + Rich Leaderboard)

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_hardcore_v40"

    @Published public var googleAccount: GoogleAccountProfile = GoogleAccountProfile(
        isSignedIn: false,
        fullName: "",
        nickname: "player_lvzh",
        email: "",
        avatarInitials: "LV",
        badgeColorHex: "blue",
        cloudSyncEnabled: false,
        isRealUserGoogle: false
    )

    // Обязательный помощник при входе в игру по умолчанию включён
    @Published public var onboardingCompleted: Bool = false
    @Published public var onboardingStepIndex: Int = 0
    @Published public var buttonBotEnabled: Bool = false
    @Published public var buttonTipIndex: Int = 0

    @Published public var selectedTab: GameTabSelection = .market
    @Published public var themeMode: AppThemeMode = .dark
    @Published public var accentPreset: CartoonAccentPreset = .mintPop
    @Published public var designMode: DesignStyleMode = .cartoonPop
    @Published public var backgroundStyle: BackgroundStripeStyle = .diagonal
    @Published public var glareStyle: GlareEffectStyle = .classic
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

    @Published public var phoneAnimationsEnabled: Bool = true
    @Published public var soundEffectsEnabled: Bool = true
    @Published public var musicEnabled: Bool = true

    @Published public var selectedCity: String = "Киев"
    @Published public var selectedStreet: String = "ул. Саксаганского, 42"
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (450 грн)"

    // Сложность в 5 раз выше: старт с небольших денег (6 500 грн), подниматься надо с мелочи
    @Published public var balance: Int = 6500
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var totalProfit: Int = 0
    @Published public var bestDealProfit: Int = 0
    @Published public var purchasesCount: Int = 0
    @Published public var salesCount: Int = 0
    @Published public var spinsCount: Int = 0
    @Published public var dailyRouletteClaimedDay: Int = 0
    @Published public var rouletteStreak: Int = 0
    @Published public var mysteryOpenedCount: Int = 0
    @Published public var customBadgeCount: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var xp: Int = 0
    @Published public var worldDay: Int = 1
    @Published public var onlinePlayersCount: Int = 164
    @Published public var bonusClaimed: Bool = false
    @Published public var googleBonusClaimed: Bool = false

    @Published public var searchText: String = ""
    @Published public var bannedNicknames: [String] = []

    @Published public var storyChapters: [StoryChapter] = []
    @Published public var businessBranches: [BusinessBranch] = []
    @Published public var catalog: [CatalogLotItem] = []
    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryLot] = []
    @Published public var chats: [ChatSession] = []
    @Published public var dealsHistory: [DealRecord] = []
    @Published public var spinHistory: [SpinHistoryEntry] = []
    @Published public var aiHistory: [AiChatEntry] = []
    @Published public var bannerMessage: String? = nil

    public let cities = ["Киев", "Львов", "Одесса", "Днепр", "Харьков"]
    public let streets = ["ул. Саксаганского, 42", "пр. Победы, 18", "ул. Большая Васильковская, 91", "ул. Дерибасовская, 12", "пр. Свободы, 24"]
    public let branches = [
        "Отделение №14 • lvzh_shop (450 грн)",
        "Почтомат №7 • Центральный (300 грн)",
        "Авто-бокс №3 • Складской (650 грн)",
        "Точка выдачи lvzh_hub (350 грн)"
    ]

    public var activeDisplayName: String {
        let nick = googleAccount.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        if !nick.isEmpty { return nick }
        let full = googleAccount.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        return full.isEmpty ? "player_lvzh" : full
    }

    public var level: Int { 1 + (xp / 200) }
    public var levelTitle: String {
        switch level {
        case 1: return "Мелкий перекуп"
        case 2: return "Уличный торговец"
        case 3: return "Мастер ремонта"
        case 4: return "Владелец точек"
        default: return "Магнат lvzh_shop"
        }
    }

    // Доставка ощутимо бьёт по карману в начале, но снижается с уровнем
    public var currentDeliveryFee: Int {
        let baseFee: Int
        if selectedBranch.contains("650") { baseFee = 650 }
        else if selectedBranch.contains("450") { baseFee = 450 }
        else if selectedBranch.contains("350") { baseFee = 350 }
        else { baseFee = 300 }
        let discount = min(0.35, Double(level - 1) * 0.06)
        return max(150, Int((Double(baseFee) * (1.0 - discount)) / 50.0) * 50)
    }

    public var businessPendingTotal: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + $1.pendingCash }
    }

    public var businessValuation: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + ($1.level * 18000) + ($1.adLevel * 6000) }
    }

    public var stockEstimatedValue: Int {
        inventory.reduce(0) { $0 + $1.currentValue }
    }

    public var netWorth: Int {
        balance + safeVault + stockEstimatedValue + businessValuation + businessPendingTotal - debtAmount
    }

    // Большой рейтинг с кучей игроков и крупными вершинами
    public var leaderboard: [LeaderboardEntry] {
        let rivals: [(String, String, Int, Int)] = [
            ("imperator_lvzh", "Король рынка", 14_800_000, 195),
            ("titan_trade", "Сеть гипермаркетов", 9_450_000, 148),
            ("gold_syndicate", "Синдикат техники", 6_200_000, 112),
            ("mega_bazar_ua", "Торговый магнат", 3_850_000, 84),
            ("pro_flipper", "Оптовый перекуп", 1_950_000, 61),
            ("kira_lvzh", "Техно-точка", 840_000, 39),
            ("auto_max", "Авто-площадка", 520_000, 27),
            ("maks_dev", "Разработчик сборок", 310_000, 19),
            ("pupsik_99", "Уличный торг", 145_000, 12),
            ("clean_master", "Мастер чистоты", 82_000, 8),
            ("novice_torg", "Начинающий", 24_000, 3),
            ("meloch_start", "Стартует с мелочи", 9_500, 1)
        ]

        let playerDisplayName = "@\(activeDisplayName) (Вы)"
        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append((playerDisplayName, levelTitle, netWorth, purchasesCount + salesCount, true))

        let sorted = all.sorted { ($0.2 + ($0.3 * 1500)) > ($1.2 + ($1.3 * 1500)) }

        return sorted.enumerated().map { idx, row in
            LeaderboardEntry(
                rank: idx + 1,
                nickname: row.0,
                roleTitle: row.1,
                capital: row.2,
                purchasesCount: row.3,
                score: row.2 + (row.3 * 1500),
                isPlayer: row.4
            )
        }
    }

    // Обязательный сюжетный помощник при входе: ведёт до покупки первого телефона и говорит "Удачи в игре!"
    public func onboardingSteps() -> [ButtonGuideTip] {
        [
            ButtonGuideTip(
                id: "ob1",
                buttonName: "Старт с мелочи • 6 500 грн",
                explanation: "У тебя всего 6 500 грн. Деньги нужно зарабатывать аккуратно: выбирай дешёвый лот, считай доставку и ремонт.",
                direction: .upLeft,
                xFraction: 0.24,
                yFraction: 0.09,
                actionButtonTitle: "Далее",
                targetTab: .market,
                buyFirstPhoneAction: false,
                finishOnboardingAction: false
            ),
            ButtonGuideTip(
                id: "ob2",
                buttonName: "Категории товаров",
                explanation: "Переключай категории сверху. Сейчас открыты «Телефоны» — здесь проще всего сделать первую сделку.",
                direction: .upLeft,
                xFraction: 0.16,
                yFraction: 0.25,
                actionButtonTitle: "Далее",
                targetTab: .market,
                buyFirstPhoneAction: false,
                finishOnboardingAction: false
            ),
            ButtonGuideTip(
                id: "ob3",
                buttonName: "Купить первый телефон",
                explanation: "Нажми кнопку ниже — я помогу купить твой первый недорогой телефон по карману и отправить его на склад.",
                direction: .center,
                xFraction: 0.50,
                yFraction: 0.44,
                actionButtonTitle: "Купить 1-й телефон",
                targetTab: .market,
                buyFirstPhoneAction: true,
                finishOnboardingAction: false
            ),
            ButtonGuideTip(
                id: "ob4",
                buttonName: "Склад и доработка",
                explanation: "Телефон уже на складе! Здесь можно починить или продать его дороже в чате, а затем двигаться по сюжету и открывать бизнес.",
                direction: .downLeft,
                xFraction: 0.30,
                yFraction: 0.91,
                actionButtonTitle: "Завершить гид",
                targetTab: .stock,
                buyFirstPhoneAction: false,
                finishOnboardingAction: true
            )
        ]
    }

    public func advanceOnboarding() {
        let steps = onboardingSteps()
        guard onboardingStepIndex < steps.count else {
            completeOnboardingWithGoodLuck()
            return
        }
        let current = steps[onboardingStepIndex]

        if let tab = current.targetTab {
            selectedTab = tab
        }

        if current.buyFirstPhoneAction {
            buyCheapestAffordablePhoneForOnboarding()
        }

        if current.finishOnboardingAction {
            completeOnboardingWithGoodLuck()
            return
        }

        onboardingStepIndex += 1
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func completeOnboardingWithGoodLuck() {
        onboardingCompleted = true
        onboardingStepIndex = 0
        bannerMessage = "Удачи в игре! Проходи сюжет и поднимайся в топы."
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func buyCheapestAffordablePhoneForOnboarding() {
        let phoneListings = listings
            .filter { !$0.isSold && $0.item.category == .phones && ($0.askPrice + currentDeliveryFee) <= balance }
            .sorted { $0.askPrice < $1.askPrice }

        if let target = phoneListings.first {
            buyListing(target, price: target.askPrice)
        } else {
            // Если вдруг баланс совсем мал, создаём бюджетный стартовый телефон на складе
            let starterPhone = catalog.first(where: { $0.category == .phones }) ?? catalog[0]
            let price = min(balance, 3200)
            balance -= price
            purchasesCount += 1
            inventory.insert(
                InventoryLot(
                    item: starterPhone,
                    buyPrice: price,
                    spentOnPrep: 0,
                    condition: .dirtyBug,
                    isNewItem: false,
                    hasGlareWrap: false,
                    glareStyle: glareStyle,
                    deliveryInfo: currentDeliveryInfo()
                ),
                at: 0
            )
            refreshStoryProgress()
            bannerMessage = "Первый телефон на складе: \(starterPhone.title)!"
            persist()
            CartoonSoundEngine.shared.playSfx(.coin)
        }
    }

    public func currentButtonTips() -> [ButtonGuideTip] {
        switch selectedTab {
        case .market:
            return [
                ButtonGuideTip(id: "m1", buttonName: "Профиль / Google", explanation: "Регистрация или вход в свой аккаунт без лишних полей.", direction: .upLeft, xFraction: 0.16, yFraction: 0.08, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "m2", buttonName: "Кнопка AI", explanation: "Открывает помощник lvzh_AI для советов, сюжета и вопросов.", direction: .upRight, xFraction: 0.64, yFraction: 0.08, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "m3", buttonName: "Гид кнопок", explanation: "Включает подсказки по кнопкам на текущем экране.", direction: .upRight, xFraction: 0.78, yFraction: 0.08, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "m4", buttonName: "Фильтр", explanation: "Отбирает товары по состоянию и цене.", direction: .upRight, xFraction: 0.86, yFraction: 0.19, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false)
            ]
        case .stock:
            return [
                ButtonGuideTip(id: "s1", buttonName: "Апгрейд мастерской", explanation: "Снижает цену ремонта и поднимает уровень мастерской.", direction: .upRight, xFraction: 0.80, yFraction: 0.16, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "s2", buttonName: "Ремонт / Батарея / Чистка", explanation: "Восстанавливает лот, чтобы продать его дороже в чате.", direction: .upLeft, xFraction: 0.30, yFraction: 0.44, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false)
            ]
        case .chats:
            return [
                ButtonGuideTip(id: "c1", buttonName: "Сделка", explanation: "Закрывает покупку или продажу по согласованной цене.", direction: .upRight, xFraction: 0.78, yFraction: 0.14, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "c2", buttonName: "Бан", explanation: "Блокирует нечестного продавца.", direction: .upRight, xFraction: 0.90, yFraction: 0.14, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false)
            ]
        case .business:
            return [
                ButtonGuideTip(id: "b1", buttonName: "Забрать", explanation: "Забирает выручку со всех открытых точек на баланс.", direction: .upRight, xFraction: 0.84, yFraction: 0.15, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "b2", buttonName: "Открыть точку", explanation: "Запускает новый филиал с ежедневным доходом.", direction: .center, xFraction: 0.50, yFraction: 0.46, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false)
            ]
        case .roulette:
            return [
                ButtonGuideTip(id: "r1", buttonName: "Ежедневный", explanation: "Бонусный прокрут раз в игровой день (шанс выигрыша 40%).", direction: .downLeft, xFraction: 0.28, yFraction: 0.56, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false),
                ButtonGuideTip(id: "r2", buttonName: "Крутить", explanation: "Ставка 2 000 грн: 40% шанс выиграть, 60% — проигрыш.", direction: .downRight, xFraction: 0.72, yFraction: 0.56, actionButtonTitle: "Дальше", targetTab: nil, buyFirstPhoneAction: false, finishOnboardingAction: false)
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
        case .phoneRush: return item.category == .phones ? 1.08 : 1.0
        case .pcBoom: return (item.category == .computers || item.category == .consoles) ? 1.08 : 1.0
        case .autoWave: return item.category == .cars ? 1.07 : 1.0
        case .cleanSeason: return item.category == .vacuums ? 1.08 : 1.0
        case .tabletTrend: return item.category == .tablets ? 1.07 : 1.0
        case .gadgetMania: return (item.category == .audio || item.category == .wearables) ? 1.08 : 1.0
        case .calmWorld: return 1.0
        }
    }

    public func adjustedMarketPrice(for item: CatalogLotItem) -> Int {
        Int(Double(item.marketPrice) * eventMultiplier(for: item))
    }

    public func effectiveRepairCost(for condition: LotCondition) -> Int {
        guard condition.baseRepairCost > 0 else { return 0 }
        let discount = max(0.65, 1.0 - Double(workshopLevel - 1) * 0.07)
        return roundToHundreds(Int(Double(condition.baseRepairCost) * discount), minFloor: 400)
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let targetSell = Int(Double(adjustedMarketPrice(for: listing.item)) * LotCondition.refurbished.priceMultiplier)
        return targetSell - listing.askPrice - effectiveRepairCost(for: listing.condition) - currentDeliveryFee
    }

    // Реалистичный каталог с доступными лотами для старта с мелочи и дорогими позициями для роста
    private func buildRealisticCatalog() -> [CatalogLotItem] {
        let catSpecs: [(BuyCategory, VisualArtworkKind, [(String, String, String, Int, String, String)])] = [
            (.phones, .phonePro, [
                ("Xiaomi", "Redmi 12C", "64 ГБ • Бюджет", 3800, "blue", "cyan"),
                ("Samsung", "Galaxy A14", "128 ГБ • NFC", 5200, "teal", "blue"),
                ("Apple", "iPhone SE 2020", "64 ГБ • Touch ID", 6400, "red", "graphite"),
                ("Apple", "iPhone 12", "128 ГБ • OLED", 13500, "blue", "purple"),
                ("Apple", "iPhone 14 Pro", "128 ГБ • ProMotion", 28500, "purple", "indigo"),
                ("Apple", "iPhone 16 Pro", "256 ГБ • Титан", 46000, "gold", "graphite"),
                ("Samsung", "Galaxy S24 Ultra", "256 ГБ • AI", 41000, "teal", "gold"),
                ("Google", "Pixel 8", "128 ГБ • OLED", 19500, "cyan", "indigo")
            ]),
            (.computers, .laptopPro, [
                ("Lenovo", "IdeaPad Slim 3", "8/256 ГБ • Офис", 11500, "blue", "cyan"),
                ("HP", "ProBook 450", "16/512 ГБ • Работа", 18500, "graphite", "teal"),
                ("Apple", "MacBook Air M1", "8/256 ГБ • Retina", 26500, "gold", "blue"),
                ("Apple", "MacBook Pro 14 M3", "16/512 ГБ", 58000, "graphite", "indigo"),
                ("ASUS", "ROG Zephyrus G14", "RTX 4060 • 16 ГБ", 46000, "red", "purple"),
                ("Lenovo", "Legion 5", "RTX 4060 • 16 ГБ", 41000, "blue", "gold"),
                ("Dell", "XPS 13", "16 ГБ • 512 ГБ SSD", 35000, "indigo", "teal"),
                ("Acer", "Nitro 5", "RTX 4050 • 144Hz", 31000, "teal", "purple")
            ]),
            (.consoles, .consolePad, [
                ("Sony", "DualShock 4", "Геймпад PS4", 1600, "blue", "indigo"),
                ("Microsoft", "Xbox Series S", "512 ГБ • Compact", 11500, "teal", "cyan"),
                ("Nintendo", "Switch OLED", "64 ГБ • 7\"", 12000, "red", "blue"),
                ("Sony", "PlayStation 5 Slim", "1 ТБ • Диск", 20500, "blue", "cyan"),
                ("Microsoft", "Xbox Series X", "1 ТБ • 4K", 19000, "green", "graphite"),
                ("Valve", "Steam Deck", "512 ГБ • OLED", 22500, "purple", "orange"),
                ("Sony", "DualSense", "Беспроводной геймпад", 2800, "blue", "cyan"),
                ("8BitDo", "Ultimate Controller", "2.4G + Док", 2200, "orange", "gold")
            ]),
            (.cars, .sportCar, [
                ("Daewoo", "Lanos 1.5", "Бюджет • На ходу", 68000, "blue", "teal"),
                ("Volkswagen", "Golf VII", "1.4 TSI • Автомат", 260000, "cyan", "blue"),
                ("Toyota", "Corolla", "1.6 • Надёжный", 240000, "blue", "teal"),
                ("BMW", "320i F30", "2.0 Turbo • Седан", 310000, "blue", "cyan"),
                ("Audi", "A4 B8", "2.0 TFSI • Комфорт", 275000, "red", "graphite"),
                ("Mazda", "Mazda 3", "2.0 • Хэтчбек", 225000, "red", "orange"),
                ("Hyundai", "Elantra", "1.6 • Эконом", 195000, "blue", "pink"),
                ("Tesla", "Model 3", "Standard Range", 340000, "teal", "cyan")
            ]),
            (.vacuums, .vacuumJet, [
                ("Kärcher", "WD 3", "Хозяйственный", 3600, "gold", "graphite"),
                ("Philips", "SpeedPro Max", "Вертикальный", 8900, "blue", "green"),
                ("Bosch", "Unlimited 6", "Аккумуляторный", 7800, "green", "blue"),
                ("Xiaomi", "Robot Vacuum X10", "Авто-очистка", 12500, "cyan", "blue"),
                ("Roborock", "Roborock Q8 Max", "Робот-пылесос", 13500, "blue", "cyan"),
                ("Dyson", "Dyson V12 Slim", "Беспроводной", 17500, "teal", "purple"),
                ("Dreame", "Dreame L10s Ultra", "Робот + Станция", 21500, "gold", "teal"),
                ("Dyson", "Dyson V15 Detect", "240 AW", 23000, "purple", "gold")
            ]),
            (.tablets, .tabletPro, [
                ("Lenovo", "Tab M10", "64 ГБ • Для дома", 4900, "blue", "cyan"),
                ("Lenovo", "Tab P11 Gen 2", "128 ГБ • 120Hz", 9500, "cyan", "indigo"),
                ("Huawei", "MatePad 11.5", "128 ГБ • PaperMatte", 11000, "purple", "blue"),
                ("Xiaomi", "Pad 6", "8/256 ГБ • 144Hz", 12500, "orange", "gold"),
                ("Samsung", "Galaxy Tab S9 FE", "128 ГБ • S-Pen", 14000, "green", "teal"),
                ("Apple", "iPad 10-го поколения", "64 ГБ • Wi-Fi", 14500, "teal", "blue"),
                ("Apple", "iPad mini", "64 ГБ • Компакт", 16500, "purple", "cyan"),
                ("Apple", "iPad Air M2", "128 ГБ • 11\"", 25500, "blue", "pink")
            ]),
            (.audio, .audioGear, [
                ("JBL", "Tune 510BT", "Беспроводные", 1500, "blue", "cyan"),
                ("JBL", "Charge 5", "Портативная колонка", 5200, "orange", "red"),
                ("Marshall", "Emberton II", "Компактная колонка", 5600, "gold", "graphite"),
                ("Shure", "MV7 Podcast Mic", "USB / XLR микрофон", 7400, "purple", "orange"),
                ("Apple", "AirPods Pro 2", "USB-C • Шумодав", 8500, "cyan", "blue"),
                ("Bose", "QuietComfort", "Комфорт + ANC", 9800, "indigo", "pink"),
                ("Sony", "WH-1000XM5", "Беспроводные ANC", 10500, "graphite", "teal"),
                ("Sony", "ZV-E10", "Камера для съёмки", 24500, "red", "indigo")
            ]),
            (.wearables, .watchDrone, [
                ("Xiaomi", "Smart Band 8", "Фитнес-браслет", 1400, "orange", "gold"),
                ("Samsung", "Galaxy Watch 6", "44 мм • AMOLED", 8400, "teal", "orange"),
                ("Apple", "Watch SE 2", "40 мм • Спорт", 9200, "blue", "cyan"),
                ("DJI", "Osmo Action 4", "Экшн-камера", 12200, "blue", "cyan"),
                ("Apple", "Watch Series 9", "45 мм • GPS", 13500, "pink", "blue"),
                ("Insta360", "X3", "Панорамная камера", 13900, "purple", "pink"),
                ("DJI", "DJI Mini 3", "Дрон • 4K камера", 16500, "cyan", "green"),
                ("DJI", "DJI Mini 4 Pro", "Дрон • Fly More", 29500, "orange", "red")
            ])
        ]

        let editions = ["Обычный", "LVZH-LOT", "VERIFIED", "PLUS"]
        var result: [CatalogLotItem] = []

        for (cat, art, baseList) in catSpecs {
            for idx in 0..<24 {
                let template = baseList[idx % baseList.count]
                let packNum = (idx / baseList.count) + 1
                let suffix = packNum == 1 ? "" : " #\(packNum)"
                let priceDelta = ((idx % 3) - 1) * 200
                let finalPrice = max(1200, template.3 + priceDelta)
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
                    quickCheckNote: "Базовые функции проверены.",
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
        ("kira_lvzh", false, 4.9),
        ("roman_torg", false, 4.7),
        ("pupsik_buyer", false, 4.9),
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
            setupStoryChapters()
            setupDefaultBusiness()
            setupDefaultAi()
            refreshWorld(showBanner: false)
            persist()
        } else {
            if storyChapters.isEmpty { setupStoryChapters() }
            if businessBranches.isEmpty { setupDefaultBusiness() }
            if aiHistory.isEmpty { setupDefaultAi() }
            if listings.isEmpty { refreshWorld(showBanner: false) }
        }
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.selectedTrack = musicTrack
        CartoonSoundEngine.shared.syncMusicState()
    }

    private func setupStoryChapters() {
        storyChapters = [
            StoryChapter(id: 1, chapterTitle: "Глава 1. Первая мелочь", goalDescription: "Соверши 1 покупку и 1 продажу, чтобы раскрутить стартовый капитал.", rewardCash: 2500, rewardXp: 50, isClaimed: false),
            StoryChapter(id: 2, chapterTitle: "Глава 2. Мастерская в деле", goalDescription: "Прокачай мастерскую до 2 уровня и накопи 15 000 грн на руках.", rewardCash: 4500, rewardXp: 80, isClaimed: false),
            StoryChapter(id: 3, chapterTitle: "Глава 3. Своя точка", goalDescription: "Открой любую точку бизнеса и заработай 25 000 грн чистой прибыли.", rewardCash: 8000, rewardXp: 120, isClaimed: false),
            StoryChapter(id: 4, chapterTitle: "Глава 4. Путь в большой топ", goalDescription: "Доведи общий капитал до 120 000 грн и войди в средний эшелон рейтинга.", rewardCash: 18000, rewardXp: 200, isClaimed: false)
        ]
        refreshStoryProgress()
    }

    public func refreshStoryProgress() {
        for i in storyChapters.indices where !storyChapters[i].isClaimed {
            let unlocked: Bool
            switch storyChapters[i].id {
            case 1: unlocked = purchasesCount >= 1 && salesCount >= 1
            case 2: unlocked = workshopLevel >= 2 && balance >= 15000
            case 3: unlocked = businessBranches.contains(where: { $0.isOpen }) && totalProfit >= 25000
            case 4: unlocked = netWorth >= 120000
            default: unlocked = false
            }
            if unlocked {
                storyChapters[i].isClaimed = true
                balance += storyChapters[i].rewardCash
                xp += storyChapters[i].rewardXp
                bannerMessage = "Сюжет: \(storyChapters[i].chapterTitle) пройден! +\(formatGrn(storyChapters[i].rewardCash))"
            }
        }
    }

    public func syncAudioSettings() {
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.switchTrack(musicTrack)
        persist()
    }

    private func setupDefaultAi() {
        aiHistory = [
            AiChatEntry(fromUser: false, text: "Привет! Я lvzh_AI. Помогу разобраться с экономикой, сюжетом или отвечу на любой вопрос.")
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

    public func registerOrSignInGoogle(email: String, fullName: String, nickname: String) {
        let cleanMail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNick = nickname.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "@", with: "")

        let finalName = cleanName.isEmpty ? (cleanMail.components(separatedBy: "@").first ?? "Игрок") : cleanName
        let finalNick = cleanNick.isEmpty ? finalName.replacingOccurrences(of: ".", with: "_") : cleanNick
        let initials = String(finalName.prefix(2)).uppercased()

        googleAccount = GoogleAccountProfile(
            isSignedIn: true,
            fullName: finalName,
            nickname: finalNick,
            email: cleanMail,
            avatarInitials: initials.isEmpty ? "LV" : initials,
            badgeColorHex: "blue",
            cloudSyncEnabled: true,
            isRealUserGoogle: true
        )

        if !googleBonusClaimed {
            googleBonusClaimed = true
            balance += 2000
            xp += 30
            bannerMessage = "Аккаунт \(cleanMail) подключён! +2 000 грн"
        } else {
            bannerMessage = "Вы вошли как \(cleanMail)"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func signOutGoogle() {
        googleAccount = GoogleAccountProfile(
            isSignedIn: false,
            fullName: "",
            nickname: googleAccount.nickname,
            email: "",
            avatarInitials: String(googleAccount.nickname.prefix(2)).uppercased(),
            badgeColorHex: "blue",
            cloudSyncEnabled: false,
            isRealUserGoogle: false
        )
        bannerMessage = "Выход из Google выполнен"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openMysteryBox() {
        let cost = 5500
        guard balance >= cost else { bannerMessage = "Нужно 5 500 грн на посылку"; return }
        balance -= cost; mysteryOpenedCount += 1
        let item = catalog.randomElement()!
        let cond: LotCondition = [.good, .refurbished, .weakPart, .broken, .dirtyBug].randomElement()!
        let isNew = Bool.random()
        xp += 35
        inventory.insert(
            InventoryLot(
                item: item,
                buyPrice: cost,
                spentOnPrep: 0,
                condition: cond,
                isNewItem: isNew,
                hasGlareWrap: glareStyle != .classic,
                glareStyle: glareStyle,
                deliveryInfo: currentDeliveryInfo()
            ),
            at: 0
        )
        refreshStoryProgress()
        bannerMessage = "На складе: \(item.title)"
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
            let rewards = [3200, 3800, 4600, 5800]
            let safeBonus = max(0, min(extraBonus, 1500))
            let prize = (rewards.randomElement() ?? 3800) + safeBonus
            balance += prize
            let net = prize - cost
            totalProfit += net
            xp += 30
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Выигрыш", rewardText: "+\(formatGrn(prize))", dayLabel: "День \(worldDay)"), at: 0)
            refreshStoryProgress()
            bannerMessage = "Выигрыш (40%): \(formatGrn(prize))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
            return (true, "Выигрыш \(formatGrn(prize))!", "Начислено \(formatGrn(prize)) (ставка 2 000 грн)")
        } else {
            totalProfit -= cost
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Проигрыш", rewardText: "-\(formatGrn(cost))", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "Проигрыш (60%): -2 000 грн"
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
            BusinessBranch(name: "Точка lvzh_shop #1", districtName: "Центр", whatItDoes: "Приносит ежедневную выручку при открытии.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 1400, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Авто-точка lvzh #2", districtName: "Автозона", whatItDoes: "Филиал с повышенной выручкой.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2200, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Сервис чистоты #3", districtName: "Жилой квартал", whatItDoes: "Обслуживание и чистка техники.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 1600, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Галерея lvzh #4", districtName: "Деловой центр", whatItDoes: "Витрина популярных гаджетов.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2800, pendingCash: 0, isOpen: false)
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
        let openCost = 22000
        guard balance >= openCost else { bannerMessage = "Нужно 22 000 грн"; return }
        balance -= openCost; businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome; xp += 50
        refreshStoryProgress()
        bannerMessage = "Открыта «\(businessBranches[idx].name)»!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = businessBranches[idx].level * 11000
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; businessBranches[idx].level += 1; businessBranches[idx].dailyIncome += 1100; xp += 35
        bannerMessage = "Точка ур. \(businessBranches[idx].level)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func hireBranchStaff(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 5500
        guard balance >= cost else { bannerMessage = "Нужно 5 500 грн"; return }
        balance -= cost; businessBranches[idx].staffCount += 1; businessBranches[idx].dailyIncome += 650; xp += 25
        bannerMessage = "Сотрудник нанят (+650/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func boostBranchAds(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 4800
        guard balance >= cost else { bannerMessage = "Нужно 4 800 грн"; return }
        balance -= cost; businessBranches[idx].adLevel += 1; businessBranches[idx].dailyIncome += 600; xp += 25
        bannerMessage = "Реклама запущена (+600/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else { bannerMessage = "В кассах пока 0 грн"; return }
        balance += total; totalProfit += total
        for i in businessBranches.indices { businessBranches[i].pendingCash = 0 }
        xp += 30
        refreshStoryProgress()
        bannerMessage = "Собрано +\(formatGrn(total))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func resetFilters() {
        conditionFilter = .all; minPriceFilterText = ""; maxPriceFilterText = ""
        onlyProfitable = false; onlyHotDeals = false; onlyRareDeals = false; searchText = ""
        bannerMessage = "Фильтры сброшены"
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func claimLvzhDrop() {
        guard !bonusClaimed else { bannerMessage = "Бонус уже получен"; return }
        bonusClaimed = true; balance += 1500; xp += 25
        bannerMessage = "Бонус от lvzh: +1 500 грн!"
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

    public func takeLoan(amount: Int = 8000) {
        guard debtAmount == 0 else { bannerMessage = "Сначала верни текущий займ"; return }
        balance += amount; debtAmount = Int(Double(amount) * 1.18)
        bannerMessage = "Займ \(formatGrn(amount)) получен (возврат 18%)"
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
        let cost = workshopLevel * 6500
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; workshopLevel += 1; xp += 50
        refreshStoryProgress()
        bannerMessage = "Мастерская ур. \(workshopLevel)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        onlinePlayersCount = max(90, onlinePlayersCount + Int.random(in: -8...14))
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
                let factor = isHot ? 0.88 : 0.97
                let newMult = isNew ? 1.05 : 1.0
                let ask = roundToHundreds(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor, minFloor: 1000)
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
        refreshStoryProgress()

        if showBanner {
            bannerMessage = "День \(worldDay)!"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
        }
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let cost = 350
        guard balance >= cost else { bannerMessage = "Нужно 350 грн"; return }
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
        let floorPrice = roundToHundreds(Double(listing.askPrice) * 0.92, minFloor: 800)
        let startOffer = roundToHundreds(Double(listing.askPrice) * 0.88, minFloor: 800)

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
                ChatMessage(isFromUser: true, text: "Привет! Отдашь \(listing.item.title) за \(formatGrn(startOffer))?", time: nowString()),
                ChatMessage(isFromUser: false, text: "Привет! Прошу \(formatGrn(listing.askPrice)), ниже \(formatGrn(floorPrice)) тяжело.", time: nowString())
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
        inventory.insert(
            InventoryLot(
                item: listing.item,
                buyPrice: price,
                spentOnPrep: currentDeliveryFee,
                condition: listing.condition,
                isNewItem: listing.isNewItem,
                hasGlareWrap: glareStyle != .classic,
                glareStyle: glareStyle,
                editionBadge: listing.editionBadge,
                deliveryInfo: currentDeliveryInfo()
            ),
            at: 0
        )
        refreshStoryProgress()
        bannerMessage = "Куплено \(listing.item.title)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func applyEditionBadge(_ badge: CustomEditionBadge, to lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = (badge == .none) ? 0 : 700
        guard balance >= cost else { bannerMessage = "Нужно 700 грн"; return }
        if cost > 0 { balance -= cost; inventory[idx].spentOnPrep += cost; customBadgeCount += 1; xp += 20 }
        inventory[idx].editionBadge = badge
        if badge == .megaGlare { inventory[idx].hasGlareWrap = true }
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
        let cost = 400
        guard balance >= cost else { bannerMessage = "Нужно 400 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlareWrap = true; inventory[idx].glareStyle = glareStyle; xp += 15
        bannerMessage = "Блик (\(glareStyle.rawValue)) добавлен!"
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
        let cost = 850
        guard balance >= cost else { bannerMessage = "Нужно 850 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasBatterySwap = true; xp += 20
        bannerMessage = "Батарея заменена"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func polishLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isPolished else { return }
        let cost = 450
        guard balance >= cost else { bannerMessage = "Нужно 450 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isPolished = true; xp += 15
        bannerMessage = "Чистка выполнена"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func quickFlipLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let quickPrice = roundToHundreds(Double(lot.currentValue) * 0.88, minFloor: 500)
        let profit = quickPrice - lot.totalInvested
        balance += quickPrice; salesCount += 1; totalProfit += profit
        if profit > bestDealProfit { bestDealProfit = profit }
        xp += 20
        dealsHistory.insert(DealRecord(title: "\(lot.item.title) (опт)", category: lot.item.category, buyPrice: lot.totalInvested, sellPrice: quickPrice, netProfit: profit, partnerName: "lvzh_opt", deliveryBranch: lot.deliveryInfo?.branchName ?? selectedBranch), at: 0)
        inventory.remove(at: idx)
        refreshStoryProgress()
        bannerMessage = "Продано за \(formatGrn(quickPrice))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let maxReasonablePrice = max(3000, Int(Double(max(lot.currentValue, lot.item.marketPrice)) * 1.18))
        let clampedPrice = roundToHundreds(Double(min(price, maxReasonablePrice)), minFloor: 600)

        inventory[idx].listedPrice = clampedPrice
        let buyer = buyerPool.randomElement()!
        let style: NegotiatorStyle = buyer.scammer ? .scammer : .friendlyPupsik
        let ceiling = roundToHundreds(Double(min(clampedPrice, maxReasonablePrice)) * 1.00, minFloor: 600)
        let initial = roundToHundreds(Double(clampedPrice) * 0.86, minFloor: 500)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id), title: lot.item.title, category: lot.item.category,
            partnerName: buyer.name, partnerRating: buyer.rating, isScammer: buyer.scammer, style: style,
            askingPrice: clampedPrice, currentOffer: initial, priceLimit: ceiling,
            messages: [ChatMessage(isFromUser: false, text: "Привет! Готов взять \(lot.item.title) за \(formatGrn(initial)) — по рукам?", time: nowString())]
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
        balance += 1000; xp += 40
        bannerMessage = "@\(targetName) забанен! +1 000 грн"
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
                chats[idx].currentOffer = roundToHundreds(Double(chats[idx].currentOffer - 200), minFloor: 500)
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
        let maxCap = max(2500, Int(Double(chats[idx].askingPrice) * 1.15))
        let updated = roundToHundreds(Double(min(maxCap, chats[idx].currentOffer + delta)), minFloor: 500)
        chats[idx].currentOffer = updated
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: "Предлагаю \(formatGrn(updated))", time: nowString()))
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Хорошо, \(formatGrn(updated)) — жмём «Сделка»?", time: nowString()))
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
            balance -= total; purchasesCount += 1; xp += 25
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                inventory.insert(
                    InventoryLot(
                        item: listings[lIdx].item,
                        buyPrice: price,
                        spentOnPrep: currentDeliveryFee,
                        condition: listings[lIdx].condition,
                        isNewItem: listings[lIdx].isNewItem,
                        hasGlareWrap: glareStyle != .classic,
                        glareStyle: glareStyle,
                        editionBadge: listings[lIdx].editionBadge,
                        deliveryInfo: currentDeliveryInfo()
                    ),
                    at: 0
                )
            }
            chats[idx].isClosed = true
            refreshStoryProgress()
            bannerMessage = "Куплено за \(formatGrn(price))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.coin)

        case .sellingToBuyer(let lotId):
            let lot = inventory.first(where: { $0.id == lotId })
            let profit = price - (lot?.totalInvested ?? 0)
            balance += price; salesCount += 1; totalProfit += profit; xp += 50
            chats[idx].isClosed = true
            dealsHistory.insert(DealRecord(title: chats[idx].title, category: chats[idx].category, buyPrice: lot?.totalInvested ?? 0, sellPrice: price, netProfit: profit, partnerName: chats[idx].partnerName, deliveryBranch: selectedBranch), at: 0)
            inventory.removeAll { $0.id == lotId }
            refreshStoryProgress()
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
            googleAccount: googleAccount,
            onboardingCompleted: onboardingCompleted,
            onboardingStepIndex: onboardingStepIndex,
            buttonBotEnabled: buttonBotEnabled,
            themeMode: themeMode,
            accentPreset: accentPreset,
            designMode: designMode,
            backgroundStyle: backgroundStyle,
            glareStyle: glareStyle,
            musicTrack: musicTrack,
            selectedCategory: selectedCategory,
            marketEvent: marketEvent,
            balance: balance,
            safeVault: safeVault,
            debtAmount: debtAmount,
            totalProfit: totalProfit,
            bestDealProfit: bestDealProfit,
            purchasesCount: purchasesCount,
            salesCount: salesCount,
            spinsCount: spinsCount,
            dailyRouletteClaimedDay: dailyRouletteClaimedDay,
            rouletteStreak: rouletteStreak,
            mysteryOpenedCount: mysteryOpenedCount,
            customBadgeCount: customBadgeCount,
            workshopLevel: workshopLevel,
            xp: xp,
            worldDay: worldDay,
            bonusClaimed: bonusClaimed,
            googleBonusClaimed: googleBonusClaimed,
            phoneAnimationsEnabled: phoneAnimationsEnabled,
            soundEffectsEnabled: soundEffectsEnabled,
            musicEnabled: musicEnabled,
            selectedCity: selectedCity,
            selectedStreet: selectedStreet,
            selectedBranch: selectedBranch,
            bannedNicknames: bannedNicknames,
            storyChapters: storyChapters,
            businessBranches: businessBranches,
            inventory: inventory,
            chats: chats,
            dealsHistory: dealsHistory,
            spinHistory: spinHistory,
            aiHistory: aiHistory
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
        googleAccount = snap.googleAccount
        onboardingCompleted = snap.onboardingCompleted
        onboardingStepIndex = snap.onboardingStepIndex
        buttonBotEnabled = snap.buttonBotEnabled
        themeMode = snap.themeMode
        accentPreset = snap.accentPreset
        designMode = snap.designMode
        backgroundStyle = snap.backgroundStyle
        glareStyle = snap.glareStyle
        musicTrack = snap.musicTrack
        selectedCategory = snap.selectedCategory
        marketEvent = snap.marketEvent
        balance = snap.balance
        safeVault = snap.safeVault
        debtAmount = snap.debtAmount
        totalProfit = snap.totalProfit
        bestDealProfit = snap.bestDealProfit
        purchasesCount = snap.purchasesCount
        salesCount = snap.salesCount
        spinsCount = snap.spinsCount
        dailyRouletteClaimedDay = snap.dailyRouletteClaimedDay
        rouletteStreak = snap.rouletteStreak
        mysteryOpenedCount = snap.mysteryOpenedCount
        customBadgeCount = snap.customBadgeCount
        workshopLevel = snap.workshopLevel
        xp = snap.xp
        worldDay = snap.worldDay
        bonusClaimed = snap.bonusClaimed
        googleBonusClaimed = snap.googleBonusClaimed
        phoneAnimationsEnabled = snap.phoneAnimationsEnabled
        soundEffectsEnabled = snap.soundEffectsEnabled
        musicEnabled = snap.musicEnabled
        selectedCity = snap.selectedCity
        selectedStreet = snap.selectedStreet
        selectedBranch = snap.selectedBranch
        bannedNicknames = snap.bannedNicknames
        storyChapters = snap.storyChapters
        businessBranches = snap.businessBranches
        inventory = snap.inventory
        chats = snap.chats
        dealsHistory = snap.dealsHistory
        spinHistory = snap.spinHistory
        aiHistory = snap.aiHistory
        return true
    }

    public func resetGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        balance = 6500; safeVault = 0; debtAmount = 0; totalProfit = 0; bestDealProfit = 0
        purchasesCount = 0; salesCount = 0; spinsCount = 0; dailyRouletteClaimedDay = 0; rouletteStreak = 0
        mysteryOpenedCount = 0; customBadgeCount = 0; workshopLevel = 1; xp = 0; worldDay = 1
        bonusClaimed = false; buttonBotEnabled = false
        onboardingCompleted = false; onboardingStepIndex = 0; selectedTab = .market
        bannedNicknames.removeAll(); inventory.removeAll(); chats.removeAll(); dealsHistory.removeAll(); spinHistory.removeAll()
        setupStoryChapters(); setupDefaultBusiness(); setupDefaultAi(); refreshWorld(showBanner: false); persist()
        bannerMessage = "Прогресс сброшен! Старт с 6 500 грн."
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

            // Обязательный помощник при первом входе до завершения обучения
            if !vm.onboardingCompleted {
                let obSteps = vm.onboardingSteps()
                if !obSteps.isEmpty {
                    let safeIdx = min(max(0, vm.onboardingStepIndex), obSteps.count - 1)
                    let tip = obSteps[safeIdx]
                    ButtonPointerBotOverlay(
                        tip: tip,
                        palette: palette,
                        isOnboarding: true,
                        stepIndex: safeIdx,
                        totalSteps: obSteps.count,
                        onPrimaryAction: { vm.advanceOnboarding() },
                        onSkipOrClose: { vm.completeOnboardingWithGoodLuck() }
                    )
                    .zIndex(65)
                }
            } else if vm.buttonBotEnabled {
                let tips = vm.currentButtonTips()
                if !tips.isEmpty {
                    let tip = tips[vm.buttonTipIndex % tips.count]
                    ButtonPointerBotOverlay(
                        tip: tip,
                        palette: palette,
                        isOnboarding: false,
                        stepIndex: vm.buttonTipIndex % tips.count,
                        totalSteps: tips.count,
                        onPrimaryAction: { vm.nextButtonTip() },
                        onSkipOrClose: { vm.toggleButtonBot() }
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
        .sheet(isPresented: $showGoogleSheet) {
            OwnGoogleAccountSheet(vm: vm, palette: palette)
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

// MARK: - Own Google Account Registration & Sign-In (No Pre-filled Random Gmail)

struct OwnGoogleAccountSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var modeIsRegister: Bool = false
    @State private var emailInput: String = ""
    @State private var nameInput: String = ""
    @State private var nickInput: String = ""
    @State private var errorMsg: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            GameAppIconView(palette: palette, size: 46)
                            CartoonTermLabel(
                                term: vm.googleAccount.isSignedIn ? "Ваш аккаунт активен" : "Регистрация и вход в Google",
                                meaning: "Введите данные своего аккаунта вручную — готовые чужие адреса не подставляются.",
                                palette: palette
                            )
                        }
                        .padding(16).background(palette.card).cornerRadius(18)

                        Picker("Действие", selection: $modeIsRegister) {
                            Text("Войти").tag(false)
                            Text("Регистрация").tag(true)
                        }
                        .pickerStyle(.segmented)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Почта Google").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                            TextField("Введите вашу почту (например, имя@gmail.com)", text: $emailInput)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .foregroundColor(palette.textPrimary)
                                .padding(12).background(palette.bg).cornerRadius(12)

                            Text("Ваше имя").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                            TextField("Введите ваше имя", text: $nameInput)
                                .foregroundColor(palette.textPrimary)
                                .padding(12).background(palette.bg).cornerRadius(12)

                            if modeIsRegister {
                                Text("Никнейм в игре").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                                TextField("Придумайте никнейм", text: $nickInput)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .foregroundColor(palette.textPrimary)
                                    .padding(12).background(palette.bg).cornerRadius(12)
                            }

                            if let err = errorMsg {
                                Text(err).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(.red)
                            }

                            Button {
                                hideKeyboard()
                                let trimmedMail = emailInput.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard trimmedMail.contains("@"), trimmedMail.contains(".") else {
                                    errorMsg = "Введите корректный адрес электронной почты."
                                    return
                                }
                                if modeIsRegister && nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    errorMsg = "При регистрации укажите ваше имя."
                                    return
                                }
                                errorMsg = nil
                                vm.registerOrSignInGoogle(email: trimmedMail, fullName: nameInput, nickname: nickInput)
                                dismiss()
                            } label: {
                                Text(modeIsRegister ? "Зарегистрироваться через Google" : "Войти в свой аккаунт")
                                    .font(.system(.subheadline, design: .rounded).weight(.black))
                                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                            }
                        }
                        .padding(16).background(palette.card).cornerRadius(18)

                        if vm.googleAccount.isSignedIn {
                            Button(role: .destructive) {
                                vm.signOutGoogle()
                                dismiss()
                            } label: {
                                Text("Выйти из \(vm.googleAccount.email)")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(palette.card).cornerRadius(12)
                            }
                        }
                    }
                    .padding(18).padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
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
        "Как пройти сюжет?",
        "Как поднять деньги с мелочи?",
        "1400 + 900",
        "Придумай шутку"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            ZStack {
                                Circle().fill(palette.mint).frame(width: 36, height: 36)
                                Text("AI").font(.system(size: 13, weight: .black, design: .rounded)).foregroundColor(.black)
                            }
                            CartoonTermLabel(
                                term: "lvzh_AI",
                                meaning: "Советы по сложной экономике, сюжету и общим вопросам",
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
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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
                                Text("📦 Посылка (5 500)")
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
                                            editionBadge: listing.editionBadge, hasGlareWrap: listing.isRareEdition || vm.glareStyle != .classic,
                                            glareStyle: vm.glareStyle, palette: palette, width: 92, height: 108,
                                            phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                                        )

                                        VStack(alignment: .leading, spacing: 7) {
                                            HStack(spacing: 6) {
                                                Text(listing.item.title)
                                                    .font(.system(.subheadline, design: .rounded).weight(.black))
                                                    .foregroundColor(palette.textPrimary).lineLimit(1).minimumScaleFactor(0.85)
                                                if listing.isHotDeal {
                                                    Text("ТОРГ")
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
                                    .overlay(
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 17).stroke(palette.border, lineWidth: 2)
                                            if vm.glareStyle != .classic {
                                                GlareHighlightOverlay(cornerRadius: 17, tint: palette.mint, intensity: 0.12, style: vm.glareStyle)
                                            }
                                        }
                                    )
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
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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

    private var current: MarketListing { vm.listings.first(where: { $0.id == listing.id }) ?? listing }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 14) {
                            StudioProductArtworkView(
                                item: current.item, condition: current.condition, isNewItem: current.isNewItem,
                                editionBadge: current.editionBadge, hasGlareWrap: true, glareStyle: vm.glareStyle,
                                palette: palette, width: 106, height: 122, zoomed: true,
                                phoneAnimationsEnabled: vm.phoneAnimationsEnabled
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
                            CartoonTermLabel(term: "Доставка (\(formatGrn(vm.currentDeliveryFee)))", meaning: "Учитывается при покупке", palette: palette)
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
                                Text(current.isChecked ? "Проверено ✓" : "Осмотр (350)")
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
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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
                                Text("Апгрейд (\(formatGrn(vm.workshopLevel * 6500)))")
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
                    glareStyle: vm.glareStyle, palette: palette, width: 86, height: 100,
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
                        Text(lot.hasGlareWrap ? "Блик ✓" : "Блик (400)")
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
                            Text("Батарея (850)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isPolished {
                        Button { vm.polishLot(lot.id) } label: {
                            Text("Чистка (450)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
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
                    vm.listLotForSale(lot.id, price: max(600, p))
                }
                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 13).padding(.vertical, 12).background(palette.accent).foregroundColor(.white).cornerRadius(11)
            }
        }
        .padding(16).background(palette.card).overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.border, lineWidth: 2)).cornerRadius(18)
    }
}

// MARK: - Chats Tab

struct ChatsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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
            BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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
                                ForEach(["-200 грн", "+200 грн", "Скидку?", "Состояние?", "Привет"], id: \.self) { label in
                                    Button {
                                        switch label {
                                        case "-200 грн": vm.adjustOffer(in: chatId, delta: -200)
                                        case "+200 грн": vm.adjustOffer(in: chatId, delta: 200)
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

// MARK: - Business, Storyline & Rich Leaderboard Tab

struct BusinessTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @State private var branchRenameDrafts: [UUID: String] = [:]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

                ScrollView {
                    VStack(spacing: 16) {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Касса: \(formatGrn(vm.businessPendingTotal))")
                                    .font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Капитал: \(formatGrn(vm.netWorth))")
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

                        // Сюжетная линия
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Сюжет lvzh_shop").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                            ForEach(vm.storyChapters) { ch in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: ch.isClaimed ? "checkmark.circle.fill" : "flag.circle.fill")
                                        .foregroundColor(ch.isClaimed ? palette.mint : palette.gold)
                                        .font(.title3)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(ch.chapterTitle)
                                            .font(.system(.caption, design: .rounded).weight(.black))
                                            .foregroundColor(palette.textPrimary)
                                        Text(ch.goalDescription)
                                            .font(.system(.caption2, design: .rounded))
                                            .foregroundColor(palette.textSecondary)
                                        Text("Награда: +\(formatGrn(ch.rewardCash))")
                                            .font(.system(.caption2, design: .rounded).weight(.bold))
                                            .foregroundColor(ch.isClaimed ? palette.mint : palette.accent)
                                    }
                                    Spacer()
                                }
                                .padding(11).background(palette.bg).cornerRadius(12)
                            }
                        }
                        .padding(14).background(palette.card).cornerRadius(16)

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
                                            Text("Ур. (\(branch.level * 11000))").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.accent).foregroundColor(.white).cornerRadius(9)
                                        }
                                        Button { vm.hireBranchStaff(branch.id) } label: {
                                            Text("Штат (5500)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.mint).foregroundColor(.black).cornerRadius(9)
                                        }
                                        Button { vm.boostBranchAds(branch.id) } label: {
                                            Text("Реклама (4800)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                                        }
                                    }
                                } else {
                                    Button { vm.openBusinessBranch(branch.id) } label: {
                                        Text("Открыть за 22 000 грн (+\(formatGrn(branch.dailyIncome))/день)")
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
                                Button { vm.moveToSafe(amount: 1000) } label: {
                                    Text("В сейф 1 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                                }
                                Button { vm.withdrawFromSafe(amount: 1000) } label: {
                                    Text("Снять 1 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).foregroundColor(palette.textPrimary).cornerRadius(10)
                                }
                                if vm.debtAmount == 0 {
                                    Button { vm.takeLoan() } label: {
                                        Text("Займ 8 000").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(10)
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
                                    Text("#\(entry.rank)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(entry.rank <= 3 ? palette.gold : palette.textSecondary).frame(width: 30)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(entry.nickname).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(entry.isPlayer ? palette.mint : palette.textPrimary)
                                        Text(entry.roleTitle).font(.system(size: 10, design: .rounded)).foregroundColor(palette.textSecondary)
                                    }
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
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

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
                                        let res = vm.spinLuckyWheel(extraBonus: 1200, labelPrefix: "Ежедневный")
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
                            CartoonTermLabel(term: "Фоновая мелодия", meaning: "Выбор музыки в фоне", palette: palette)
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

// MARK: - Settings View (Glare Choice, Background Choice, Own Google Account)

struct SettingsContentView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool
    @Binding var showGameAiSheet: Bool

    var body: some View {
        ZStack {
            BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            GameAppIconView(palette: palette, size: 46)
                            CartoonTermLabel(
                                term: "Аккаунт Google",
                                meaning: "Войдите в свой аккаунт или зарегистрируйтесь вручную",
                                palette: palette
                            )
                        }
                        HStack(spacing: 12) {
                            Circle().fill(Color.fromHex(vm.googleAccount.badgeColorHex)).frame(width: 42, height: 42)
                                .overlay(Text(vm.googleAccount.avatarInitials).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(.white))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("@\(vm.activeDisplayName)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                Text(vm.googleAccount.isSignedIn ? vm.googleAccount.email : "Не выполнено")
                                    .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                            }
                            Spacer()
                            Button(vm.googleAccount.isSignedIn ? "Сменить" : "Войти") { showGoogleSheet = true }
                                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }

                        Button { vm.toggleButtonBot() } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "hand.point.up.left.fill")
                                Text(vm.buttonBotEnabled ? "Подсказки по кнопкам включены ✓" : "Включить подсказки по кнопкам")
                            }
                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                        }

                        Button { showGameAiSheet = true; CartoonSoundEngine.shared.playSfx(.ai) } label: {
                            HStack(spacing: 8) {
                                Text("AI").font(.system(size: 13, weight: .black, design: .rounded))
                                Text("Открыть lvzh_AI")
                            }
                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.mint).foregroundColor(.black).cornerRadius(12)
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 14) {
                        CartoonTermLabel(term: "Фоны, блики, цвета и звук", meaning: "Настрой оформление под себя", palette: palette)

                        Text("Фон").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                        Picker("Фон", selection: $vm.backgroundStyle) {
                            ForEach(BackgroundStripeStyle.allCases, id: \.self) { b in Text(b.rawValue).tag(b) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.backgroundStyle) { _ in vm.persist() }

                        Text("Блики").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                        Picker("Блики", selection: $vm.glareStyle) {
                            ForEach(GlareEffectStyle.allCases, id: \.self) { g in Text(g.rawValue).tag(g) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.glareStyle) { _ in vm.persist() }

                        Text("Карточки").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
                        Picker("Режим дизайна", selection: $vm.designMode) {
                            ForEach(DesignStyleMode.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.designMode) { _ in vm.persist() }

                        Text("Тема").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textSecondary)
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

                        if !vm.bonusClaimed {
                            Button { vm.claimLvzhDrop() } label: {
                                Text("Забрать бонус от lvzh (+1 500 грн)").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.gold).foregroundColor(.black).cornerRadius(12)
                            }
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("О приложении").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        Text("Создатели: @\(vm.activeDisplayName) и Максим").font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.accent)
                        Text("Версия 1.2").font(.system(.caption, design: .rounded).weight(.semibold)).foregroundColor(palette.textSecondary)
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

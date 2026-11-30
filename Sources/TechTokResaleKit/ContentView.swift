import SwiftUI
import PassKit
import AVFoundation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Formatting, Math & Smart Dialogue Helpers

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

private func roundToHundreds(_ value: Double, minFloor: Int = 500) -> Int {
    let rounded = Int((value / 100.0).rounded()) * 100
    return max(minFloor, rounded)
}

private func hideKeyboard() {
    #if canImport(UIKit)
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
}

private func copyToClipboard(_ text: String) {
    #if canImport(UIKit)
    UIPasteboard.general.string = text
    #endif
}

private func formatNumberClean(_ val: Double) -> String {
    if abs(val.rounded() - val) < 0.0001 {
        return "\(Int(val.rounded()))"
    }
    return String(format: "%.2f", val)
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
            return "Будет \(mathAns). Нужен расчёт по закупке, ремонту, аренде или контрактам в lvzh_shop?"
        } else {
            return "Посчитал — \(mathAns). По «\(contextTitle)» сейчас ориентир \(formatGrn(offer))."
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
            return "Над lvzh_shop работали @\(playerName) и Максим. Спрашивай про контракты, экономику, ремонт, донат или на любую тему."
        }
        if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("йо") {
            return "Привет! Я lvzh_AI. Помогу с контрактами, перепродажей, репутацией, точками бизнеса и обычными вопросами."
        }
        if low.contains("шут") || low.contains("прикол") || low.contains("анекдот") {
            return "Заходит перекуп в мастерскую с 6 500 грн, видит битый телефон и говорит: «Скинь ещё 300, мне на новую батарею и аренду точки»."
        }
        if low.contains("как играт") || low.contains("совет") || low.contains("стратег") || low.contains("бизнес") || low.contains("контракт") {
            return "Бери лоты с плюсом после ремонта и доставки, закрывай активные контракты до дедлайна и следи за кассой — открытые точки списывают аренду каждый день."
        }
        if low.contains("донат") || low.contains("моно") || low.contains("оплат") {
            return "В разделе доната доступны пакеты 1, 5 и 10 грн с начислением монет в игру после подтверждения платежа."
        }
        if low.contains("ты кто") || low.contains("кто ты") {
            return "Я твой помощник lvzh_AI внутри lvzh_shop. Помогаю с расчётами, контрактами, стратегией и быстрыми вопросами."
        }
        return "Понял тебя! Уточни по «\(trimmed)» — отвечу коротко и по делу."
    }

    if low.contains("ты кто") || low.contains("кто ты") {
        return "Я по «\(contextTitle)» на связи. Сейчас ориентир по цене — \(formatGrn(offer)). Торгуемся или берёшь?"
    }
    if low.contains("как дела") || low.contains("как сам") || low.contains("чо как") || low.contains("чё как") {
        return "Всё в норме, держу «\(contextTitle)» за \(formatGrn(offer)). Как тебе вариант?"
    }
    if low.contains("нет") || low.contains("неа") || low.contains("не хочу") || low.contains("дорого") {
        let lowerOffer = roundToHundreds(Double(offer) * 0.94, minFloor: 500)
        return "Понял, тогда могу предложить \(formatGrn(lowerOffer)) за «\(contextTitle)». Так устроит?"
    }
    if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("цена") || low.contains("сколько") {
        let nextOffer = roundToHundreds(Double(offer) * 0.95, minFloor: 500)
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

// MARK: - Real Payment Gateway (Apple Pay / Backend / Payment Link)

public struct MonobankDonatePackage: Identifiable, Codable, Sendable {
    public let id: String
    public let grnAmount: Int
    public let coinsReward: Int
    public let badgeText: String
    public let subtitle: String
}

private let monobankDonatePackages: [MonobankDonatePackage] = [
    MonobankDonatePackage(id: "mono_1", grnAmount: 1, coinsReward: 300, badgeText: "СТАРТ", subtitle: "Пакет 1 грн"),
    MonobankDonatePackage(id: "mono_5", grnAmount: 5, coinsReward: 1800, badgeText: "ПОПУЛЯРНЫЙ", subtitle: "Пакет 5 грн"),
    MonobankDonatePackage(id: "mono_10", grnAmount: 10, coinsReward: 4200, badgeText: "МАКСИМУМ", subtitle: "Пакет 10 грн")
]

public struct PaymentReceipt: Codable, Sendable, Identifiable {
    public let id: String
    public let grnAmount: Int
    public let coinsGranted: Int
    public let cardDestination: String
    public let method: String
    public let timestamp: String
}

@MainActor
final class RealPaymentGateway: NSObject, PKPaymentAuthorizationViewControllerDelegate {
    static let shared = RealPaymentGateway()

    var merchantIdentifier: String = "merchant.com.lvzhshop.donate"
    var checkoutEndpointURL: URL? = nil
    var paymentPageURL: URL? = nil
    let destinationCard = "4874 0700 7340 9268"

    private var activeCompletion: ((Result<PaymentReceipt, String>) -> Void)?
    private var currentPackage: MonobankDonatePackage?

    func chargePackage(_ pack: MonobankDonatePackage, completion: @escaping (Result<PaymentReceipt, String>) -> Void) {
        currentPackage = pack
        activeCompletion = completion

        if let url = checkoutEndpointURL {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            let payload: [String: Any] = [
                "amount_uah": pack.grnAmount,
                "currency": "UAH",
                "coins_reward": pack.coinsReward,
                "card_destination": destinationCard.replacingOccurrences(of: " ", with: "")
            ]
            request.httpBody = try? JSONSerialization.data(withJSONObject: payload)

            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    let cb = self.activeCompletion
                    self.activeCompletion = nil
                    if let error = error {
                        cb?(.failure("Ошибка сети оплаты: \(error.localizedDescription)"))
                        return
                    }
                    guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                          let data = data,
                          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                          (json["paid"] as? Bool) == true else {
                        cb?(.failure("Сервер не подтвердил списание. Деньги не списаны."))
                        return
                    }
                    let txId = (json["transaction_id"] as? String) ?? String(UUID().uuidString.prefix(8)).uppercased()
                    cb?(.success(PaymentReceipt(
                        id: txId,
                        grnAmount: pack.grnAmount,
                        coinsGranted: pack.coinsReward,
                        cardDestination: self.destinationCard,
                        method: "Card / Gateway",
                        timestamp: Self.nowStamp()
                    )))
                }
            }.resume()
            return
        }

        if !merchantIdentifier.hasPrefix("merchant.com.lvzhshop"),
           PKPaymentAuthorizationViewController.canMakePayments(usingNetworks: [.visa, .mastercard]),
           let topVC = topViewController() {
            let req = PKPaymentRequest()
            req.merchantIdentifier = merchantIdentifier
            req.countryCode = "UA"
            req.currencyCode = "UAH"
            req.supportedNetworks = [.visa, .mastercard]
            req.merchantCapabilities = .threeDSecure
            req.paymentSummaryItems = [
                PKPaymentSummaryItem(label: "lvzh_shop • \(pack.coinsReward) монет", amount: NSDecimalNumber(value: pack.grnAmount))
            ]
            if let vc = PKPaymentAuthorizationViewController(paymentRequest: req) {
                vc.delegate = self
                topVC.present(vc, animated: true)
                return
            }
        }

        if let pageURL = paymentPageURL {
            #if canImport(UIKit)
            var comps = URLComponents(url: pageURL, resolvingAgainstBaseURL: false)
            var items = comps?.queryItems ?? []
            items.append(URLQueryItem(name: "amount", value: "\(pack.grnAmount)"))
            items.append(URLQueryItem(name: "coins", value: "\(pack.coinsReward)"))
            comps?.queryItems = items
            let target = comps?.url ?? pageURL
            let cb = self.activeCompletion
            self.activeCompletion = nil
            UIApplication.shared.open(target) { opened in
                DispatchQueue.main.async {
                    if opened {
                        cb?(.failure("Открыта страница оплаты \(pack.grnAmount) грн. Начисление произойдёт после подтверждения оплаты."))
                    } else {
                        cb?(.failure("Не удалось открыть страницу оплаты."))
                    }
                }
            }
            return
            #endif
        }

        let cb = self.activeCompletion
        self.activeCompletion = nil
        cb?(.failure("Реальное списание не настроено: укажи Merchant ID Apple Pay, checkoutEndpointURL или paymentPageURL для карты \(destinationCard)."))
    }

    nonisolated func paymentAuthorizationViewController(
        _ controller: PKPaymentAuthorizationViewController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {
        let hasToken = !payment.token.paymentData.isEmpty
        if !hasToken {
            completion(PKPaymentAuthorizationResult(status: .failure, errors: []))
            return
        }
        completion(PKPaymentAuthorizationResult(status: .success, errors: []))
        Task { @MainActor in
            guard let pack = self.currentPackage else { return }
            let receipt = PaymentReceipt(
                id: "AP-\(String(UUID().uuidString.prefix(6)))",
                grnAmount: pack.grnAmount,
                coinsGranted: pack.coinsReward,
                cardDestination: self.destinationCard,
                method: "Apple Pay",
                timestamp: Self.nowStamp()
            )
            self.activeCompletion?(.success(receipt))
            self.activeCompletion = nil
        }
    }

    nonisolated func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
        controller.dismiss(animated: true) {
            Task { @MainActor in
                if let cb = self.activeCompletion {
                    cb(.failure("Оплата отменена. Деньги не списаны."))
                    self.activeCompletion = nil
                }
            }
        }
    }

    private static func nowStamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "dd.MM HH:mm"
        return f.string(from: Date())
    }

    private func topViewController() -> UIViewController? {
        #if canImport(UIKit)
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        var root = scenes.first(where: { $0.activationState == .foregroundActive })?.windows.first(where: { $0.isKeyWindow })?.rootViewController
        while let presented = root?.presentedViewController {
            root = presented
        }
        return root
        #else
        return nil
        #endif
    }
}

// MARK: - Donate Sheet

struct MonobankDonateSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPack: MonobankDonatePackage = monobankDonatePackages[1]
    @State private var copiedCard: Bool = false
    @State private var isCharging: Bool = false
    @State private var statusMessage: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette, style: vm.backgroundStyle)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.black)
                                    .frame(width: 50, height: 50)
                                Text("mono")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Донат • Monobank")
                                    .font(.system(.headline, design: .rounded).weight(.black))
                                    .foregroundColor(palette.textPrimary)
                                Text("Баланс: \(formatGrn(vm.balance)) • Репутация: \(vm.reputation)%")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .foregroundColor(palette.mint)
                            }
                        }
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(18)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Карта получателя Monobank")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(palette.textSecondary)

                            HStack {
                                Text(RealPaymentGateway.shared.destinationCard)
                                    .font(.system(.title3, design: .monospaced).weight(.black))
                                    .foregroundColor(palette.textPrimary)
                                Spacer()
                                Button {
                                    copyToClipboard(RealPaymentGateway.shared.destinationCard.replacingOccurrences(of: " ", with: ""))
                                    copiedCard = true
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: copiedCard ? "checkmark.circle.fill" : "doc.on.doc.fill")
                                        Text(copiedCard ? "Скопировано" : "Копировать")
                                    }
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .padding(.horizontal, 11).padding(.vertical, 8)
                                    .background(palette.mint).foregroundColor(.black).cornerRadius(10)
                                }
                            }
                        }
                        .padding(16).background(palette.card).cornerRadius(18)

                        VStack(spacing: 12) {
                            ForEach(monobankDonatePackages) { pack in
                                let active = (selectedPack.id == pack.id)
                                Button { selectedPack = pack } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack(spacing: 8) {
                                                Text("\(pack.grnAmount) грн")
                                                    .font(.system(.title3, design: .rounded).weight(.black))
                                                    .foregroundColor(palette.textPrimary)
                                                Text(pack.badgeText)
                                                    .font(.system(size: 10, weight: .black, design: .rounded))
                                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                                    .background(active ? palette.gold : palette.bg)
                                                    .foregroundColor(active ? .black : palette.textSecondary)
                                                    .cornerRadius(6)
                                            }
                                            Text(pack.subtitle)
                                                .font(.system(.caption, design: .rounded))
                                                .foregroundColor(palette.textSecondary)
                                        }
                                        Spacer()
                                        Text("+\(formatGrn(pack.coinsReward))")
                                            .font(.system(.subheadline, design: .rounded).weight(.black))
                                            .foregroundColor(palette.mint)
                                    }
                                    .padding(15)
                                    .background(active ? palette.elevatedCard : palette.card)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(active ? palette.gold : palette.border, lineWidth: active ? 2.5 : 1.5)
                                    )
                                    .cornerRadius(16)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        Button {
                            isCharging = true
                            vm.startRealDonateCharge(pack: selectedPack) { result in
                                isCharging = false
                                switch result {
                                case .success(let r):
                                    statusMessage = "Оплата \(r.grnAmount) грн подтверждена (\(r.method), ID \(r.id)). Начислено +\(formatGrn(r.coinsGranted))."
                                case .failure(let err):
                                    statusMessage = err
                                }
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if isCharging { ProgressView().tint(.black) }
                                Image(systemName: "creditcard.fill")
                                Text("Списать \(selectedPack.grnAmount) грн → +\(formatGrn(selectedPack.coinsReward))")
                            }
                            .font(.system(.subheadline, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 15)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(14)
                        }
                        .disabled(isCharging)

                        if !vm.donateReceipts.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("История оплат").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                ForEach(vm.donateReceipts.prefix(5)) { r in
                                    HStack {
                                        Text("\(r.grnAmount) грн • \(r.method) (\(r.timestamp))")
                                            .font(.system(.caption2, design: .rounded).weight(.bold))
                                            .foregroundColor(palette.textPrimary)
                                        Spacer()
                                        Text("+\(formatGrn(r.coinsGranted))")
                                            .font(.system(.caption2, design: .rounded).weight(.black))
                                            .foregroundColor(palette.mint)
                                    }
                                    .padding(8).background(palette.bg).cornerRadius(8)
                                }
                            }
                            .padding(14).background(palette.card).cornerRadius(16)
                        }
                    }
                    .padding(18).padding(.bottom, 28)
                }
            }
            .navigationTitle("Донат Monobank")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .alert("Платёж", isPresented: Binding(
                get: { statusMessage != nil },
                set: { if !$0 { statusMessage = nil } }
            )) {
                Button("ОК") { statusMessage = nil }
            } message: {
                Text(statusMessage ?? "")
            }
        }
    }
}

// MARK: - Tutorial Banner

public enum TutorialTaskKind: String, Codable, Sendable {
    case buyFirstLot
    case sellInChat
    case finishTutorial
}

public struct GuidedTutorialStep: Identifiable, Sendable {
    public let id: String
    public let stepNumber: Int
    public let title: String
    public let instruction: String
    public let buttonLabel: String
    public let actionKind: TutorialTaskKind
}

struct GuidedTutorialBannerView: View {
    let step: GuidedTutorialStep
    let totalSteps: Int
    let palette: ThemePalette
    let onDoStep: () -> Void
    let onSkip: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(palette.gold).frame(width: 30, height: 30)
                    Text("\(step.stepNumber)")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.black)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("ОБУЧЕНИЕ • ШАГ \(step.stepNumber) ИЗ \(totalSteps)")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundColor(palette.mint)
                    Text(step.title)
                        .font(.system(.subheadline, design: .rounded).weight(.black))
                        .foregroundColor(.white)
                }
                Spacer()
                Button("Пропустить") { onSkip() }
                    .font(.system(.caption2, design: .rounded).weight(.bold))
                    .foregroundColor(.white.opacity(0.75))
            }

            Text(step.instruction)
                .font(.system(.caption, design: .rounded))
                .foregroundColor(.white.opacity(0.92))

            Button { onDoStep() } label: {
                HStack(spacing: 6) {
                    Text(step.buttonLabel)
                    Image(systemName: "play.fill")
                }
                .font(.system(.caption, design: .rounded).weight(.black))
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(palette.mint).foregroundColor(.black).cornerRadius(10)
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [palette.headerTop.opacity(0.96), palette.headerBottom.opacity(0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.gold.opacity(0.85), lineWidth: 1.8))
        .cornerRadius(16)
        .padding(.horizontal, 14)
        .padding(.bottom, 58)
    }
}

// MARK: - Background Styles & Glare Styles

public enum BackgroundStripeStyle: String, CaseIterable, Codable, Sendable {
    case diagonal = "Полосы"
    case waves = "Волны"
    case grid = "Сетка"
    case minimal = "Чистый фон"
}

public enum GlareEffectStyle: String, CaseIterable, Codable, Sendable {
    case classic = "Классика"
    case prism = "Призма"
    case neonBeam = "Неон-луч"
    case soft = "Мягкий"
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
                    ForEach(0..<5, id: \.self) { idx in
                        let offsetShift = CGFloat(idx - 2) * 120
                        let stripeColor: Color = {
                            switch idx % 3 {
                            case 0: return palette.accent.opacity(palette.isDark ? 0.12 : 0.09)
                            case 1: return palette.mint.opacity(palette.isDark ? 0.09 : 0.10)
                            default: return palette.gold.opacity(palette.isDark ? 0.08 : 0.09)
                            }
                        }()
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(stripeColor)
                            .frame(width: geo.size.width * 1.35, height: 38)
                            .rotationEffect(.degrees(-20))
                            .offset(x: 0, y: offsetShift)
                    }

                case .waves:
                    ForEach(0..<4, id: \.self) { idx in
                        let yPos = CGFloat(idx) * 180 + 70
                        Capsule()
                            .fill(idx % 2 == 0 ? palette.accent.opacity(0.10) : palette.mint.opacity(0.10))
                            .frame(width: geo.size.width * 1.15, height: 48)
                            .offset(x: idx % 2 == 0 ? -20 : 20, y: yPos - geo.size.height * 0.45)
                    }

                case .grid:
                    VStack(spacing: 52) {
                        ForEach(0..<10, id: \.self) { _ in
                            HStack(spacing: 52) {
                                ForEach(0..<6, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(palette.textPrimary.opacity(0.07), lineWidth: 1)
                                        .frame(width: 34, height: 34)
                                }
                            }
                        }
                    }

                case .minimal:
                    Circle()
                        .fill(palette.accent.opacity(0.09))
                        .frame(width: 260, height: 260)
                        .offset(x: geo.size.width * 0.28, y: -geo.size.height * 0.25)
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
    var intensity: Double = 0.20
    var style: GlareEffectStyle = .classic

    var body: some View {
        Group {
            switch style {
            case .classic:
                LinearGradient(
                    stops: [
                        .init(color: tint.opacity(0.0), location: 0.0),
                        .init(color: tint.opacity(intensity), location: 0.25),
                        .init(color: tint.opacity(0.02), location: 0.50),
                        .init(color: tint.opacity(intensity * 0.65), location: 0.75),
                        .init(color: tint.opacity(0.0), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

            case .prism:
                LinearGradient(
                    colors: [
                        Color.cyan.opacity(intensity * 0.75),
                        Color.pink.opacity(intensity * 0.55),
                        Color.yellow.opacity(intensity * 0.65),
                        Color.clear
                    ],
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                )

            case .neonBeam:
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.0),
                        .init(color: .clear, location: 0.36),
                        .init(color: tint.opacity(intensity), location: 0.50),
                        .init(color: .clear, location: 0.64),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

            case .soft:
                RadialGradient(
                    colors: [tint.opacity(intensity * 0.7), .clear],
                    center: .topLeading,
                    startRadius: 4,
                    endRadius: 100
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

// MARK: - Emblems & Labels

struct NeuralNetworkEmblemView: View {
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [palette.mint, palette.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 34, height: 34)
                    .overlay(Circle().stroke(Color.white.opacity(0.75), lineWidth: 1.4))
                Text("AI")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(.black)
            }
        }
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
                .overlay(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous).stroke(Color.white.opacity(0.8), lineWidth: 2))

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
        }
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
            self.border = Color.white.opacity(0.22)
        } else {
            self.bg = Color(red: 0.95, green: 0.97, blue: 1.00)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.98, green: 0.99, blue: 1.00)
            self.headerTop = Color(red: 0.09, green: 0.24, blue: 0.44)
            self.headerBottom = Color(red: 0.05, green: 0.62, blue: 0.72)
            self.textPrimary = Color(red: 0.07, green: 0.10, blue: 0.18)
            self.textSecondary = Color(red: 0.34, green: 0.40, blue: 0.50)
            self.border = Color(red: 0.08, green: 0.12, blue: 0.20).opacity(0.14)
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

public struct ActiveContract: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let title: String
    public let requiredCategory: BuyCategory
    public let payoutCash: Int
    public let penaltyCash: Int
    public let deadlineDay: Int
    public var isCompleted: Bool = false
    public var isFailed: Bool = false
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
    var tutorialStepIndex: Int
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
    var reputation: Int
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
    var donatedGrnTotal: Int
    var phoneAnimationsEnabled: Bool
    var soundEffectsEnabled: Bool
    var musicEnabled: Bool
    var selectedCity: String
    var selectedStreet: String
    var selectedBranch: String
    var bannedNicknames: [String]
    var storyChapters: [StoryChapter]
    var activeContracts: [ActiveContract]
    var donateReceipts: [PaymentReceipt]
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
                        colors: [Color(red: 0.11, green: 0.14, blue: 0.22), Color(red: 0.18, green: 0.22, blue: 0.34)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(editionBadge == .lvzhGold ? palette.gold : Color.white.opacity(0.22), lineWidth: 1.6)
                )
                .frame(width: width, height: height)

            hardwareBody(scale: scale)

            if hasGlareWrap || editionBadge == .megaGlare || zoomed {
                GlareHighlightOverlay(cornerRadius: 16, tint: palette.mint, intensity: 0.20, style: glareStyle)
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
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor.opacity(0.9), item.secondaryColor.opacity(0.8), Color.white.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
            RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.06, green: 0.09, blue: 0.16), item.accentColor.opacity(0.42), Color(red: 0.08, green: 0.12, blue: 0.22)], startPoint: .top, endPoint: .bottom))
                .frame(width: w - 4.5, height: h - 4.5)
            VStack(spacing: 2.5) {
                HStack(spacing: 2.5) { realLens(); realLens() }
                realLens()
            }
            .padding(3).background(Color.black.opacity(0.68)).cornerRadius(6)
            .offset(x: -w * 0.16, y: -h * 0.15)
        }
    }

    private func realLens() -> some View {
        Circle()
            .fill(RadialGradient(colors: [Color(red: 0.18, green: 0.42, blue: 0.78), .black], center: .topLeading, startRadius: 0.5, endRadius: 4.5))
            .frame(width: 7.5, height: 7.5)
    }

    @ViewBuilder
    private func realisticLaptopBody(scale: CGFloat) -> some View {
        let w = width * 0.72 * scale
        let h = height * 0.40 * scale
        VStack(spacing: 1.5) {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor.opacity(0.75), Color(red: 0.10, green: 0.16, blue: 0.30)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color.gray.opacity(0.7))
                .frame(width: w * 1.14, height: 6)
        }
    }

    @ViewBuilder
    private func realisticConsoleBody(scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(LinearGradient(colors: [Color.white.opacity(0.92), Color.gray.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: width * 0.68 * scale, height: height * 0.44 * scale)
    }

    @ViewBuilder
    private func realisticCarBody(scale: CGFloat) -> some View {
        let w = width * 0.76 * scale
        VStack(spacing: -2) {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor], startPoint: .leading, endPoint: .trailing))
                .frame(width: w, height: 22 * scale)
            HStack(spacing: w * 0.44) {
                Circle().fill(Color.black).frame(width: 11, height: 11)
                Circle().fill(Color.black).frame(width: 11, height: 11)
            }
        }
    }

    @ViewBuilder
    private func realisticVacuumBody(scale: CGFloat) -> some View {
        Circle()
            .fill(LinearGradient(colors: [item.accentColor, Color.black], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: 46 * scale, height: 46 * scale)
    }

    @ViewBuilder
    private func realisticTabletBody(scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(LinearGradient(colors: [item.accentColor.opacity(0.7), Color(red: 0.09, green: 0.14, blue: 0.26)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: width * 0.62 * scale, height: height * 0.64 * scale)
    }

    @ViewBuilder
    private func realisticAudioBody(scale: CGFloat) -> some View {
        HStack(spacing: 14 * scale) {
            RoundedRectangle(cornerRadius: 6).fill(item.accentColor).frame(width: 12 * scale, height: 24 * scale)
            RoundedRectangle(cornerRadius: 6).fill(item.secondaryColor).frame(width: 12 * scale, height: 24 * scale)
        }
    }

    @ViewBuilder
    private func realisticWatchBody(scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(item.accentColor)
            .frame(width: 34 * scale, height: 40 * scale)
    }
}

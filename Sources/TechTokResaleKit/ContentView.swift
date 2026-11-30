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
            if b != 0 { return formatNumberClean(a / b) }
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
        if low.contains("как играт") || low.contains("совет") || low.contains("стратег") || low.contains("бизнес") || low.contains("контракт") {
            return "Бери лоты с плюсом после ремонта и доставки, закрывай активные контракты до дедлайна и следи за кассой — открытые точки списывают аренду каждый день."
        }
        if low.contains("донат") || low.contains("моно") || low.contains("оплат") {
            return "В разделе доната доступны пакеты 1, 5 и 10 грн с начислением монет в игру после подтверждения платежа."
        }
        return "Понял тебя! Уточни по «\(trimmed)» — отвечу коротко и по делу."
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

// MARK: - Payment Gateway (Apple Pay / Backend / Payment Link)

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

// MARK: - Tutorial & Visual Theme Helpers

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
                ForEach(0..<5, id: \.self) { idx in
                    let offsetShift = CGFloat(idx - 2) * 120
                    let stripeColor: Color = idx % 2 == 0
                        ? palette.accent.opacity(palette.isDark ? 0.12 : 0.09)
                        : palette.mint.opacity(palette.isDark ? 0.09 : 0.10)
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(stripeColor)
                        .frame(width: geo.size.width * 1.35, height: 38)
                        .rotationEffect(.degrees(-20))
                        .offset(x: 0, y: offsetShift)
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

struct NeuralNetworkEmblemView: View {
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [palette.mint, palette.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 34, height: 34)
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
                .fill(LinearGradient(colors: [palette.accent, palette.gold, palette.mint], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size, height: size)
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

// MARK: - Enums & Models

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Яркий неон"
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неоновый взрыв"
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Яркий поп"
    case neonCyber = "Неон-аркада"
}

public enum PriceTagTheme: String, CaseIterable, Codable, Sendable {
    case emerald = "Изумруд", gold = "Золото", violet = "Неон", ruby = "Рубин"

    var bg: Color {
        switch self {
        case .emerald: return Color(red: 0.06, green: 0.78, blue: 0.48)
        case .gold: return Color(red: 1.00, green: 0.80, blue: 0.14)
        case .violet: return Color(red: 0.62, green: 0.28, blue: 1.00)
        case .ruby: return Color(red: 0.98, green: 0.22, blue: 0.40)
        }
    }

    var fg: Color {
        self == .gold ? .black : .white
    }
}

public enum CustomEditionBadge: String, CaseIterable, Codable, Sendable {
    case none = "Обычный"
    case lvzhGold = "LVZH GOLD"
    case proVerified = "LVZH SEAL"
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

public enum MarketEvent: String, CaseIterable, Codable, Sendable {
    case phoneRush = "Спрос на телефоны (+8%)"
    case pcBoom = "Спрос на компы и консоли (+8%)"
    case autoWave = "Спрос на машины (+7%)"
    case calmWorld = "Ровный день на рынке"
}

public enum VisualArtworkKind: String, Codable, Sendable {
    case phonePro, laptopPro, consolePad, sportCar, vacuumJet, tabletPro, audioGear, watchDrone
}

struct ThemePalette {
    let isDark: Bool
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

    init(mode: AppThemeMode, preset: CartoonAccentPreset) {
        self.isDark = (mode == .dark)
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
    public let artwork: VisualArtworkKind
    public let uniqueCode: String

    var accentColor: Color {
        switch colorHex.lowercased() {
        case "purple": return .purple
        case "teal": return .teal
        case "red": return .red
        case "green": return .green
        case "orange": return .orange
        case "gold": return .yellow
        default: return .blue
        }
    }
}

public struct SellerProfile: Codable, Sendable {
    public let nickname: String
    public let rating: Double
    public let isScammer: Bool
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
    public var isSold: Bool = false
}

public struct InventoryLot: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let item: CatalogLotItem
    public let buyPrice: Int
    public var spentOnPrep: Int = 0
    public var condition: LotCondition
    public var isNewItem: Bool = false
    public var hasBatterySwap: Bool = false
    public var listedPrice: Int? = nil

    public var totalInvested: Int { buyPrice + spentOnPrep }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.05 : 1.0
        let batMult = hasBatterySwap ? 1.04 : 1.0
        return Int(Double(item.marketPrice) * condition.priceMultiplier * newMult * batMult)
    }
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
    public let isScammer: Bool
    public var askingPrice: Int
    public var currentOffer: Int
    public var messages: [ChatMessage]
    public var isClosed: Bool = false
}

public struct AiChatEntry: Identifiable, Codable, Sendable {
    public var id: UUID = UUID()
    public let fromUser: Bool
    public let text: String
}

struct ProductCardThumb: View {
    let item: CatalogLotItem
    let isNewItem: Bool
    let palette: ThemePalette
    var width: CGFloat = 86
    var height: CGFloat = 100

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.11, green: 0.14, blue: 0.22), item.accentColor.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: width, height: height)

            VStack(spacing: 6) {
                Text(isNewItem ? "НОВЫЙ" : "Б/У")
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(isNewItem ? palette.mint : Color.black.opacity(0.75))
                    .foregroundColor(isNewItem ? .black : .white)
                    .cornerRadius(5)

                Image(systemName: item.category.icon)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)

                Text(item.brand.uppercased())
                    .font(.system(size: 7.5, weight: .black, design: .rounded))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color.black.opacity(0.75))
                    .foregroundColor(.white)
                    .cornerRadius(5)
            }
        }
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
    private let saveKey = "lvzh_shop_clean_v1"

    @Published public var onboardingCompleted: Bool = false
    @Published public var tutorialStepIndex: Int = 0
    @Published public var selectedTab: GameTabSelection = .market
    @Published public var themeMode: AppThemeMode = .dark
    @Published public var accentPreset: CartoonAccentPreset = .mintPop
    @Published public var backgroundStyle: BackgroundStripeStyle = .diagonal
    @Published public var selectedCategory: BuyCategory = .phones
    @Published public var marketEvent: MarketEvent = .phoneRush
    @Published public var onlyProfitable: Bool = false
    @Published public var searchText: String = ""

    @Published public var playerNickname: String = "player_lvzh"
    @Published public var selectedCity: String = "Киев"
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (450 грн)"

    @Published public var balance: Int = 6500
    @Published public var safeVault: Int = 0
    @Published public var debtAmount: Int = 0
    @Published public var reputation: Int = 65
    @Published public var totalProfit: Int = 0
    @Published public var purchasesCount: Int = 0
    @Published public var salesCount: Int = 0
    @Published public var workshopLevel: Int = 1
    @Published public var xp: Int = 0
    @Published public var worldDay: Int = 1

    @Published public var storyChapters: [StoryChapter] = []
    @Published public var activeContracts: [ActiveContract] = []
    @Published public var donateReceipts: [PaymentReceipt] = []
    @Published public var businessBranches: [BusinessBranch] = []
    @Published public var catalog: [CatalogLotItem] = []
    @Published public var listings: [MarketListing] = []
    @Published public var inventory: [InventoryLot] = []
    @Published public var chats: [ChatSession] = []
    @Published public var aiHistory: [AiChatEntry] = []
    @Published public var bannerMessage: String? = nil

    public var currentDeliveryFee: Int {
        max(150, 450 - (workshopLevel - 1) * 40)
    }

    public var businessPendingTotal: Int {
        businessBranches.filter { $0.isOpen }.reduce(0) { $0 + $1.pendingCash }
    }

    public var netWorth: Int {
        let stockVal = inventory.reduce(0) { $0 + $1.currentValue }
        let bizVal = businessBranches.filter { $0.isOpen }.reduce(0) { $0 + $1.level * 18000 }
        return balance + safeVault + stockVal + bizVal + businessPendingTotal - debtAmount
    }

    public var filteredListings: [MarketListing] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return listings.filter { item in
            guard !item.isSold && item.item.category == selectedCategory else { return false }
            if onlyProfitable && estimatedNetProfit(for: item) <= 0 { return false }
            if !q.isEmpty {
                return item.item.title.lowercased().contains(q) || item.item.brand.lowercased().contains(q)
            }
            return true
        }
        .sorted { estimatedNetProfit(for: $0) > estimatedNetProfit(for: $1) }
    }

    public init() {
        catalog = buildCatalog()
        setupStory()
        setupBusiness()
        aiHistory = [AiChatEntry(fromUser: false, text: "Привет! Я lvzh_AI. Подскажу по контрактам, ремонту, аренде и донату.")]
        generateContractIfNeeded()
        refreshWorld(showBanner: false)
    }

    public func activeTutorialStep() -> GuidedTutorialStep? {
        guard !onboardingCompleted else { return nil }
        let steps: [GuidedTutorialStep] = [
            GuidedTutorialStep(id: "t1", stepNumber: 1, title: "Купи первый лот", instruction: "Возьми недорогой лот в «Покупках» или нажми кнопку ниже.", buttonLabel: "Купить лот", actionKind: .buyFirstLot),
            GuidedTutorialStep(id: "t2", stepNumber: 2, title: "Выставь в чат", instruction: "Перейди на «Склад» и выставь лот покупателю.", buttonLabel: "На склад", actionKind: .sellInChat),
            GuidedTutorialStep(id: "t3", stepNumber: 3, title: "Свободный режим", instruction: "Закрывай контракты до дедлайна и открывай точки бизнеса.", buttonLabel: "Завершить", actionKind: .finishTutorial)
        ]
        return steps[min(max(0, tutorialStepIndex), steps.count - 1)]
    }

    public func executeTutorialStep() {
        guard let step = activeTutorialStep() else { return }
        switch step.actionKind {
        case .buyFirstLot:
            if let cheap = listings.filter({ !$0.isSold && ($0.askPrice + currentDeliveryFee) <= balance }).sorted(by: { $0.askPrice < $1.askPrice }).first {
                buyListing(cheap, price: cheap.askPrice)
            }
            tutorialStepIndex = 1
        case .sellInChat:
            selectedTab = .stock
            if let first = inventory.first, first.listedPrice == nil {
                listLotForSale(first.id, price: max(600, first.currentValue))
            }
            tutorialStepIndex = 2
        case .finishTutorial:
            onboardingCompleted = true
            tutorialStepIndex = 0
            bannerMessage = "Обучение завершено!"
        }
    }

    public func skipTutorial() {
        onboardingCompleted = true
        tutorialStepIndex = 0
    }

    public func startRealDonateCharge(pack: MonobankDonatePackage, completion: @escaping (Result<PaymentReceipt, String>) -> Void) {
        RealPaymentGateway.shared.chargePackage(pack) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let receipt):
                self.balance += receipt.coinsGranted
                self.xp += receipt.grnAmount * 20
                self.reputation = min(100, self.reputation + 2)
                self.donateReceipts.insert(receipt, at: 0)
                self.bannerMessage = "Оплата \(receipt.grnAmount) грн прошла! +\(formatGrn(receipt.coinsGranted))"
                completion(.success(receipt))
            case .failure(let msg):
                self.bannerMessage = msg
                completion(.failure(msg))
            }
        }
    }

    public func estimatedNetProfit(for listing: MarketListing) -> Int {
        let targetSell = Int(Double(listing.item.marketPrice) * LotCondition.refurbished.priceMultiplier)
        return targetSell - listing.askPrice - listing.condition.baseRepairCost - currentDeliveryFee
    }

    private func buildCatalog() -> [CatalogLotItem] {
        let raw: [(BuyCategory, String, String, String, Int, String, VisualArtworkKind)] = [
            (.phones, "Xiaomi", "Redmi 12C", "64 ГБ • Бюджет", 3800, "blue", .phonePro),
            (.phones, "Apple", "iPhone 12", "128 ГБ • OLED", 13500, "purple", .phonePro),
            (.phones, "Apple", "iPhone 14 Pro", "128 ГБ • ProMotion", 28500, "gold", .phonePro),
            (.computers, "Lenovo", "IdeaPad Slim 3", "8/256 ГБ • Офис", 11500, "blue", .laptopPro),
            (.computers, "Apple", "MacBook Air M1", "8/256 ГБ • Retina", 26500, "gold", .laptopPro),
            (.consoles, "Sony", "PlayStation 5 Slim", "1 ТБ • Диск", 20500, "blue", .consolePad),
            (.consoles, "Nintendo", "Switch OLED", "64 ГБ • 7\"", 12000, "red", .consolePad),
            (.cars, "Daewoo", "Lanos 1.5", "Бюджет • На ходу", 68000, "teal", .sportCar),
            (.cars, "Volkswagen", "Golf VII", "1.4 TSI • Автомат", 260000, "blue", .sportCar),
            (.vacuums, "Dyson", "Dyson V12 Slim", "Беспроводной", 17500, "purple", .vacuumJet),
            (.tablets, "Apple", "iPad 10", "64 ГБ • Wi-Fi", 14500, "teal", .tabletPro),
            (.audio, "Apple", "AirPods Pro 2", "USB-C • Шумодав", 8500, "blue", .audioGear),
            (.wearables, "DJI", "DJI Mini 3", "Дрон • 4K камера", 16500, "orange", .watchDrone)
        ]

        return raw.enumerated().map { idx, r in
            CatalogLotItem(category: r.0, brand: r.1, title: r.2, spec: r.3, marketPrice: r.4, colorHex: r.5, artwork: r.6, uniqueCode: "LVZH-\(100 + idx)")
        }
    }

    private func setupStory() {
        storyChapters = [
            StoryChapter(id: 1, chapterTitle: "Глава 1. Первая сделка", goalDescription: "Сделай 1 покупку и 1 продажу.", rewardCash: 2500, rewardXp: 50, isClaimed: false),
            StoryChapter(id: 2, chapterTitle: "Глава 2. Мастерская", goalDescription: "Улучши мастерскую до 2 уровня.", rewardCash: 4500, rewardXp: 80, isClaimed: false),
            StoryChapter(id: 3, chapterTitle: "Глава 3. Своя точка", goalDescription: "Открой точку бизнеса.", rewardCash: 8000, rewardXp: 120, isClaimed: false)
        ]
    }

    private func setupBusiness() {
        businessBranches = [
            BusinessBranch(name: "Точка lvzh_shop #1", districtName: "Центр", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 1400, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Авто-точка lvzh #2", districtName: "Автозона", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2200, pendingCash: 0, isOpen: false)
        ]
    }

    public func refreshStoryProgress() {
        for i in storyChapters.indices where !storyChapters[i].isClaimed {
            let ok: Bool
            switch storyChapters[i].id {
            case 1: ok = purchasesCount >= 1 && salesCount >= 1
            case 2: ok = workshopLevel >= 2
            case 3: ok = businessBranches.contains(where: { $0.isOpen })
            default: ok = false
            }
            if ok {
                storyChapters[i].isClaimed = true
                balance += storyChapters[i].rewardCash
                xp += storyChapters[i].rewardXp
                bannerMessage = "Сюжет: \(storyChapters[i].chapterTitle) пройден! +\(formatGrn(storyChapters[i].rewardCash))"
            }
        }
    }

    public func generateContractIfNeeded() {
        var open = activeContracts.filter { !$0.isCompleted && !$0.isFailed }
        guard open.count < 2 else { return }
        let cat = BuyCategory.allCases.randomElement() ?? .phones
        let payout = roundToHundreds(Double.random(in: 3500...8500))
        open.append(ActiveContract(title: "Заказ: продать \(cat.rawValue)", requiredCategory: cat, payoutCash: payout, penaltyCash: roundToHundreds(Double(payout) * 0.45), deadlineDay: worldDay + 3))
        activeContracts = open
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        let openBranches = businessBranches.filter { $0.isOpen }.count
        for i in businessBranches.indices where businessBranches[i].isOpen {
            businessBranches[i].pendingCash += businessBranches[i].dailyIncome
        }
        let upkeep = openBranches * 900
        if upkeep > 0 {
            if balance >= upkeep { balance -= upkeep }
            else { debtAmount += (upkeep - balance); balance = 0 }
        }
        for i in activeContracts.indices where !activeContracts[i].isCompleted && !activeContracts[i].isFailed && worldDay > activeContracts[i].deadlineDay {
            activeContracts[i].isFailed = true
            reputation = max(0, reputation - 5)
            debtAmount += activeContracts[i].penaltyCash
        }
        generateContractIfNeeded()

        let sellers = [
            SellerProfile(nickname: "alex_lvzh", rating: 4.9, isScammer: false),
            SellerProfile(nickname: "pupsik_99", rating: 4.8, isScammer: false),
            SellerProfile(nickname: "scam_bazar", rating: 2.3, isScammer: true)
        ]

        listings = catalog.enumerated().map { idx, item in
            let cond: LotCondition = idx % 3 == 0 ? .good : (idx % 2 == 0 ? .weakPart : .dirtyBug)
            let seller = sellers[idx % sellers.count]
            let ask = roundToHundreds(Double(item.marketPrice) * cond.priceMultiplier * 0.88, minFloor: 1000)
            return MarketListing(item: item, askPrice: ask, condition: cond, isNewItem: idx % 3 == 0, seller: seller, storyDetail: "Лот \(item.title) (\(item.spec)). Код: \(item.uniqueCode).", priceTagTheme: PriceTagTheme.allCases[idx % PriceTagTheme.allCases.count], isHotDeal: idx % 2 == 0)
        }
        if showBanner { bannerMessage = "Наступил день \(worldDay)!" }
    }

    public func buyListing(_ listing: MarketListing, price: Int) {
        guard let idx = listings.firstIndex(where: { $0.id == listing.id }), !listings[idx].isSold else { return }
        let total = price + currentDeliveryFee
        guard balance >= total else { bannerMessage = "Нужно \(formatGrn(total))"; return }
        balance -= total
        purchasesCount += 1
        listings[idx].isSold = true
        inventory.insert(InventoryLot(item: listing.item, buyPrice: price, spentOnPrep: currentDeliveryFee, condition: listing.condition, isNewItem: listing.isNewItem), at: 0)
        refreshStoryProgress()
        bannerMessage = "Куплено: \(listing.item.title)"
    }

    public func openSellerChat(for listing: MarketListing) {
        let startOffer = roundToHundreds(Double(listing.askPrice) * 0.90, minFloor: 800)
        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title,
            category: listing.item.category,
            partnerName: listing.seller.nickname,
            isScammer: listing.seller.isScammer,
            askingPrice: listing.askPrice,
            currentOffer: startOffer,
            messages: [
                ChatMessage(isFromUser: true, text: "Привет! Отдашь \(listing.item.title) за \(formatGrn(startOffer))?", time: "12:00"),
                ChatMessage(isFromUser: false, text: "Привет! Прошу \(formatGrn(listing.askPrice)), давай обсудим.", time: "12:00")
            ]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
    }

    public func repairLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let cost = inventory[idx].condition.baseRepairCost
        guard cost > 0, balance >= cost else { bannerMessage = "Недостаточно средств или ремонт не нужен"; return }
        balance -= cost
        inventory[idx].spentOnPrep += cost
        inventory[idx].condition = .refurbished
        bannerMessage = "Отремонтировано за \(formatGrn(cost))"
    }

    public func listLotForSale(_ lotId: UUID, price: Int) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let clamped = roundToHundreds(Double(min(price, Int(Double(lot.item.marketPrice) * 1.15))), minFloor: 600)
        inventory[idx].listedPrice = clamped
        let initial = roundToHundreds(Double(clamped) * 0.88, minFloor: 500)
        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id),
            title: lot.item.title,
            category: lot.item.category,
            partnerName: "kira_lvzh",
            isScammer: false,
            askingPrice: clamped,
            currentOffer: initial,
            messages: [ChatMessage(isFromUser: false, text: "Привет! Заберу \(lot.item.title) за \(formatGrn(initial)).", time: "12:05")]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: clean, time: "12:10"))
        if !chats[idx].isClosed {
            let reply = generateSmartReply(for: clean, contextTitle: chats[idx].title, offer: chats[idx].currentOffer, city: selectedCity, branch: selectedBranch, isScammer: chats[idx].isScammer, isAiAssistant: false, playerName: playerNickname)
            chats[idx].messages.append(ChatMessage(isFromUser: false, text: reply, time: "12:10"))
        }
    }

    public func completeDeal(in chatId: UUID) {
        guard let idx = chats.firstIndex(where: { $0.id == chatId }), !chats[idx].isClosed else { return }
        let price = chats[idx].currentOffer
        switch chats[idx].kind {
        case .buyingFromSeller(let listingId):
            let total = price + currentDeliveryFee
            guard balance >= total else { bannerMessage = "Нужно \(formatGrn(total))"; return }
            balance -= total
            purchasesCount += 1
            if let lIdx = listings.firstIndex(where: { $0.id == listingId }) {
                listings[lIdx].isSold = true
                inventory.insert(InventoryLot(item: listings[lIdx].item, buyPrice: price, spentOnPrep: currentDeliveryFee, condition: listings[lIdx].condition, isNewItem: listings[lIdx].isNewItem), at: 0)
            }
            chats[idx].isClosed = true
            refreshStoryProgress()
            bannerMessage = "Куплено за \(formatGrn(price))!"

        case .sellingToBuyer(let lotId):
            let lot = inventory.first(where: { $0.id == lotId })
            let profit = price - (lot?.totalInvested ?? 0)
            balance += price
            salesCount += 1
            totalProfit += profit
            reputation = min(100, reputation + 1)
            if let cat = lot?.item.category {
                for cIdx in activeContracts.indices where !activeContracts[cIdx].isCompleted && !activeContracts[cIdx].isFailed && activeContracts[cIdx].requiredCategory == cat {
                    activeContracts[cIdx].isCompleted = true
                    balance += activeContracts[cIdx].payoutCash
                }
                generateContractIfNeeded()
            }
            chats[idx].isClosed = true
            inventory.removeAll { $0.id == lotId }
            refreshStoryProgress()
            bannerMessage = "Продано за \(formatGrn(price))!"
        }
    }

    public func openBusinessBranch(_ id: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == id }), !businessBranches[idx].isOpen else { return }
        guard balance >= 22000 else { bannerMessage = "Нужно 22 000 грн"; return }
        balance -= 22000
        businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome
        refreshStoryProgress()
        bannerMessage = "Открыта \(businessBranches[idx].name)!"
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else { bannerMessage = "В кассе 0 грн"; return }
        balance += total
        totalProfit += total
        for i in businessBranches.indices { businessBranches[i].pendingCash = 0 }
        bannerMessage = "Собрано \(formatGrn(total))!"
    }

    public func spinWheel() -> String {
        guard balance >= 2000 else { return "Нужно 2 000 грн" }
        balance -= 2000
        if Int.random(in: 1...100) <= 40 {
            let prize = [3400, 4200, 5200].randomElement() ?? 3800
            balance += prize
            return "Выигрыш +\(formatGrn(prize))!"
        } else {
            return "Проигрыш (-2 000 грн)"
        }
    }

    public func askAi(_ q: String) {
        let clean = q.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        aiHistory.append(AiChatEntry(fromUser: true, text: clean))
        let ans = generateSmartReply(for: clean, contextTitle: selectedCategory.rawValue, offer: balance, city: selectedCity, branch: selectedBranch, isScammer: false, isAiAssistant: true, playerName: playerNickname)
        aiHistory.append(AiChatEntry(fromUser: false, text: ans))
    }

    public func resetGame() {
        balance = 6500; safeVault = 0; debtAmount = 0; reputation = 65; totalProfit = 0
        purchasesCount = 0; salesCount = 0; workshopLevel = 1; xp = 0; worldDay = 1
        onboardingCompleted = false; tutorialStepIndex = 0
        inventory.removeAll(); chats.removeAll(); donateReceipts.removeAll()
        setupStory(); setupBusiness(); generateContractIfNeeded(); refreshWorld(showBanner: false)
        bannerMessage = "Прогресс сброшен!"
    }
}

// MARK: - Main ContentView & Tabs

public struct ContentView: View {
    @StateObject private var vm = LvzhShopViewModel()
    @State private var showAiSheet = false
    @State private var showDonateSheet = false
    @State private var showSettingsSheet = false

    public init() {}

    public var body: some View {
        let palette = ThemePalette(mode: vm.themeMode, preset: vm.accentPreset)

        ZStack(alignment: .bottom) {
            TabView(selection: $vm.selectedTab) {
                MarketScreen(vm: vm, palette: palette, showAiSheet: $showAiSheet, showDonateSheet: $showDonateSheet, showSettingsSheet: $showSettingsSheet)
                    .tag(GameTabSelection.market).tabItem { Label("Покупки", systemImage: "bag.fill") }

                StockScreen(vm: vm, palette: palette)
                    .tag(GameTabSelection.stock).tabItem { Label("Склад", systemImage: "shippingbox.fill") }

                ChatsScreen(vm: vm, palette: palette)
                    .tag(GameTabSelection.chats).tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                BusinessScreen(vm: vm, palette: palette)
                    .tag(GameTabSelection.business).tabItem { Label("Бизнес", systemImage: "storefront.fill") }

                RouletteScreen(vm: vm, palette: palette)
                    .tag(GameTabSelection.roulette).tabItem { Label("Рулетка", systemImage: "die.face.5.fill") }
            }
            .tint(palette.accent)
            .preferredColorScheme(palette.isDark ? .dark : .light)

            if let step = vm.activeTutorialStep() {
                GuidedTutorialBannerView(step: step, totalSteps: 3, palette: palette, onDoStep: { vm.executeTutorialStep() }, onSkip: { vm.skipTutorial() })
                    .zIndex(50)
            }

            if let msg = vm.bannerMessage {
                HStack {
                    Text(msg).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(.white)
                    Spacer()
                    Button("×") { vm.bannerMessage = nil }.foregroundColor(.white)
                }
                .padding(12).background(Color.black.opacity(0.9)).cornerRadius(14).padding(.horizontal, 16).padding(.bottom, 58).zIndex(60)
            }
        }
        .sheet(isPresented: $showDonateSheet) { MonobankDonateSheetView(vm: vm, palette: palette) }
        .sheet(isPresented: $showAiSheet) { AiAssistantSheet(vm: vm, palette: palette) }
        .sheet(isPresented: $showSettingsSheet) { SettingsSheet(vm: vm, palette: palette, showDonateSheet: $showDonateSheet) }
    }
}

struct MarketScreen: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showAiSheet: Bool
    @Binding var showDonateSheet: Bool
    @Binding var showSettingsSheet: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        GameAppIconView(palette: palette, size: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("lvzh_shop • День \(vm.worldDay)").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(palette.mint)
                            Text("\(formatGrn(vm.balance)) • Реп. \(vm.reputation)%").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(.white)
                        }
                        Spacer()
                        Button("Донат") { showDonateSheet = true }
                            .font(.system(.caption2, design: .rounded).weight(.black)).padding(.horizontal, 9).padding(.vertical, 7).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                        NeuralNetworkEmblemView(palette: palette) { showAiSheet = true }
                        Button { showSettingsSheet = true } label: { Image(systemName: "gearshape.fill").foregroundColor(.white).padding(7).background(Color.white.opacity(0.18)).clipShape(Circle()) }
                        Button { vm.refreshWorld() } label: { Image(systemName: "arrow.clockwise").foregroundColor(.black).padding(8).background(palette.mint).clipShape(Circle()) }
                    }
                    .padding(14).background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(BuyCategory.allCases, id: \.self) { cat in
                                Button { vm.selectedCategory = cat } label: {
                                    Text(cat.rawValue)
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(vm.selectedCategory == cat ? palette.accent : palette.card)
                                        .foregroundColor(vm.selectedCategory == cat ? .white : palette.textPrimary).cornerRadius(10)
                                }
                            }
                        }.padding(.horizontal, 14).padding(.vertical, 10)
                    }

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(vm.filteredListings) { listing in
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack(spacing: 12) {
                                        ProductCardThumb(item: listing.item, isNewItem: listing.isNewItem, palette: palette)
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(listing.item.title).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                            Text(listing.item.spec).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                            Text("\(formatGrn(listing.askPrice)) • \(listing.condition.rawValue)").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                                        }
                                        Spacer()
                                    }
                                    HStack(spacing: 10) {
                                        Button("Торг в чате") { vm.openSellerChat(for: listing) }
                                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                        Button("Купить (\(formatGrn(listing.askPrice + vm.currentDeliveryFee)))") { vm.buyListing(listing, price: listing.askPrice) }
                                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                    }
                                }.padding(14).background(palette.card).cornerRadius(16)
                            }
                        }.padding(14).padding(.bottom, 80)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct StockScreen: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(vm.inventory) { lot in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 12) {
                                    ProductCardThumb(item: lot.item, isNewItem: lot.isNewItem, palette: palette, width: 76, height: 88)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lot.item.title).font(.system(.headline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                        Text("Вложено: \(formatGrn(lot.totalInvested)) • Оценка: \(formatGrn(lot.currentValue))").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                        Text("Состояние: \(lot.condition.rawValue)").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(lot.condition.badgeColor)
                                    }
                                }
                                HStack(spacing: 10) {
                                    if lot.condition.baseRepairCost > 0 {
                                        Button("Ремонт (\(formatGrn(lot.condition.baseRepairCost)))") { vm.repairLot(lot.id) }
                                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                                    }
                                    Button("Выставить за \(formatGrn(lot.currentValue))") { vm.listLotForSale(lot.id, price: lot.currentValue) }
                                        .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                }
                            }.padding(14).background(palette.card).cornerRadius(16)
                        }
                    }.padding(14).padding(.bottom, 80)
                }
            }
            .navigationTitle("Склад")
        }
    }
}

struct ChatsScreen: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(vm.chats) { chat in
                            NavigationLink {
                                SingleChatView(vm: vm, chatId: chat.id, palette: palette)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("@\(chat.partnerName)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                        Text(chat.title).font(.system(.caption, design: .rounded)).foregroundColor(palette.accent)
                                    }
                                    Spacer()
                                    Text(chat.isClosed ? "Закрыто" : formatGrn(chat.currentOffer)).font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.mint)
                                }.padding(14).background(palette.card).cornerRadius(15)
                            }.buttonStyle(.plain)
                        }
                    }.padding(14).padding(.bottom, 80)
                }
            }
            .navigationTitle("Чаты")
        }
    }
}

struct SingleChatView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let chatId: UUID
    let palette: ThemePalette
    @State private var draft = ""

    private var chat: ChatSession? { vm.chats.first(where: { $0.id == chatId }) }

    var body: some View {
        ZStack {
            BackgroundStripesView(palette: palette)
            VStack(spacing: 0) {
                if let chat = chat {
                    HStack {
                        Text("@\(chat.partnerName) • \(formatGrn(chat.currentOffer))").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        Spacer()
                        if !chat.isClosed {
                            Button("Сделка") { vm.completeDeal(in: chatId) }
                                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                        }
                    }.padding(14).background(palette.card)

                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(chat.messages) { m in
                                HStack {
                                    if m.isFromUser { Spacer() }
                                    Text(m.text).font(.system(.subheadline, design: .rounded)).foregroundColor(m.isFromUser ? .white : palette.textPrimary).padding(12).background(m.isFromUser ? palette.accent : palette.card).cornerRadius(14)
                                    if !m.isFromUser { Spacer() }
                                }
                            }
                        }.padding(14)
                    }

                    HStack {
                        TextField("Написать...", text: $draft).padding(10).background(palette.bg).cornerRadius(12)
                        Button("Отправить") { vm.sendMessage(in: chatId, text: draft); draft = "" }
                            .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 10).background(palette.accent).foregroundColor(.white).cornerRadius(12)
                    }.padding(12).background(palette.card)
                }
            }
        }
        .navigationTitle(chat?.title ?? "Чат").navigationBarTitleDisplayMode(.inline)
    }
}

struct BusinessScreen: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)
                ScrollView {
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Касса точек: \(formatGrn(vm.businessPendingTotal))").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Общий капитал: \(formatGrn(vm.netWorth))").font(.system(.caption, design: .rounded)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button("Забрать") { vm.collectBusinessCash() }
                                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 14).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                        }.padding(16).background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing)).cornerRadius(16)

                        ForEach(vm.storyChapters) { ch in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ch.chapterTitle).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text(ch.goalDescription).font(.system(.caption2, design: .rounded)).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                Text(ch.isClaimed ? "Готово ✓" : "+\(formatGrn(ch.rewardCash))").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(ch.isClaimed ? palette.mint : palette.gold)
                            }.padding(12).background(palette.card).cornerRadius(12)
                        }

                        ForEach(vm.businessBranches) { b in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(b.name).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                    Text(b.isOpen ? "Доход: +\(formatGrn(b.dailyIncome))/день" : "Открытие: 22 000 грн").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                if !b.isOpen {
                                    Button("Открыть") { vm.openBusinessBranch(b.id) }
                                        .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                }
                            }.padding(14).background(palette.card).cornerRadius(14)
                        }
                    }.padding(14).padding(.bottom, 80)
                }
            }
            .navigationTitle("Бизнес")
        }
    }
}

struct RouletteScreen: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @State private var status = "Ставка 2 000 грн (40% выигрыш / 60% проигрыш)"

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundStripesView(palette: palette)
                VStack(spacing: 16) {
                    Text(status).font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary).multilineTextAlignment(.center)
                    Button("Крутить (2 000 грн)") { status = vm.spinWheel() }
                        .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14).background(palette.gold).foregroundColor(.black).cornerRadius(14)
                    Spacer()
                }.padding(18)
            }
            .navigationTitle("Рулетка")
        }
    }
}

struct AiAssistantSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss
    @State private var q = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(vm.aiHistory) { item in
                            HStack {
                                if item.fromUser { Spacer() }
                                Text(item.text).padding(12).background(item.fromUser ? palette.accent : palette.card).foregroundColor(item.fromUser ? .white : palette.textPrimary).cornerRadius(14)
                                if !item.fromUser { Spacer() }
                            }
                        }
                    }.padding(14)
                }
                HStack {
                    TextField("Спросить lvzh_AI...", text: $q).padding(10).background(palette.bg).cornerRadius(12)
                    Button("Отправить") { vm.askAi(q); q = "" }.padding(.horizontal, 12).padding(.vertical, 10).background(palette.mint).foregroundColor(.black).cornerRadius(12)
                }.padding(12).background(palette.card)
            }
            .navigationTitle("lvzh_AI").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

struct SettingsSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showDonateSheet: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Button("Донат Monobank (1 / 5 / 10 грн)") {
                    dismiss()
                    showDonateSheet = true
                }
                .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.gold).foregroundColor(.black).cornerRadius(12)

                Button("Перезапустить обучение") { vm.onboardingCompleted = false; vm.tutorialStepIndex = 0; dismiss() }
                    .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.mint).foregroundColor(.black).cornerRadius(12)

                Picker("Тема", selection: $vm.themeMode) {
                    ForEach(AppThemeMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)

                Button(role: .destructive) { vm.resetGame(); dismiss() } label: {
                    Text("Сбросить прогресс").frame(maxWidth: .infinity).padding(.vertical, 12).background(palette.card).cornerRadius(12)
                }
                Spacer()
            }
            .padding(18)
            .navigationTitle("Настройки").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

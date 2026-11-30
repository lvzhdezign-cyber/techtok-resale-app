import SwiftUI
import AVFoundation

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
            return "По расчёту для «\(trimmed)» получается \(mathAns). Если нужно применить это к бюджету или торгу в lvzh_shop — скажи!"
        } else {
            return "Прикинул: \(trimmed) = \(mathAns). Кстати, по «\(contextTitle)» сейчас держим \(formatGrn(offer)) — как тебе?"
        }
    }

    if isScammer && !isAiAssistant {
        if low.contains("кто") || low.contains("ты") {
            return "Я тут по делу — продаю «\(contextTitle)» за \(formatGrn(offer)). Давай быстрее без лишних вопросов!"
        }
        return "По «\(trimmed)»: не тяни время, скидывай задаток \(formatGrn(offer)) сейчас и забирай «\(contextTitle)»."
    }

    if isAiAssistant {
        if low.contains("создател") || low.contains("кто сделал") || low.contains("автор") || low.contains("максим") {
            return "Игру lvzh_shop создали @\(playerName) и Максим. Но я отвечаю вообще на любые вопросы — и про игру, и про всё остальное!"
        }
        if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("йо") {
            return "Привет! Я lvzh_AI. Спрашивай о чём угодно: про игры, код, жизнь, идеи, науку, советы или тактику в lvzh_shop."
        }
        if low.contains("шут") || low.contains("прикол") || low.contains("анекдот") {
            return "Прикол дня: перекуп зашёл в магазин, увидел цену на 500 грн ниже рынка и по привычке начал торговаться сам с собой."
        }
        if low.contains("как играт") || low.contains("совет") || low.contains("стратег") || low.contains("бизнес") {
            return "В lvzh_shop лучше всего: 1) брать лоты с плюсовой выгодой или под ремонт/ребилд, 2) качать мастерскую и склад, 3) открывать точки бизнеса, нанимать штат и вовремя забирать кассу."
        }
        if low.contains("почему небо") || low.contains("небо голубое") {
            return "Небо кажется голубым из-за рэлеевского рассеяния солнечного света в атмосфере: короткие синие волны рассеиваются сильнее длинных красных."
        }
        if low.contains("что такое") || low.contains("кто такой") || low.contains("зачем") || low.contains("почему") || low.contains("как ") || low.contains("что ") || low.contains("где ") || low.contains("когда ") {
            return "Отвечаю по вопросу «\(trimmed)»: если это вопрос вне игры — суть в том, что любая система работает лучше, когда понятна причина и цель. Если это про lvzh_shop — сейчас у нас \(contextTitle) и баланс \(formatGrn(offer)). Уточни, если хочешь разбор глубже!"
        }
        return "Отвечаю на «\(trimmed)»: я понимаю вопросы на любые темы — не только про lvzh_shop. Напиши конкретнее, что тебе разобрать: факт, совет, идею или шаг в игре."
    }

    if low.contains("ты кто") || low.contains("кто ты") {
        return "Я \(contextTitle.contains("lvzh") ? "участник lvzh_shop" : "продавец/покупатель в lvzh_shop") — торгуемся за «\(contextTitle)» по цене \(formatGrn(offer)). А ты как сам?"
    }
    if low.contains("как дела") || low.contains("как сам") || low.contains("чо как") || low.contains("чё как") {
        return "Дела отлично, день идёт бодро! По «\(contextTitle)» сейчас ориентир \(formatGrn(offer)). О чём ещё спросишь?"
    }
    if low.contains("погод") || low.contains("настроен") || low.contains("жизн") || low.contains("фильм") || low.contains("игр") || low.contains("музык") {
        return "Настроение рабочее! По теме «\(trimmed)» скажу так: главное — не спешить и держать фокус. Если возвращаться к «\(contextTitle)», то сейчас цена \(formatGrn(offer))."
    }
    if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("цена") || low.contains("сколько") {
        let nextOffer = max(1000, Int(Double(offer) * 0.95 / 100) * 100)
        return "По «\(trimmed)» могу подвинуться до \(formatGrn(nextOffer)) за «\(contextTitle)». Подходит?"
    }
    if low.contains("состоян") || low.contains("батаре") || low.contains("экран") || low.contains("дефект") || low.contains("работает") {
        return "По состоянию «\(contextTitle)»: всё честно описано в карточке — можно проверить, доработать на складе и выгодно пустить в дело."
    }
    if low.contains("достав") || low.contains("город") || low.contains("отправ") || low.contains("почт") {
        return "Отправка идёт в \(city) через \(branch). Упакуем аккуратно."
    }
    if low.contains("привет") || low.contains("хай") || low.contains("здаров") || low.contains("добрый") {
        return "Привет! Рад пообщаться. Можем обсудить и «\(contextTitle)» (\(formatGrn(offer))), и любую другую тему!"
    }
    if low.contains("да") || low.contains("ок") || low.contains("окей") || low.contains("договорились") || low.contains("беру") {
        return "Отлично, фиксируем \(formatGrn(offer)) за «\(contextTitle)» и закрываем сделку!"
    }

    return "По вопросу «\(trimmed)»: отвечу прямо — всё реально, главное посчитать выгоду. По «\(contextTitle)» сейчас \(formatGrn(offer)). Продолжим болтать или оформляем?"
}

// MARK: - 100 Features & Fun Tricks Catalog

public enum GameTabSelection: Int, CaseIterable, Codable, Sendable {
    case market = 0
    case stock = 1
    case chats = 2
    case business = 3
    case roulette = 4

    var title: String {
        switch self {
        case .market: return "Покупки"
        case .stock: return "Склад"
        case .chats: return "Чаты"
        case .business: return "Бизнес"
        case .roulette: return "Рулетка"
        }
    }
}

public struct HundredFeatureItem: Identifiable, Sendable {
    public let id: Int
    public let title: String
    public let category: String
    public let description: String
    public let isFunTrick: Bool
}

private func buildOneHundredFeatures() -> [HundredFeatureItem] {
    let items: [(String, String, String, Bool)] = [
        ("Обязательный гид-персонаж при входе", "Обучение", "Встречает при запуске, ведёт по всем 5 вкладкам и объясняет каждый элемент.", false),
        ("Пояснения на каждом блоке бизнеса", "Навигация", "Везде подписано, что делает кнопка, касса, штат, реклама, сейф и займ.", false),
        ("Реалистичные студийные фото товаров", "Визуал", "Объёмные корпуса, блики, модули камер, экраны, колёса и тени у каждого лота.", false),
        ("Свободные ответы lvzh_AI вне игры", "ИИ", "Нейросеть отвечает на любые вопросы: факты, расчёты, шутки, советы и игру.", false),
        ("Свободные ответы собеседников в чатах", "Чаты", "Продавцы и покупатели отвечают на вопросы о жизни, настроении, сделке и мелочах.", false),
        ("Мини-калькулятор в чатах и AI", "Утилиты", "Быстро считает простые выражения вида 1200 + 850 или 5000 / 2 прямо в диалоге.", false),
        ("Быстрые кнопки вопросов в чате", "Чаты", "Готовые кнопки «Кто ты?», «Как дела?», «Скидку?», «Состояние?» и торг в один тап.", false),
        ("Анти-скам жалоба с наградой", "Безопасность", "Подозрительных продавцов и покупателей можно забанить и получить +2 000 грн.", false),
        ("Фильтр забаненных аккаунтов", "Безопасность", "Забаненные ники больше не мешают в ленте товаров.", false),
        ("Безопасная сделка в комнате чата", "Чаты", "Оформление покупки или продажи прямо из переписки по согласованной цене.", false),
        ("Каталог из 52 товаров в 8 категориях", "Покупки", "416 лотов: телефоны, компы, консоли, авто, пылесосы, планшеты, аудио и часы/дроны.", false),
        ("Прогноз чистой выгоды на карточке", "Аналитика", "Сразу показывает примерный плюс/минус с учётом ремонта и доставки.", false),
        ("Цветные ценники с переключением", "Покупки", "8 оттенков ценников — можно менять цвет прямо в карточке товара.", false),
        ("Крупный осмотр товара", "Визуал", "Увеличенный просмотр лота с деталями корпуса и состояния.", false),
        ("Осмотр товара за 250 грн", "Покупки", "Подтверждает серийный код и техническую заметку лота.", false),
        ("Посылки lvzh за 9 500 грн", "Азарт и лут", "Случайный лот сразу на склад с шансом редкого состояния и блика.", false),
        ("Рулетка 40% выигрыш / 60% проигрыш", "Азарт и лут", "Честный шанс 40/60 с историей прокрутов и серией.", false),
        ("Ежедневный бонус-прокрут", "Азарт и лут", "Раз в игровой день добавляет повышенный бонус к выигрышу.", false),
        ("Мини-игра 40/60 за 1 500 грн", "Азарт и лут", "Быстрая проверка удачи с выплатой при победе.", false),
        ("Мастерская с прокачкой уровня", "Склад", "Снижает стоимость ремонта и усиливает подготовку товаров.", false),
        ("Ремонт поломанных лотов", "Склад", "Переводит сломанный товар в восстановленное состояние (Ребилд).", false),
        ("Замена батареи (+8% к цене)", "Склад", "Повышает итоговую стоимость товара на складе.", false),
        ("Чистка и полировка (+6% к цене)", "Склад", "Убирает следы грязи и поднимает ценность лота.", false),
        ("Защитное стекло/чехол (+4% к цене)", "Склад", "Добавляет аккуратную защиту и плюс к стоимости.", false),
        ("Дополнительный комплект (+5% к цене)", "Склад", "Кабели, насадки или аксессуары повышают цену продажи.", false),
        ("Вывод в ТОП витрины (+4% к цене)", "Склад", "Поднимает интерес к лоту при продаже.", false),
        ("Страховка лота (+3% к цене)", "Склад", "Снижает риски и добавляет бонус к оценке.", false),
        ("Бликовая плёнка (+5% к цене)", "Склад и блики", "Добавляет красивый блик на корпус и повышает цену.", false),
        ("6 коллекционных бейджей на товар", "Кастомизация", "LVZH GOLD, CYBER WAVE, LVZH SEAL, TURBO +10%, GLARE PRO и др.", false),
        ("Быстрый оптовый сбыт со склада", "Склад", "Мгновенная продажа без ожидания долгих переговоров.", false),
        ("Выставление лота в чат на продажу", "Продажи", "Создаёт комнату с покупателем под твою цену.", false),
        ("4 филиала бизнеса в разных зонах", "Бизнес", "Шоурум, Авто-салон, Чистый сервис и VIP-галерея.", false),
        ("Открытие новых точек бизнеса", "Бизнес", "Расширяй сеть и увеличивай пассивный доход.", false),
        ("Прокачка уровня каждой точки", "Бизнес", "Увеличивает ежедневную выручку филиала.", false),
        ("Найм сотрудников в филиалы", "Бизнес", "Добавляет стабильный ежедневный доход.", false),
        ("Запуск рекламы точек бизнеса", "Бизнес", "Привлекает больше клиентов и повышает доход в день.", false),
        ("Переименование любой точки бизнеса", "Бизнес", "Дай своим филиалам собственные названия.", false),
        ("Сбор кассы бизнеса одной кнопкой", "Бизнес", "Забирай накопленную выручку со всех открытых точек.", false),
        ("События дня на рынке lvzh_shop", "Экономика", "Временные бусты спроса на разные категории товаров.", false),
        ("Таблица лидеров по капиталу", "Соревнования", "Сравнивай свой общий капитал и очки с соперниками.", false),
        ("Сейф для хранения денег", "Финансы", "Откладывай средства в сейф по 5 000 грн и снимай при необходимости.", false),
        ("Система займов под +15%", "Финансы", "Займ 15 000 грн на быстрый старт с понятным возвратом.", false),
        ("Навык «Осмотр»", "Навыки", "Прокачка навыка осмотра лотов.", false),
        ("Навык «Торг»", "Навыки", "Прокачка переговорных навыков.", false),
        ("Навык «Доставка»", "Навыки", "Снижает стоимость доставки до 50%.", false),
        ("Контракты с наградами", "Задания", "5 целей с выплатами в гривнах и XP.", false),
        ("Аукцион лотов (старт и блиц)", "Покупки", "Быстрый выкуп редких позиций со склада аукциона.", false),
        ("Выбор города, улицы и отделения", "Доставка", "Настраивай адрес получения для покупок.", false),
        ("Вход через Google и быстрые профили", "Аккаунт", "Сохранение имени, ника и почты с бонусом +10 000 грн.", false),
        ("Выход из Google-аккаунта", "Аккаунт", "Можно переключиться или выйти в любой момент.", false),
        ("Светлая и тёмная темы экрана", "Дизайн", "Переключение между светлым днём и тёмным неоном.", false),
        ("7 цветовых акцентов интерфейса", "Дизайн", "Мятный поп, Золотой драйв, Неоновый взрыв, Рубиновый бум и др.", false),
        ("3 стиля карточек и рамок", "Дизайн", "Мульти-поп, Неон-аркада и Мягкий поп.", false),
        ("3 фоновые мелодии в плеере", "Звук", "Весёлый поп, Неон-драйв и Чилл-маркет.", false),
        ("Отдельные тумблеры музыки и SFX", "Звук", "Гибкая настройка фоновой музыки и звуковых эффектов.", false),
        ("Кнопка «Готово» над клавиатурой", "Удобство", "Клавиатура легко скрывается одной кнопкой или свайпом.", false),
        ("Автосохранение прогресса", "Надёжность", "Баланс, склад, бизнес, чаты и настройки сохраняются.", false),
        ("Полный сброс прогресса", "Настройки", "Позволяет начать игру заново с чистого листа.", false),
        ("Прикол #1: Турбо-блик на кассе", "Приколы", "Заряжает удачу и добавляет +1 200 грн на баланс.", true),
        ("Прикол #2: Счастливый импульс", "Приколы", "Даёт +1 200 грн и +15 XP с весёлым оповещением.", true),
        ("Прикол #3: Экспресс-заряд удачи", "Приколы", "Мгновенный заряд на кассе с бонусом +1 200 грн.", true),
        ("Прикол #4: Совет от lvzh_AI в один клик", "Приколы", "Нейросеть мгновенно подсказывает самый выгодный лот в категории.", true),
        ("Прикол #5: Хамелеон-ценник", "Приколы", "Меняет цвет ценника у товара на глазах.", true),
        ("Прикол #6: Неоновый блик на товаре", "Приколы", "Накладывает переливающийся блик на фото техники.", true),
        ("Прикол #7: Режим «Яркие экраны»", "Приколы", "Подсвечивает экраны смартфонов в карточках.", true),
        ("Прикол #8: Агрессивный торг", "Приколы", "Увеличивает шаг изменения предложения при переговорах.", true),
        ("Прикол #9: Детектор скамеров", "Приколы", "Подсвечивает мутных продавцов и награждает за бан.", true),
        ("Прикол #10: Шутка дня от lvzh_AI", "Приколы", "Выдаёт смешной прикол про перекупов и рынок.", true),
        ("Прикол #11: Быстрый комплимент от AI", "Приколы", "Подбадривает игрока перед крупной сделкой.", true),
        ("Прикол #12: Счётчик приколов в «О приложении»", "Приколы", "Ведёт счётчик всех активированных приколов.", true),
        ("Прикол #13: Динамический онлайн мира", "Приколы", "Показывает живой онлайн игроков в мире lvzh_shop.", true),
        ("Прикол #14: Смена дней мира lvzh", "Приколы", "Каждый новый день приносит новые события и лоты.", true),
        ("Прикол #15: Титулы от новичка до магната", "Приколы", "Звание игрока растёт вместе с уровнем и XP.", true),
        ("Прикол #16: Бейдж «TURBO +10%»", "Приколы", "Стикер для тех, кто любит разгонять ценник.", true),
        ("Прикол #17: Бейдж «GLARE PRO»", "Приколы", "Максимальный блеск и бликовая плёнка в комплекте.", true),
        ("Прикол #18: Бейдж «LVZH GOLD»", "Приколы", "Золотая рамка и статус премиум-лота.", true),
        ("Прикол #19: Бейдж «CYBER WAVE»", "Приколы", "Неоновая волна для гаджетов и консолей.", true),
        ("Прикол #20: Бейдж «LVZH SEAL»", "Приколы", "Печать проверки качества lvzh_shop.", true),
        ("Прикол #21: Кодовые номера LVZH-XX-100", "Приколы", "У каждого из 416 товаров есть свой уникальный код.", true),
        ("Прикол #22: История каждого лота", "Приколы", "У каждого товара своя легенда и заметка проверки.", true),
        ("Прикол #23: Авто-салон в каталоге", "Приколы", "Можно перепродавать спорткары, купе и электрокары.", true),
        ("Прикол #24: Пылесосы и роботы-мойщики", "Приколы", "Отдельная ветка техники для чистоты и сезона уборки.", true),
        ("Прикол #25: Дроны и умные очки", "Приколы", "В категории часов и дронов есть квадрокоптеры и гаджеты.", true),
        ("Прикол #26: Студийные микрофоны и камеры", "Приколы", "В аудио и фото собраны кинокамеры и микрофоны.", true),
        ("Прикол #27: Игровые консоли и портативки", "Приколы", "От домашних консолей до портативных ПК.", true),
        ("Прикол #28: Планшеты со стилусами", "Приколы", "Большие OLED-экраны и планшеты для творчества.", true),
        ("Прикол #29: Флагманские смартфоны", "Приколы", "Топовые модели с тройными камерами и быстрым экраном.", true),
        ("Прикол #30: Ноутбуки и мини-ПК", "Приколы", "Мощные лэптопы и компактные десктопы.", true),
        ("Прикол #31: Реакция покупателя на «дорого»", "Приколы", "Собеседник сам предлагает уступить, если сказать «дорого».", true),
        ("Прикол #32: Реакция на «беру» / «договорились»", "Приколы", "Собеседник сразу зовёт фиксировать цену и закрывать сделку.", true),
        ("Прикол #33: Перезапуск гида в любой момент", "Приколы", "Можно снова пройти тур с персонажем-гидом из настроек.", true),
        ("Прикол #34: Своя сеть из 4 точек", "Приколы", "От небольшого шоурума до VIP-галереи.", true),
        ("Прикол #35: Начисление кассы каждый день", "Приколы", "Открытые точки копят выручку каждый игровой день.", true),
        ("Прикол #36: Баланс между риском и сейфом", "Приколы", "Прячь часть денег в сейф, чтобы не спустить всё в рулетке.", true),
        ("Прикол #37: Быстрая кнопка «Совет AI» в шапке", "Приколы", "Не нужно открывать чат — подсказка появляется сразу.", true),
        ("Прикол #38: Быстрая кнопка «Приколюха» в шапке", "Приколы", "Мгновенный фановый бонус прямо с главного экрана.", true),
        ("Прикол #39: Значок нейросети в верхнем углу", "Приколы", "Всегда под рукой на главных экранах.", true),
        ("Прикол #40: Очистка закрытых чатов", "Приколы", "Убирает завершённые диалоги, чтобы не захламлять список.", true),
        ("Прикол #41: Очистка истории чата с AI", "Приколы", "Позволяет начать свежий диалог с нейросетью.", true),
        ("Прикол #42: Витрина всех 100 функций", "Приколы", "Отдельный экран, где собраны все 100 фишек и приколов.", true)
    ]

    return items.enumerated().map { index, row in
        HundredFeatureItem(
            id: index + 1,
            title: row.0,
            category: row.1,
            description: row.2,
            isFunTrick: row.3
        )
    }
}

// MARK: - 1. Distinct Multi-Track Music & SFX Engine

public enum MusicTrack: String, CaseIterable, Codable, Sendable {
    case cheerfulPop = "Весёлый поп"
    case neonArcade = "Неон-драйв"
    case chillMarket = "Чилл-маркет"

    var hint: String {
        switch self {
        case .cheerfulPop: return "Бодрый мажорный перебор — легко и весело"
        case .neonArcade: return "Пульсирующий аркадный грув с басом — для драйва"
        case .chillMarket: return "Плавные мягкие аккорды — спокойно для торга и склада"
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

// MARK: - 2. Press Animation Style, Glare & Guide Character

struct PressBounceStyle: ButtonStyle {
    var scaleAmount: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
            .brightness(configuration.isPressed ? 0.08 : 0.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.68), value: configuration.isPressed)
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

struct GuideCharacterAvatarView: View {
    let palette: ThemePalette
    var size: CGFloat = 58

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [palette.mint, palette.accent, Color(red: 0.96, green: 0.34, blue: 0.68)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 2.5))

            VStack(spacing: 2) {
                HStack(spacing: size * 0.14) {
                    Circle().fill(Color.black).frame(width: size * 0.11, height: size * 0.11)
                        .overlay(Circle().fill(Color.white).frame(width: size * 0.04).offset(x: -1, y: -1))
                    Circle().fill(Color.black).frame(width: size * 0.11, height: size * 0.11)
                        .overlay(Circle().fill(Color.white).frame(width: size * 0.04).offset(x: -1, y: -1))
                }
                Capsule()
                    .fill(Color.black)
                    .frame(width: size * 0.26, height: size * 0.09)
            }
            .offset(y: size * 0.03)

            Text("ГИД")
                .font(.system(size: max(8, size * 0.16), weight: .black, design: .rounded))
                .padding(.horizontal, 5).padding(.vertical, 1.5)
                .background(palette.gold).foregroundColor(.black).cornerRadius(5)
                .offset(y: size * 0.44)
        }
        .frame(width: size, height: size * 1.12)
    }
}

struct NeuralBadgeButtonView: View {
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 13, weight: .black))
                Text("AI")
                    .font(.system(.caption, design: .rounded).weight(.black))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                LinearGradient(
                    colors: [palette.mint, palette.gold],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(.black)
            .cornerRadius(11)
            .overlay(GlareHighlightOverlay(cornerRadius: 11, tint: .white, intensity: 0.28))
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
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                        .stroke(Color.white.opacity(0.75), lineWidth: 2)
                )

            VStack(spacing: 1) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: size * 0.32, weight: .black))
                    .foregroundColor(.white)
                Text("LVZH")
                    .font(.system(size: max(8, size * 0.20), weight: .black, design: .rounded))
                    .foregroundColor(.black)
                    .padding(.horizontal, 4)
                    .background(Color.white.opacity(0.92))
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

// MARK: - 3. Enums & Theme

public enum AppThemeMode: String, CaseIterable, Codable, Sendable {
    case light = "Светлый"
    case dark = "Тёмный"
    var hint: String { "Меняет фон экрана: светлый день или тёмный неон" }
}

public enum CartoonAccentPreset: String, CaseIterable, Codable, Sendable {
    case mintPop = "Мятный поп"
    case goldRush = "Золотой драйв"
    case neonViolet = "Неоновый взрыв"
    case cyberCrimson = "Рубиновый бум"
    case aquaSurge = "Бирюзовый неон"
    case mangoSplash = "Манго-поп"
    case limePulse = "Лайм-драйв"
    var hint: String { "Меняет главный цвет кнопок, свечения и акцентов" }
}

public enum DesignStyleMode: String, CaseIterable, Codable, Sendable {
    case cartoonPop = "Мульти-поп"
    case neonCyber = "Неон-аркада"
    case cleanGlass = "Мягкий поп"
    var hint: String { "Стиль рамок и карточек в игре" }
}

public enum PriceTagTheme: String, CaseIterable, Codable, Sendable {
    case emerald = "Изумруд", gold = "Золото", violet = "Неон", ruby = "Рубин"
    case sky = "Небо", lime = "Лайм", coral = "Коралл", sunset = "Закат"

    var bg: Color {
        switch self {
        case .emerald: return Color(red: 0.05, green: 0.72, blue: 0.45)
        case .gold: return Color(red: 1.00, green: 0.76, blue: 0.14)
        case .violet: return Color(red: 0.56, green: 0.24, blue: 0.96)
        case .ruby: return Color(red: 0.92, green: 0.18, blue: 0.36)
        case .sky: return Color(red: 0.10, green: 0.60, blue: 0.98)
        case .lime: return Color(red: 0.48, green: 0.88, blue: 0.18)
        case .coral: return Color(red: 0.98, green: 0.42, blue: 0.28)
        case .sunset: return Color(red: 0.96, green: 0.32, blue: 0.62)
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
        case .phones: return "52 смартфона — быстрый оборот и спрос"
        case .computers: return "52 ноутбука и ПК — крупный чек и мощный апгрейд"
        case .consoles: return "52 консоли и геймпада — стабильный спрос"
        case .cars: return "52 авто — жирный профит и торг"
        case .vacuums: return "52 пылесоса и робота — чистота и сезонность"
        case .tablets: return "52 планшета — экраны, стилусы и работа"
        case .audio: return "52 товара аудио и фото — быстрые лоты"
        case .wearables: return "52 часов, браслета и дрона — трендовые вещи"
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
    case phoneRush = "Ажиотаж на телефоны (+14%)"
    case pcBoom = "Бум на компы и консоли (+12%)"
    case autoWave = "Движ на машины (+11%)"
    case cleanSeason = "Сезон чистоты: пылесосы (+13%)"
    case tabletTrend = "Спрос на планшеты (+12%)"
    case gadgetMania = "Мода на аудио, часы и дроны (+13%)"
    case calmWorld = "Ровный день в lvzh_shop"

    var simpleExplain: String {
        switch self {
        case .phoneRush: return "Покупатели охотнее берут телефоны и готовы платить выше"
        case .pcBoom: return "Компьютеры и приставки сейчас дорожают быстрее обычного"
        case .autoWave: return "На авто-площадке высокий спрос на машины"
        case .cleanSeason: return "Пылесосы и роботы-уборщики продаются выгоднее"
        case .tabletTrend: return "Планшеты приносят повышенную выручку"
        case .gadgetMania: return "Наушники, часы и дроны в топе спроса"
        case .calmWorld: return "Цены в обычном ритме без резких скачков"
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
            self.accent = Color(red: 0.00, green: 0.70, blue: 0.58)
            self.mint = Color(red: 0.24, green: 0.98, blue: 0.82)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.14)
        case .goldRush:
            self.accent = Color(red: 0.95, green: 0.50, blue: 0.06)
            self.mint = Color(red: 1.00, green: 0.85, blue: 0.26)
            self.gold = Color(red: 0.20, green: 0.94, blue: 0.78)
        case .neonViolet:
            self.accent = Color(red: 0.58, green: 0.24, blue: 0.98)
            self.mint = Color(red: 0.34, green: 0.95, blue: 0.92)
            self.gold = Color(red: 1.00, green: 0.74, blue: 0.20)
        case .cyberCrimson:
            self.accent = Color(red: 0.92, green: 0.16, blue: 0.36)
            self.mint = Color(red: 0.26, green: 0.96, blue: 0.85)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.18)
        case .aquaSurge:
            self.accent = Color(red: 0.04, green: 0.62, blue: 0.96)
            self.mint = Color(red: 0.35, green: 0.96, blue: 0.98)
            self.gold = Color(red: 1.00, green: 0.78, blue: 0.22)
        case .mangoSplash:
            self.accent = Color(red: 0.98, green: 0.38, blue: 0.16)
            self.mint = Color(red: 1.00, green: 0.82, blue: 0.24)
            self.gold = Color(red: 0.96, green: 0.25, blue: 0.65)
        case .limePulse:
            self.accent = Color(red: 0.26, green: 0.76, blue: 0.16)
            self.mint = Color(red: 0.64, green: 0.98, blue: 0.24)
            self.gold = Color(red: 1.00, green: 0.82, blue: 0.16)
        }

        if mode == .dark {
            self.bg = Color(red: 0.05, green: 0.06, blue: 0.11)
            self.card = Color(red: 0.12, green: 0.14, blue: 0.22)
            self.elevatedCard = Color(red: 0.17, green: 0.20, blue: 0.29)
            self.headerTop = Color(red: 0.05, green: 0.07, blue: 0.14)
            self.headerBottom = Color(red: 0.12, green: 0.18, blue: 0.30)
            self.textPrimary = Color.white
            self.textSecondary = Color(red: 0.72, green: 0.77, blue: 0.86)
            self.border = Color.white.opacity(0.22)
        } else {
            self.bg = Color(red: 0.94, green: 0.96, blue: 1.00)
            self.card = Color.white
            self.elevatedCard = Color(red: 0.97, green: 0.98, blue: 1.00)
            self.headerTop = Color(red: 0.07, green: 0.16, blue: 0.30)
            self.headerBottom = Color(red: 0.04, green: 0.48, blue: 0.56)
            self.textPrimary = Color(red: 0.07, green: 0.10, blue: 0.18)
            self.textSecondary = Color(red: 0.36, green: 0.42, blue: 0.52)
            self.border = Color(red: 0.08, green: 0.11, blue: 0.18).opacity(0.18)
        }
    }
}

public enum LotCondition: String, CaseIterable, Codable, Sendable {
    case broken = "Битый / Ремонт"
    case weakPart = "Села батарея / Узел"
    case dirtyBug = "Грязный / Сбой"
    case good = "Хорошее"
    case refurbished = "Ребилд (восстановлен)"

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

    var plainExplanation: String {
        switch self {
        case .broken: return "Есть поломка или трещина — можно починить на складе и продать дороже"
        case .weakPart: return "Слабый аккумулятор или узел — замена поднимет цену"
        case .dirtyBug: return "Запылился или глючит софт — чистка и настройка быстро исправят"
        case .good: return "Рабочий товар без серьёзных проблем"
        case .refurbished: return "Полностью проверен и восстановлен — максимальная цена"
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

// MARK: - 4. Data Models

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
        case .lvzhGold: return 1.07
        case .cyberWave: return 1.06
        case .proVerified: return 1.05
        case .turboSticker: return 1.10
        case .megaGlare: return 1.08
        }
    }

    private var extrasMultiplier: Double {
        1.0
            + (isPolished ? 0.06 : 0.0)
            + (hasBatterySwap ? 0.08 : 0.0)
            + (hasGlassOrProtect ? 0.04 : 0.0)
            + (hasExtraKit ? 0.05 : 0.0)
            + (isBoosted ? 0.04 : 0.0)
            + (isInsured ? 0.03 : 0.0)
            + (hasGlareWrap ? 0.05 : 0.0)
    }

    public var currentValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
        return Int(Double(item.marketPrice) * condition.priceMultiplier * extrasMultiplier * newMult * badgeMultiplier)
    }

    public var refurbishedValue: Int {
        let newMult = isNewItem ? 1.09 : 1.0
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
    public var mood: String = "Спокоен"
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

// MARK: - 5. Studio Product Artwork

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
                            item.accentColor.opacity(palette.isDark ? 0.50 : 0.30),
                            item.secondaryColor.opacity(palette.isDark ? 0.25 : 0.15),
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
                GlareHighlightOverlay(cornerRadius: palette.designMode == .cleanGlass ? 16 : 18, tint: palette.mint, intensity: 0.22)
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
                .fill(LinearGradient(colors: [item.accentColor, item.secondaryColor, Color.black.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: w, height: h)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(brightScreen ? palette.mint : Color.white.opacity(0.35), lineWidth: 1.6))

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.07, green: 0.11, blue: 0.22), item.accentColor.opacity(brightScreen ? 0.55 : 0.30), item.secondaryColor.opacity(0.32)], startPoint: .topLeading, endPoint: .bottomTrailing))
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
            .fill(RadialGradient(colors: [bright ? palette.mint : Color.cyan.opacity(0.65), Color.black], center: .center, startRadius: 0.5, endRadius: 4))
            .frame(width: 8, height: 8)
            .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1))
    }

    @ViewBuilder
    private func laptopArtwork(scale: CGFloat) -> some View {
        let w = width * 0.74 * scale
        let h = height * 0.42 * scale
        VStack(spacing: 2) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.08, green: 0.12, blue: 0.22), item.accentColor, item.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: w, height: h)
                Image(systemName: "sparkles").font(.system(size: 12, weight: .bold)).foregroundColor(.white.opacity(0.9))
                conditionOverlay(w: w, h: h)
            }
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Color.gray.opacity(0.7), Color.white.opacity(0.85)], startPoint: .leading, endPoint: .trailing))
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
                    .fill(LinearGradient(colors: [item.accentColor, Color.black.opacity(0.65)], startPoint: .leading, endPoint: .trailing))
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

// MARK: - 6. ViewModel

@MainActor
public final class LvzhShopViewModel: ObservableObject {
    private let saveKey = "lvzh_shop_guide_100_v26"

    @Published public var googleAccount: GoogleAccountProfile = GoogleAccountProfile(
        isSignedIn: false,
        fullName: "Гость lvzh_shop",
        nickname: "lvzh_player",
        email: "Войдите в свой Google-аккаунт",
        avatarInitials: "LV",
        badgeColorHex: "blue",
        cloudSyncEnabled: true,
        isRealUserGoogle: false
    )

    @Published public var guideCompleted: Bool = false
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
    @Published public var phoneAnimationsEnabled: Bool = false
    @Published public var soundEffectsEnabled: Bool = true
    @Published public var musicEnabled: Bool = true

    @Published public var selectedCity: String = "Киев"
    @Published public var selectedStreet: String = "ул. Саксаганского, 42"
    @Published public var selectedBranch: String = "Отделение №14 • lvzh_shop (350 грн)"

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

    public let hundredFeatures: [HundredFeatureItem] = buildOneHundredFeatures()
    public let cities = ["Киев", "Львов", "Одесса", "Днепр", "Харьков"]
    public let streets = ["ул. Саксаганского, 42", "пр. Победы, 18", "ул. Большая Васильковская, 91", "ул. Дерибасовская, 12", "пр. Свободы, 24"]
    public let branches = [
        "Отделение №14 • lvzh_shop (350 грн)",
        "Почтомат №7 • Центральный (200 грн)",
        "Авто-бокс №3 • Складской (600 грн)",
        "Точка выдачи lvzh_hub (250 грн)"
    ]

    public var activeDisplayName: String {
        let nick = googleAccount.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return nick.isEmpty ? googleAccount.fullName : nick
    }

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

        let playerDisplayName = "@\(activeDisplayName) (Вы)"
        var all: [(String, String, Int, Int, Bool)] = rivals.map { ($0.0, $0.1, $0.2, $0.3, false) }
        all.append((playerDisplayName, levelTitle, netWorth, purchasesCount, true))

        let sorted = all.sorted { ($0.2 + ($0.3 * 4500)) > ($1.2 + ($1.3 * 4500)) }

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
        case .gadgetMania: return (item.category == .audio || item.category == .wearables) ? 1.13 : 1.0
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

    private func buildFiftyPlusCatalog() -> [CatalogLotItem] {
        let catSpecs: [(BuyCategory, VisualArtworkKind, [(String, String, String, Int, String, String)])] = [
            (.phones, .phonePro, [
                ("Apple", "iPhone 16 Pro Max", "256 ГБ • Титан", 54000, "gold", "graphite"),
                ("Apple", "iPhone 15 Pro", "128 ГБ • Blue Titanium", 38500, "indigo", "cyan"),
                ("Apple", "iPhone 14 Plus", "256 ГБ • Midnight", 31000, "blue", "purple"),
                ("Apple", "iPhone 13 Pro", "256 ГБ • 120Hz", 27500, "blue", "teal"),
                ("Samsung", "Galaxy S24 Ultra", "512 ГБ • S-Pen AI", 44000, "teal", "gold"),
                ("Samsung", "Galaxy S23+", "256 ГБ • Phantom Black", 29000, "blue", "graphite"),
                ("Google", "Pixel 8 Pro", "256 ГБ • Tensor G3", 26500, "cyan", "indigo"),
                ("Google", "Pixel 9 Pro XL", "512 ГБ • Gemini AI", 46000, "purple", "pink"),
                ("Xiaomi", "Xiaomi 14 Ultra", "16/512 ГБ • Leica", 36000, "graphite", "orange"),
                ("OnePlus", "OnePlus 12", "16/512 ГБ • 100W", 28500, "red", "gold")
            ]),
            (.computers, .laptopPro, [
                ("Apple", "MacBook Pro 14 M3", "16/512 ГБ • Space Black", 64000, "graphite", "indigo"),
                ("Apple", "MacBook Air M2", "16/256 ГБ • Midnight", 39000, "blue", "cyan"),
                ("ASUS", "ROG Zephyrus G16", "RTX 4070 • OLED 240Hz", 59000, "red", "purple"),
                ("Lenovo", "Legion Pro 5i", "RTX 4060 • 32 ГБ RAM", 51000, "blue", "gold"),
                ("HP", "Victus 16 Gaming", "RX 7600M • 144Hz", 33000, "cyan", "blue"),
                ("Dell", "XPS 15 Creator", "i7 • 32 ГБ • 1 ТБ SSD", 56000, "indigo", "teal"),
                ("Acer", "Predator Helios Neo", "RTX 4070 • QHD", 54500, "teal", "purple"),
                ("MSI", "Stealth 14 Studio", "RTX 4060 • 1.7 кг", 48000, "pink", "indigo"),
                ("Huawei", "MateBook X Pro", "Ultra 9 • OLED Touch", 47000, "cyan", "graphite"),
                ("Apple", "Mac mini M4 Pro", "24/512 ГБ • Desktop", 45000, "graphite", "mint")
            ]),
            (.consoles, .consolePad, [
                ("Sony", "PlayStation 5 Pro", "2 ТБ • PSSR 4K", 31500, "blue", "cyan"),
                ("Sony", "PlayStation 5 Slim", "1 ТБ • Disc Drive", 21500, "blue", "indigo"),
                ("Microsoft", "Xbox Series X 1TB", "4K 120FPS • Carbon", 20500, "green", "graphite"),
                ("Microsoft", "Xbox Series S 1TB", "Robot White • SSD", 13500, "teal", "cyan"),
                ("Nintendo", "Switch OLED Model", "7\" OLED • Neon Joy-Con", 12500, "red", "blue"),
                ("Valve", "Steam Deck OLED", "512 ГБ • HDR 90Hz", 24000, "purple", "orange"),
                ("ASUS", "ROG Ally X", "24 ГБ • 1 ТБ SSD", 32500, "red", "gold"),
                ("Sony", "PS Portal Remote", "8\" FHD • Wi-Fi Play", 9500, "blue", "cyan"),
                ("Sony", "DualSense Edge", "Pro Controller + Кейс", 8200, "indigo", "pink"),
                ("8BitDo", "Arcade Stick Pro", "Wireless • Retro Edition", 5400, "orange", "gold")
            ]),
            (.cars, .sportCar, [
                ("BMW", "BMW M340i xDrive", "3.0 TwinPower • Полный", 340000, "blue", "cyan"),
                ("Audi", "Audi S5 Sportback", "3.0 TFSI • Quattro", 295000, "red", "graphite"),
                ("Mercedes", "Mercedes C300 AMG", "2.0 Turbo • 9G-Tronic", 275000, "indigo", "blue"),
                ("Volkswagen", "Golf R Mk8", "2.0 TSI • 320 л.с.", 230000, "cyan", "blue"),
                ("Porsche", "Cayenne Coupé S", "V6 Turbo • Sport Chrono", 460000, "gold", "red"),
                ("Tesla", "Model 3 Performance", "Dual Motor • AWD", 245000, "teal", "cyan"),
                ("Mazda", "MX-5 RF Club", "2.0 Skyactiv • Кабрио", 165000, "red", "orange"),
                ("Hyundai", "Elantra N Line", "1.6 T-GDI • DCT", 148000, "blue", "pink"),
                ("Toyota", "GR86 Coupe", "2.4 Boxer • RWD", 210000, "orange", "red"),
                ("Ford", "Mustang EcoBoost", "2.3 Turbo • Sport Mode", 195000, "indigo", "gold")
            ]),
            (.vacuums, .vacuumJet, [
                ("Dyson", "Dyson V15 Detect", "Лазер • 240 AW", 24500, "purple", "gold"),
                ("Dyson", "Dyson V12 Slim", "Лёгкий • Анти-запутывание", 19500, "teal", "purple"),
                ("Roborock", "Roborock S8 MaxV", "Лидар • Мойка + База", 32000, "blue", "cyan"),
                ("Dreame", "Dreame X40 Ultra", "12 000 Па • Авто-сушка", 34500, "gold", "teal"),
                ("Xiaomi", "Vacuum X20+", "Авто-станция • LDS", 16500, "cyan", "blue"),
                ("Philips", "AquaTrio Cordless", "Влажная + Сухая чистка", 18000, "blue", "green"),
                ("Kärcher", "WD 6 P Premium", "Мощный хозяйственный", 11500, "gold", "graphite"),
                ("iRobot", "Roomba j7+", "Распознавание препятствий", 21000, "orange", "indigo"),
                ("Tineco", "Floor ONE S7 Pro", "Умный моющий пылесос", 22500, "teal", "cyan"),
                ("Bosch", "Unlimited 7 ProHygienic", "Гибкая трубка • 2 АКБ", 15000, "green", "blue")
            ]),
            (.tablets, .tabletPro, [
                ("Apple", "iPad Pro 13 M4", "256 ГБ • Tandem OLED", 49500, "purple", "cyan"),
                ("Apple", "iPad Air 11 M2", "256 ГБ • Wi-Fi", 29500, "blue", "pink"),
                ("Apple", "iPad mini 7 A17", "128 ГБ • Компактный", 22500, "teal", "blue"),
                ("Samsung", "Galaxy Tab S9 Ultra", "14.6\" AMOLED • S-Pen", 42000, "indigo", "purple"),
                ("Samsung", "Galaxy Tab S9 FE+", "12.4\" • 8/128 ГБ", 21500, "green", "teal"),
                ("Lenovo", "Tab P12 Pro", "12.6\" AMOLED • 120Hz", 19500, "cyan", "indigo"),
                ("Xiaomi", "Pad 6S Pro 12.4", "144Hz • 120W Charge", 23000, "orange", "gold"),
                ("Huawei", "MatePad Pro 13.2", "OLED PaperMatte", 31000, "purple", "blue"),
                ("OnePlus", "Pad Pro", "3K 144Hz • Snapdragon", 24500, "red", "orange"),
                ("Microsoft", "Surface Pro 10", "Touchscreen • 16/512 ГБ", 46500, "blue", "cyan")
            ]),
            (.audio, .audioGear, [
                ("Apple", "AirPods Max USB-C", "ANC • Spatial Audio", 18500, "pink", "purple"),
                ("Apple", "AirPods Pro 2 USB-C", "MagSafe • Адаптивный ANC", 8900, "cyan", "blue"),
                ("Sony", "WH-1000XM5", "Топ ANC • 30ч работы", 11500, "graphite", "teal"),
                ("Bose", "QuietComfort Ultra", "Immersive Audio", 12800, "indigo", "pink"),
                ("JBL", "PartyBox Stage 320", "240W • Мощный звук", 19500, "orange", "red"),
                ("Marshall", "Stanmore III", "Ретро-колонка • Bluetooth 5.2", 12200, "gold", "graphite"),
                ("Sonos", "Era 300 Spatial", "Dolby Atmos Speaker", 15400, "teal", "cyan"),
                ("Sony", "FX30 Cinema Line", "4K 120p • Камера", 68000, "red", "indigo"),
                ("Fujifilm", "X100VI Compact", "40 МП • APS-C", 64000, "green", "gold"),
                ("Shure", "SM7dB Podcast Mic", "Студийный микрофон", 14200, "purple", "orange")
            ]),
            (.wearables, .watchDrone, [
                ("DJI", "Mini 4 Pro Fly More", "4K/60HDR • 3 АКБ", 33000, "cyan", "green"),
                ("DJI", "Avata 2 FPV Combo", "Полётный комплект", 39000, "orange", "red"),
                ("Apple", "Watch Ultra 2", "49 мм • Титан • GPS", 29000, "orange", "gold"),
                ("Apple", "Watch Series 10", "46 мм • Тонкий корпус", 16500, "pink", "blue"),
                ("Samsung", "Galaxy Watch Ultra", "47 мм • LTE • Титан", 21500, "teal", "orange"),
                ("Garmin", "Fenix 7 Pro Solar", "Сапфир • Фонарик", 27500, "green", "graphite"),
                ("DJI", "Action 4 Adventure", "Экшн-камера 4K/120", 14500, "blue", "cyan"),
                ("Insta360", "X4 8K 360°", "Панорамная камера", 18500, "purple", "pink"),
                ("Meta", "Ray-Ban Smart Glasses", "Камера + Аудио", 13800, "indigo", "cyan"),
                ("Oura", "Ring Gen 4 Stealth", "Умное кольцо сна", 12900, "graphite", "gold")
            ])
        ]

        let editions = ["Обычный", "LVZH-EDITION", "PRO-VER", "TURBO", "PLUS", "X-SERIES"]
        var result: [CatalogLotItem] = []

        for (cat, art, baseList) in catSpecs {
            for idx in 0..<52 {
                let template = baseList[idx % baseList.count]
                let packNum = (idx / baseList.count) + 1
                let suffix = packNum == 1 ? "" : " #\(packNum)"
                let priceDelta = ((idx % 5) - 2) * 700
                let finalPrice = max(3500, template.3 + priceDelta)
                let ed = editions[idx % editions.count]
                let code = "LVZH-\(cat.rawValue.prefix(2).uppercased())-\(100 + idx)"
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
                    phoneStory: "История: лот \(title) прошёл приёмку в lvzh_shop, серийный код \(code).",
                    quickCheckNote: "Проверка: корпус, питание и основные узлы протестированы.",
                    releaseTag: ed,
                    uniqueCode: code
                ))
            }
        }
        return result
    }

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_lvzh", rating: 4.9, salesCount: 38, city: "Мир lvzh_shop • Центр", isScammer: false),
        SellerProfile(nickname: "pupsik_99", rating: 4.8, salesCount: 24, city: "Мир lvzh_shop • Парк", isScammer: false),
        SellerProfile(nickname: "clean_master", rating: 5.0, salesCount: 67, city: "Мир lvzh_shop • Дом-квартал", isScammer: false),
        SellerProfile(nickname: "auto_boss", rating: 4.8, salesCount: 92, city: "Мир lvzh_shop • Автозона", isScammer: false),
        SellerProfile(nickname: "scam_bazar", rating: 2.5, salesCount: 3, city: "Мир lvzh_shop • Тёмный угол", isScammer: true)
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
        catalog = buildFiftyPlusCatalog()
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

    public func reopenGuideOnboarding() {
        guideCompleted = false
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func completeGuideOnboarding() {
        guideCompleted = true
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func syncAudioSettings() {
        CartoonSoundEngine.shared.soundEffectsEnabled = soundEffectsEnabled
        CartoonSoundEngine.shared.musicEnabled = musicEnabled
        CartoonSoundEngine.shared.switchTrack(musicTrack)
        persist()
    }

    private func setupDefaultAi() {
        aiHistory = [
            AiChatEntry(fromUser: false, text: "Привет! Я lvzh_AI. Спроси меня о чём угодно — отвечу на любые вопросы, хоть по игре, хоть на свободные темы.")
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
        let best = filteredListings.first
        if let top = best {
            let profit = estimatedNetProfit(for: top)
            bannerMessage = "lvzh_AI советует: \(top.item.title) за \(formatGrn(top.askPrice)) (потенциал \(profit >= 0 ? "+" : "")\(formatGrn(profit)))"
        } else {
            bannerMessage = "lvzh_AI: проверь склад — там можно поднять цену ремонтами и бейджами"
        }
        CartoonSoundEngine.shared.playSfx(.ai)
    }

    public func triggerFunTrick() {
        funActionsUsed += 1
        let bonus = 1200
        balance += bonus
        xp += 15
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: 2...9))
        let tricks = [
            "✨ Турбо-блик активирован! +1 200 грн на удачу.",
            "🎉 Счастливый импульс! +1 200 грн и +15 XP.",
            "🔥 Экспресс-заряд на кассе! +1 200 грн."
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
            bannerMessage = "Google \(cleanMail) подключён! +10 000 грн"
        } else {
            bannerMessage = "Google \(cleanMail) сохранён (@\(finalNick))"
        }
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func signOutGoogle() {
        googleAccount = GoogleAccountProfile(
            isSignedIn: false,
            fullName: "Гость lvzh_shop",
            nickname: googleAccount.nickname,
            email: "Войдите в свой Google-аккаунт",
            avatarInitials: String(googleAccount.nickname.prefix(2)).uppercased(),
            badgeColorHex: "blue",
            cloudSyncEnabled: false,
            isRealUserGoogle: false
        )
        bannerMessage = "Аккаунт Google отключён"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func playQuickFlipMiniGame(guessHigher: Bool) {
        _ = guessHigher
        let cost = 1500
        guard balance >= cost else { bannerMessage = "Нужно 1 500 грн на мини-игру"; return }
        balance -= cost
        miniGamesPlayed += 1
        let roll = Int.random(in: 1...100)
        let won = roll <= 40
        if won {
            let prize = 3200
            balance += prize
            totalProfit += (prize - cost)
            xp += 25
            bannerMessage = "🎯 Победа (40%): +\(prize - cost) грн чистыми!"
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
        bannerMessage = "📦 Выпал \(item.title)!"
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
        let roll = Int.random(in: 1...100)
        let won = roll <= 40

        if won {
            let rewards = [4500, 6500, 8500, 12000]
            let safeBonus = max(0, min(extraBonus, 5000))
            let prize = (rewards.randomElement() ?? 6500) + safeBonus
            balance += prize
            let net = prize - cost
            totalProfit += net
            xp += 35
            spinHistory.insert(SpinHistoryEntry(prizeTitle: "\(labelPrefix): Выигрыш", rewardText: "+\(formatGrn(prize))", dayLabel: "День \(worldDay)"), at: 0)
            bannerMessage = "🎉 Выигрыш (40%): \(formatGrn(prize)) (чистыми +\(formatGrn(net)))!"
            persist()
            CartoonSoundEngine.shared.playSfx(.win)
            return (true, "Выигрыш \(formatGrn(prize))!", "Ставка 2 000 грн списана, начислено \(formatGrn(prize))")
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
            BusinessBranch(name: "Шоурум lvzh_shop #1", districtName: "Техно-квартал", whatItDoes: "Главный витринный магазин: приносит ежедневную кассу и поднимает статус сети.", level: 1, staffCount: 1, adLevel: 1, dailyIncome: 2800, pendingCash: 2800, isOpen: true),
            BusinessBranch(name: "Авто-салон lvzh #2", districtName: "Авто-площадка", whatItDoes: "Точка по продаже и оформлению авто с высоким ежедневным доходом.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 4200, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "Чистый сервис lvzh #3", districtName: "Домашний район", whatItDoes: "Сервис чистки и настройки техники для дома с ровным спросом.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 2500, pendingCash: 0, isOpen: false),
            BusinessBranch(name: "VIP-галерея lvzh #4", districtName: "VIP-галерея", whatItDoes: "Премиальный зал редких гаджетов с крупной ежедневной выручкой.", level: 1, staffCount: 0, adLevel: 0, dailyIncome: 5500, pendingCash: 0, isOpen: false)
        ]
    }

    public func renameBusinessBranch(_ branchId: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let idx = businessBranches.firstIndex(where: { $0.id == branchId }) else { return }
        businessBranches[idx].name = cleaned
        bannerMessage = "Точка: «\(cleaned)»"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), !businessBranches[idx].isOpen else { return }
        let openCost = 15000
        guard balance >= openCost else { bannerMessage = "Нужно 15 000 грн"; return }
        balance -= openCost; businessBranches[idx].isOpen = true
        businessBranches[idx].pendingCash = businessBranches[idx].dailyIncome; xp += 50
        bannerMessage = "Открыта точка «\(businessBranches[idx].name)»!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func upgradeBusinessBranch(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = businessBranches[idx].level * 8000
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; businessBranches[idx].level += 1; businessBranches[idx].dailyIncome += 1800; xp += 35
        bannerMessage = "Точка ур. \(businessBranches[idx].level)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func hireBranchStaff(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 4000
        guard balance >= cost else { bannerMessage = "Нужно 4 000 грн"; return }
        balance -= cost; businessBranches[idx].staffCount += 1; businessBranches[idx].dailyIncome += 1000; xp += 25
        bannerMessage = "Нанят сотрудник (+1 000/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func boostBranchAds(_ branchId: UUID) {
        guard let idx = businessBranches.firstIndex(where: { $0.id == branchId }), businessBranches[idx].isOpen else { return }
        let cost = 3500
        guard balance >= cost else { bannerMessage = "Нужно 3 500 грн"; return }
        balance -= cost; businessBranches[idx].adLevel += 1; businessBranches[idx].dailyIncome += 950; xp += 25
        bannerMessage = "Реклама запущена (+950/день)"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func collectBusinessCash() {
        let total = businessPendingTotal
        guard total > 0 else { bannerMessage = "В кассах пока 0 грн"; return }
        balance += total; totalProfit += total
        for i in businessBranches.indices { businessBranches[i].pendingCash = 0 }
        xp += 30
        bannerMessage = "Забрано +\(formatGrn(total))!"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    private func setupContracts() {
        contracts = [
            ContractTask(title: "Совершить 2 покупки в lvzh_shop", hint: "Купи любые 2 товара в каталоге или на аукционе", rewardMoney: 3500, rewardXp: 40),
            ContractTask(title: "Забанить скамера по жалобе", hint: "Открой чат со скамером и нажми жалобу", rewardMoney: 4500, rewardXp: 50),
            ContractTask(title: "Заработать +25 000 грн чистого профита", hint: "Продавай товары дороже вложений и собирай кассу бизнеса", rewardMoney: 6500, rewardXp: 75),
            ContractTask(title: "Открыть 1 посылку lvzh", hint: "Нажми «Посылка» в ленте покупок", rewardMoney: 4000, rewardXp: 45),
            ContractTask(title: "Наклеить особый бейдж на товар", hint: "На складе выбери бейдж для лота", rewardMoney: 3800, rewardXp: 45)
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
            case 4: if customBadgeCount >= 1 { completeContract(at: i) }
            default: break
            }
        }
    }

    private func completeContract(at idx: Int) {
        contracts[idx].isCompleted = true
        balance += contracts[idx].rewardMoney
        xp += contracts[idx].rewardXp
        bannerMessage = "Контракт выполнен: +\(formatGrn(contracts[idx].rewardMoney))!"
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
        bannerMessage = "В сейф убрано: \(formatGrn(safe))"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func withdrawFromSafe(amount: Int) {
        let take = min(safeVault, max(0, amount))
        guard take > 0 else { return }
        safeVault -= take; balance += take
        bannerMessage = "Снято из сейфа: \(formatGrn(take))"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func takeLoan(amount: Int = 15000) {
        guard debtAmount == 0 else { bannerMessage = "Сначала верни текущий займ"; return }
        balance += amount; debtAmount = Int(Double(amount) * 1.15)
        bannerMessage = "Взят займ \(formatGrn(amount))"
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
        let cost = workshopLevel * 4500
        guard balance >= cost else { bannerMessage = "Нужно \(formatGrn(cost))"; return }
        balance -= cost; workshopLevel += 1; xp += 50
        refreshContracts()
        bannerMessage = "Мастерская ур. \(workshopLevel)!"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func refreshWorld(showBanner: Bool = true) {
        worldDay += 1
        onlinePlayersCount = max(85, onlinePlayersCount + Int.random(in: -10...18))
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
                let useScammer = !scamSellers.isEmpty && (idx % 9 == 0)
                let seller = useScammer ? scamSellers[idx % scamSellers.count] : fallbackClean[idx % fallbackClean.count]
                let isHot = (idx % 2 == 0)
                let isRare = (idx % 4 == 0)
                let factor = isHot ? 0.82 : 0.94
                let newMult = isNew ? 1.09 : 1.0
                let ask = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * newMult * factor / 100) * 100)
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

        auctionLots = catalog.shuffled().prefix(4).map { item in
            let cond: LotCondition = [.broken, .weakPart, .dirtyBug, .good].randomElement()!
            let startBid = max(1200, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.72 / 100) * 100)
            let buyNow = max(startBid + 1500, Int(Double(adjustedMarketPrice(for: item)) * cond.priceMultiplier * 0.94 / 100) * 100)
            return AuctionLot(item: item, condition: cond, currentBid: startBid, buyNowPrice: buyNow)
        }

        if showBanner {
            bannerMessage = "День \(worldDay) в lvzh_shop!"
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
        bannerMessage = "Лот \(auctionLots[idx].item.title) взят!"
        persist()
        CartoonSoundEngine.shared.playSfx(.coin)
    }

    public func inspectListing(_ listingId: UUID) {
        guard let idx = listings.firstIndex(where: { $0.id == listingId }), !listings[idx].isChecked else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно 250 грн"; return }
        balance -= cost; listings[idx].isChecked = true
        bannerMessage = "Осмотр пройден: \(listings[idx].item.uniqueCode)"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func openSellerChat(for listing: MarketListing) {
        if let existing = chats.first(where: {
            if case .buyingFromSeller(let id) = $0.kind { return id == listing.id && !$0.isClosed }
            return false
        }) {
            selectedTab = .chats
            bannerMessage = "Чат с @\(existing.partnerName) уже открыт"
            return
        }
        let style: NegotiatorStyle = listing.seller.isScammer ? .scammer : NegotiatorStyle.allCases.filter { $0 != .scammer }.randomElement()!
        let floorPrice = max(1000, Int(Double(listing.askPrice) * 0.86 / 100) * 100)
        let startOffer = max(floorPrice, Int(Double(listing.askPrice) * 0.82 / 100) * 100)

        let session = ChatSession(
            kind: .buyingFromSeller(listingId: listing.id),
            title: listing.item.title, category: listing.item.category,
            partnerName: listing.seller.nickname, partnerRating: listing.seller.rating,
            isScammer: listing.seller.isScammer, style: style,
            askingPrice: listing.askPrice, currentOffer: startOffer, priceLimit: floorPrice,
            patience: (style == .hurrier) ? 3 : 5,
            mood: listing.seller.isScammer ? "Мутный" : "На связи",
            safeEscrowEnabled: true,
            messages: [
                ChatMessage(isFromUser: true, text: "Привет! Готов взять \(listing.item.title) за \(startOffer) грн?", time: nowString()),
                ChatMessage(isFromUser: false, text: "Привет! Отдам за \(listing.askPrice) грн, ниже \(floorPrice) грн не опущу.", time: nowString())
            ]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
        bannerMessage = "Открыт чат с @\(listing.seller.nickname)"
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
        let cost = (badge == .none) ? 0 : 700
        guard balance >= cost else { bannerMessage = "Нужно 700 грн"; return }
        if cost > 0 { balance -= cost; inventory[idx].spentOnPrep += cost; customBadgeCount += 1; xp += 25 }
        inventory[idx].editionBadge = badge
        if badge == .megaGlare { inventory[idx].hasGlareWrap = true }
        refreshContracts()
        bannerMessage = "Бейдж «\(badge.rawValue)» применён!"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func toggleGlareWrap(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        if inventory[idx].hasGlareWrap {
            inventory[idx].hasGlareWrap = false
            bannerMessage = "Бликовая плёнка снята"
            persist()
            CartoonSoundEngine.shared.playSfx(.click)
            return
        }
        let cost = 400
        guard balance >= cost else { bannerMessage = "Нужно 400 грн на блик"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlareWrap = true; xp += 15
        bannerMessage = "Блик нанесён (+5% к цене)!"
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
        let cost = 600
        guard balance >= cost else { bannerMessage = "Нужно 600 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasBatterySwap = true; xp += 20
        bannerMessage = "Батарея заменена (+8%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func polishLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isPolished else { return }
        let cost = 350
        guard balance >= cost else { bannerMessage = "Нужно 350 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isPolished = true; xp += 15
        bannerMessage = "Чистка выполнена (+6%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func addProtection(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasGlassOrProtect else { return }
        let cost = 250
        guard balance >= cost else { bannerMessage = "Нужно 250 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasGlassOrProtect = true; xp += 10
        bannerMessage = "Защита добавлена (+4%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func addKit(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].hasExtraKit else { return }
        let cost = 450
        guard balance >= cost else { bannerMessage = "Нужно 450 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].hasExtraKit = true; xp += 15
        bannerMessage = "Комплект собран (+5%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.repair)
    }

    public func boostLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isBoosted else { return }
        let cost = 500
        guard balance >= cost else { bannerMessage = "Нужно 500 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isBoosted = true; xp += 15
        bannerMessage = "Лот в ТОПе (+4%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func insureLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }), !inventory[idx].isInsured else { return }
        let cost = 300
        guard balance >= cost else { bannerMessage = "Нужно 300 грн"; return }
        balance -= cost; inventory[idx].spentOnPrep += cost; inventory[idx].isInsured = true; xp += 10
        bannerMessage = "Страховка подключена (+3%)"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    public func quickFlipLot(_ lotId: UUID) {
        guard let idx = inventory.firstIndex(where: { $0.id == lotId }) else { return }
        let lot = inventory[idx]
        let quickPrice = max(1000, Int(Double(lot.currentValue) * 0.88 / 100) * 100)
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
        let maxReasonablePrice = max(6000, Int(Double(max(lot.currentValue, lot.item.marketPrice)) * 2.0))
        let clampedPrice = max(1000, min(price, maxReasonablePrice))

        inventory[idx].listedPrice = clampedPrice
        let buyer = buyerPool.randomElement()!
        let style: NegotiatorStyle = buyer.scammer ? .scammer : .friendlyPupsik
        let ceiling = max(1200, min(maxReasonablePrice, Int(Double(clampedPrice) * 1.03 / 100) * 100))
        let initial = max(1000, Int(Double(clampedPrice) * 0.84 / 100) * 100)

        let session = ChatSession(
            kind: .sellingToBuyer(lotId: lot.id), title: lot.item.title, category: lot.item.category,
            partnerName: buyer.name, partnerRating: buyer.rating, isScammer: buyer.scammer, style: style,
            askingPrice: clampedPrice, currentOffer: initial, priceLimit: ceiling,
            messages: [ChatMessage(isFromUser: false, text: "Привет! Готов забрать за \(initial) грн — по рукам?", time: nowString())]
        )
        chats.insert(session, at: 0)
        selectedTab = .chats
        bannerMessage = "Выставлено за \(formatGrn(clampedPrice))! Написал @\(buyer.name)"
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
        bannerMessage = "Скамер @\(targetName) забанен! +2 000 грн"
        persist()
        CartoonSoundEngine.shared.playSfx(.win)
    }

    public func sendMessage(in chatId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = chats.firstIndex(where: { $0.id == chatId }) else { return }
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: trimmed, time: nowString()))

        if !chats[idx].isClosed {
            let low = trimmed.lowercased()
            if low.contains("скид") || low.contains("торг") || low.contains("дешев") || low.contains("уступ") || low.contains("много") || low.contains("дорого") {
                chats[idx].currentOffer = max(1000, chats[idx].currentOffer - 300)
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
        let step = aggressiveBargain ? Int(Double(delta) * 1.3) : delta
        let maxCap = max(5000, Int(Double(chats[idx].askingPrice) * 1.5))
        let updated = max(1000, min(maxCap, chats[idx].currentOffer + step))
        chats[idx].currentOffer = updated
        chats[idx].messages.append(ChatMessage(isFromUser: true, text: "Предлагаю \(formatGrn(updated))", time: nowString()))
        chats[idx].messages.append(ChatMessage(isFromUser: false, text: "Принято, \(formatGrn(updated)) — подтверждаем?", time: nowString()))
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
        bannerMessage = "Закрытые чаты очищены"
        persist()
        CartoonSoundEngine.shared.playSfx(.click)
    }

    private func currentDeliveryInfo() -> DeliveryInfo {
        DeliveryInfo(city: selectedCity, streetAddress: selectedStreet, branchName: selectedBranch, deliveryFee: currentDeliveryFee, statusText: "В пути • \(selectedCity)")
    }

    public func persist() {
        let snap = SaveSnapshot(
            googleAccount: googleAccount, guideCompleted: guideCompleted, themeMode: themeMode,
            accentPreset: accentPreset, designMode: designMode, musicTrack: musicTrack,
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
        googleAccount = snap.googleAccount; guideCompleted = snap.guideCompleted; themeMode = snap.themeMode
        accentPreset = snap.accentPreset; designMode = snap.designMode; musicTrack = snap.musicTrack
        selectedCategory = snap.selectedCategory; marketEvent = snap.marketEvent; balance = snap.balance
        safeVault = snap.safeVault; debtAmount = snap.debtAmount; totalProfit = snap.totalProfit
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
        xp = 0; reputation = 4.9; worldDay = 1; bonusClaimed = false; guideCompleted = false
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

// MARK: - 7. Root Content View & Onboarding Guide

public struct ContentView: View {
    @StateObject private var vm = LvzhShopViewModel()
    @State private var showGoogleSheet: Bool = false
    @State private var showGameAiSheet: Bool = false
    @State private var showGuideSheet: Bool = false
    @State private var showHundredSheet: Bool = false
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
                    showGuideSheet: $showGuideSheet,
                    showHundredSheet: $showHundredSheet,
                    showSettingsSheet: $showSettingsSheet
                )
                .tag(GameTabSelection.market)
                .tabItem { Label("Покупки", systemImage: "bag.fill") }

                StockTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.stock)
                    .tabItem { Label("Склад", systemImage: "wrench.and.screwdriver.fill") }

                ChatsTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.chats)
                    .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }

                BusinessAndLeadersTabView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet)
                    .tag(GameTabSelection.business)
                    .tabItem { Label("Бизнес", systemImage: "building.2.fill") }

                DailyRouletteTabView(
                    vm: vm, palette: palette,
                    showGameAiSheet: $showGameAiSheet,
                    showGuideSheet: $showGuideSheet,
                    showHundredSheet: $showHundredSheet,
                    showSettingsSheet: $showSettingsSheet
                )
                .tag(GameTabSelection.roulette)
                .tabItem { Label("Рулетка", systemImage: "die.face.5.fill") }
            }
            .buttonStyle(PressBounceStyle())
            .tint(palette.accent)
            .preferredColorScheme(palette.isDark ? .dark : .light)
            .transaction { $0.animation = nil }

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
                .background(Color.black.opacity(0.94))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.mint.opacity(0.65), lineWidth: 2))
                .overlay(GlareHighlightOverlay(cornerRadius: 16, tint: palette.mint, intensity: 0.16))
                .cornerRadius(16)
                .padding(.horizontal, 16).padding(.bottom, 60)
            }

            if !vm.guideCompleted {
                GuideOnboardingOverlayView(vm: vm, palette: palette)
                    .transition(.opacity)
                    .zIndex(50)
            }
        }
        .onOpenURL { incomingURL in
            vm.handleIncomingUrl(incomingURL)
        }
        .sheet(isPresented: $showGoogleSheet) {
            RealGoogleSignInSheet(vm: vm, palette: palette)
        }
        .sheet(isPresented: $showGameAiSheet) {
            GameOnlyAiSheetView(vm: vm, palette: palette)
        }
        .sheet(isPresented: $showGuideSheet) {
            NavigationStack {
                GameEssenceContentView(vm: vm, palette: palette, showGameAiSheet: $showGameAiSheet, showHundredSheet: $showHundredSheet)
                    .navigationTitle("Суть игры")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { showGuideSheet = false } } }
            }
        }
        .sheet(isPresented: $showHundredSheet) {
            HundredFeaturesSheetView(vm: vm, palette: palette)
        }
        .sheet(isPresented: $showSettingsSheet) {
            NavigationStack {
                SettingsContentView(vm: vm, palette: palette, showGoogleSheet: $showGoogleSheet, showGameAiSheet: $showGameAiSheet, showHundredSheet: $showHundredSheet)
                    .navigationTitle("Настройки")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { showSettingsSheet = false } } }
            }
        }
        .environment(\.locale, Locale(identifier: "ru_RU"))
    }
}

struct GuideOnboardingOverlayView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @State private var stepIndex: Int = 0

    private let steps: [(tab: GameTabSelection, badge: String, title: String, text: String)] = [
        (.market, "ШАГ 1 / 5 • ПОКУПКИ", "Выбирай лоты и смотри выгоду", "Здесь 8 категорий по 52 товара. Смотри цену, прогноз прибыли и состояние, торгуйся в чате или открывай посылки."),
        (.stock, "ШАГ 2 / 5 • СКЛАД", "Чини, улучшай и клеи блик", "В мастерской можно починить поломки, заменить батарею, добавить блик (+5%) или бейджи и выставить лот дороже."),
        (.chats, "ШАГ 3 / 5 • ЧАТЫ", "Общайся и лови скамеров", "Собеседники отвечают и по сделке, и на свободные вопросы. Подозрительных можно забанить за +2 000 грн."),
        (.business, "ШАГ 4 / 5 • БИЗНЕС", "Строй сеть и обгоняй в топе", "Открывай точки бизнеса, нанимай штат, запускай рекламу, забирай кассу и поднимайся в таблице лидеров."),
        (.roulette, "ШАГ 5 / 5 • РУЛЕТКА", "Крути 40/60 и включай мелодии", "Шанс выигрыша 40%, проигрыша — 60%. Здесь же можно сменить фоновую мелодию и проверить удачу.")
    ]

    var body: some View {
        let current = steps[min(stepIndex, steps.count - 1)]

        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()

            VStack(spacing: 18) {
                HStack(spacing: 14) {
                    GuideCharacterAvatarView(palette: palette, size: 64)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(current.badge)
                            .font(.system(.caption2, design: .rounded).weight(.black))
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(6)
                        Text(current.title)
                            .font(.system(.headline, design: .rounded).weight(.black))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }

                Text(current.text)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundColor(.white.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    ForEach(0..<steps.count, id: \.self) { idx in
                        Capsule()
                            .fill(idx == stepIndex ? palette.mint : Color.white.opacity(0.25))
                            .frame(height: 6)
                    }
                }

                HStack(spacing: 12) {
                    if stepIndex > 0 {
                        Button("Назад") {
                            stepIndex -= 1
                            vm.selectedTab = steps[stepIndex].tab
                            CartoonSoundEngine.shared.playSfx(.click)
                        }
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .padding(.horizontal, 16).padding(.vertical, 13)
                        .background(Color.white.opacity(0.16)).foregroundColor(.white).cornerRadius(12)
                    }

                    Button {
                        if stepIndex < steps.count - 1 {
                            stepIndex += 1
                            vm.selectedTab = steps[stepIndex].tab
                            CartoonSoundEngine.shared.playSfx(.click)
                        } else {
                            vm.selectedTab = .market
                            vm.completeGuideOnboarding()
                        }
                    } label: {
                        Text(stepIndex < steps.count - 1 ? "Дальше" : "Погнали играть!")
                            .font(.system(.subheadline, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(palette.mint).foregroundColor(.black).cornerRadius(12)
                            .overlay(GlareHighlightOverlay(cornerRadius: 12, tint: .white, intensity: 0.25))
                    }
                }
            }
            .padding(20)
            .background(
                LinearGradient(
                    colors: [palette.headerTop, palette.headerBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(palette.mint.opacity(0.75), lineWidth: 2))
            .overlay(GlareHighlightOverlay(cornerRadius: 22, tint: .white, intensity: 0.14))
            .cornerRadius(22)
            .padding(20)
        }
    }
}

// MARK: - 8. "Суть игры" & 100 Features Sheet

struct GameEssenceContentView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @Binding var showHundredSheet: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    GuideCharacterAvatarView(palette: palette, size: 56)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Суть игры lvzh_shop").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                        Text("Создатели: @\(vm.activeDisplayName) и Максим").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                        Text("Покупай выгодно → улучшай на складе → продавай с плюсом → строй сеть бизнеса")
                            .font(.system(.caption, design: .rounded)).foregroundColor(.white.opacity(0.88))
                    }
                }
                .padding(18)
                .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(GlareHighlightOverlay(cornerRadius: 18, tint: .white, intensity: 0.16))
                .cornerRadius(18)

                VStack(alignment: .leading, spacing: 14) {
                    CartoonTermLabel(term: "1. Покупки (52 товара в каждой из 8 вкладок)", meaning: "Смотри цену, выгоду и состояние лота, торгуйся в чате, открывай посылки или играй в 40/60.", palette: palette)
                    CartoonTermLabel(term: "2. Склад и сервис", meaning: "Делай ремонт, меняй батареи, клей блик и бейджи — так стоимость товара растёт.", palette: palette)
                    CartoonTermLabel(term: "3. Чаты и анти-скам", meaning: "Задавай любые вопросы про скидку, состояние, доставку и жизнь; скамеров можно забанить за +2 000 грн.", palette: palette)
                    CartoonTermLabel(term: "4. Бизнес и таблица лидеров", meaning: "Открывай филиалы, нанимай сотрудников, запускай рекламу, забирай кассу и обгоняй игроков по капиталу.", palette: palette)
                    CartoonTermLabel(term: "5. Рулетка (40% выигрыш / 60% проигрыш)", meaning: "Честный шанс: 40% побед и 60% неудач. Плюс разные фоновые мелодии и приколюхи.", palette: palette)
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(18)

                Button { vm.triggerFunTrick() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "wand.and.stars")
                        Text("Приколюха: зарядить удачу (+1 200 грн)")
                    }
                    .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(palette.gold).foregroundColor(.black).cornerRadius(14)
                    .overlay(GlareHighlightOverlay(cornerRadius: 14, tint: .white, intensity: 0.25))
                }

                Button { showHundredSheet = true; CartoonSoundEngine.shared.playSfx(.click) } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles.tv.fill")
                        Text("Все фишки и приколы (100 пунктов)")
                    }
                    .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(palette.accent).foregroundColor(.white).cornerRadius(14)
                }

                Button { showGameAiSheet = true; CartoonSoundEngine.shared.playSfx(.ai) } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "brain.head.profile")
                        Text("Спросить нейросеть lvzh_AI")
                    }
                    .font(.system(.subheadline, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(palette.mint).foregroundColor(.black).cornerRadius(14)
                }
            }
            .padding(18).padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(palette.bg)
    }
}

struct HundredFeaturesSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss
    @State private var onlyTricks: Bool = false

    private var visibleFeatures: [HundredFeatureItem] {
        onlyTricks ? vm.hundredFeatures.filter(\.isFunTrick) : vm.hundredFeatures
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Button { onlyTricks = false } label: {
                        Text("Все (100)")
                            .font(.system(.caption, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(!onlyTricks ? palette.accent : palette.card)
                            .foregroundColor(!onlyTricks ? .white : palette.textPrimary)
                            .cornerRadius(11)
                    }
                    Button { onlyTricks = true } label: {
                        Text("Только приколы")
                            .font(.system(.caption, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(onlyTricks ? palette.gold : palette.card)
                            .foregroundColor(onlyTricks ? .black : palette.textPrimary)
                            .cornerRadius(11)
                    }
                }
                .padding(14).background(palette.bg)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(visibleFeatures) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("#\(item.id) • \(item.category)")
                                        .font(.system(.caption2, design: .rounded).weight(.black))
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(item.isFunTrick ? palette.gold : palette.accent.opacity(0.22))
                                        .foregroundColor(item.isFunTrick ? .black : palette.textPrimary)
                                        .cornerRadius(6)
                                    Spacer()
                                }
                                Text(item.title)
                                    .font(.system(.subheadline, design: .rounded).weight(.black))
                                    .foregroundColor(palette.textPrimary)
                                Text(item.description)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(palette.textSecondary)
                            }
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(15)
                        }
                    }
                    .padding(16).padding(.bottom, 24)
                }
                .background(palette.bg)
            }
            .navigationTitle("100 фишек и приколов")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

// MARK: - 9. Google Auth & All-Topic AI Sheet

struct RealGoogleSignInSheet: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    @State private var realEmail: String = ""
    @State private var realName: String = ""
    @State private var realNick: String = ""
    @State private var validationError: String? = nil

    private let quickAccounts: [(email: String, name: String, nick: String)] = [
        ("maksimmartunenko47@gmail.com", "Максим", "maksim_lvzh"),
        ("lvzh.player@gmail.com", "Игрок lvzh", "lvzh_pro")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            GameAppIconView(palette: palette, size: 46)
                            CartoonTermLabel(
                                term: "Вход через Google и профиль lvzh_shop",
                                meaning: "Войди в один клик или укажи свой Gmail и ник — профиль сохранится в игре, а при первом входе придёт +10 000 грн",
                                palette: palette
                            )
                        }
                        if vm.googleAccount.isSignedIn {
                            Text("Активен: \(vm.googleAccount.email) (@\(vm.activeDisplayName))")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(palette.mint)
                        }
                    }
                    .padding(16)
                    .background(palette.card)
                    .overlay(GlareHighlightOverlay(cornerRadius: 18, tint: palette.mint, intensity: 0.14))
                    .cornerRadius(18)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Быстрый вход в аккаунт").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        ForEach(quickAccounts, id: \.email) { acc in
                            Button {
                                hideKeyboard()
                                vm.saveRealGoogleAccount(email: acc.email, name: acc.name, nick: acc.nick)
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "person.crop.circle.fill").font(.title2).foregroundColor(palette.accent)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(acc.name).font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                        Text("\(acc.email) • @\(acc.nick)").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                    }
                                    Spacer()
                                    Text("Войти")
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(palette.accent).foregroundColor(.white).cornerRadius(8)
                                }
                                .padding(12).background(palette.bg).cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Свой Google-аккаунт").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                        TextField("name@gmail.com", text: $realEmail)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(palette.textPrimary)
                            .padding(13).background(palette.bg).cornerRadius(12)

                        TextField("Твоё имя", text: $realName)
                            .foregroundColor(palette.textPrimary)
                            .padding(13).background(palette.bg).cornerRadius(12)

                        TextField("Твой ник в игре", text: $realNick)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(palette.textPrimary)
                            .padding(13).background(palette.bg).cornerRadius(12)

                        if let err = validationError {
                            Text(err).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(.red)
                        }

                        Button {
                            hideKeyboard()
                            let cleanMail = realEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                            guard cleanMail.contains("@"), cleanMail.contains(".") else {
                                validationError = "Введи корректный адрес почты (например, name@gmail.com)"
                                CartoonSoundEngine.shared.playSfx(.alert)
                                return
                            }
                            validationError = nil
                            vm.saveRealGoogleAccount(email: cleanMail, name: realName, nick: realNick)
                            dismiss()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Войти и сохранить")
                            }
                            .font(.system(.subheadline, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                            .overlay(GlareHighlightOverlay(cornerRadius: 12, tint: .white, intensity: 0.22))
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    if vm.googleAccount.isSignedIn {
                        Button(role: .destructive) {
                            vm.signOutGoogle()
                            dismiss()
                        } label: {
                            Text("Выйти из Google-аккаунта")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(palette.card).cornerRadius(12)
                        }
                    }
                }
                .padding(18).padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
            }
            .background(palette.bg)
            .navigationTitle("Вход через Google")
            .navigationBarTitleDisplayMode(.inline)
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
        "Кто создатель игры?"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        GameAppIconView(palette: palette, size: 40)
                        CartoonTermLabel(
                            term: "Нейросеть lvzh_AI",
                            meaning: "Отвечает на любые вопросы по игре и не только",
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
                .background(palette.bg)

                HStack(spacing: 10) {
                    TextField("Спроси о чём угодно...", text: $question)
                        .foregroundColor(palette.textPrimary)
                        .padding(12).background(palette.bg).cornerRadius(12)
                    Button("Готово") { hideKeyboard() }
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(palette.textSecondary)
                    Button {
                        vm.askGameAi(question)
                        question = ""
                    } label: {
                        Image(systemName: "brain.head.profile").foregroundColor(.black)
                            .padding(11).background(palette.mint).clipShape(Circle())
                    }
                }
                .padding(14).background(palette.card)
            }
            .navigationTitle("lvzh_AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

// MARK: - 10. Market Tab

struct MarketTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool
    @Binding var showGameAiSheet: Bool
    @Binding var showGuideSheet: Bool
    @Binding var showHundredSheet: Bool
    @Binding var showSettingsSheet: Bool

    @State private var selectedListing: MarketListing? = nil
    @State private var showFilterSheet: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 14) {
                    HStack(spacing: 10) {
                        Button { showGoogleSheet = true } label: {
                            HStack(spacing: 6) {
                                GameAppIconView(palette: palette, size: 32)
                                Text(vm.googleAccount.isSignedIn ? "@\(vm.activeDisplayName)" : "Google")
                                    .font(.system(.caption, design: .rounded).weight(.black))
                                    .foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.8)
                            }
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Color.white.opacity(0.16)).cornerRadius(11)
                            .overlay(GlareHighlightOverlay(cornerRadius: 11, tint: .white, intensity: 0.22))
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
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
                                .foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.8)
                        }

                        Spacer(minLength: 6)

                        HStack(spacing: 8) {
                            NeuralBadgeButtonView(palette: palette) {
                                showGameAiSheet = true
                                CartoonSoundEngine.shared.playSfx(.ai)
                            }
                            Button { showGuideSheet = true } label: {
                                Image(systemName: "questionmark.circle.fill")
                                    .font(.body).foregroundColor(.white)
                                    .padding(7).background(Color.white.opacity(0.15)).clipShape(Circle())
                            }
                            Button { showSettingsSheet = true } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.body).foregroundColor(.white)
                                    .padding(7).background(Color.white.opacity(0.15)).clipShape(Circle())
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
                        Text("Лотов: \(vm.filteredListings.count) • Онлайн: \(vm.onlinePlayersCount)")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                            .foregroundColor(.white.opacity(0.92)).lineLimit(1)
                        Spacer()
                        Button("Совет AI") { vm.quickTipFromAi() }
                            .font(.system(.caption2, design: .rounded).weight(.black))
                            .padding(.horizontal, 9).padding(.vertical, 5)
                            .background(palette.mint).foregroundColor(.black).cornerRadius(7)
                        Button("Приколюха") { vm.triggerFunTrick() }
                            .font(.system(.caption2, design: .rounded).weight(.black))
                            .padding(.horizontal, 9).padding(.vertical, 5)
                            .background(palette.gold).foregroundColor(.black).cornerRadius(7)
                    }

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundColor(palette.accent)
                        TextField("Поиск моделей и кодов...", text: $vm.searchText)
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
                .overlay(GlareHighlightOverlay(cornerRadius: 0, tint: .white, intensity: 0.10))

                VStack(alignment: .leading, spacing: 10) {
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
                .padding(.top, 12).background(palette.bg)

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
                        Button { vm.playQuickFlipMiniGame(guessHigher: true) } label: {
                            Text("🎯 Игра 40/60 (1 500)")
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                        }
                        Button { vm.onlyProfitable.toggle() } label: {
                            Text(vm.onlyProfitable ? "Профит ✓" : "Выгодные")
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(vm.onlyProfitable ? palette.accent : palette.card)
                                .foregroundColor(vm.onlyProfitable ? .white : palette.textPrimary).cornerRadius(12)
                        }
                        Button { showHundredSheet = true } label: {
                            Text("100 фишек")
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(palette.card).foregroundColor(palette.textPrimary).cornerRadius(12)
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
                .background(palette.bg)

                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(vm.filteredListings) { listing in
                            Button { selectedListing = listing } label: {
                                HStack(alignment: .top, spacing: 14) {
                                    StudioProductArtworkView(
                                        item: listing.item, condition: listing.condition, isNewItem: listing.isNewItem,
                                        editionBadge: listing.editionBadge, hasGlareWrap: listing.isRareEdition,
                                        palette: palette, width: 94, height: 112,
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
                                            if listing.isRareEdition {
                                                Text("РЕДКИЙ")
                                                    .font(.system(size: 8.5, weight: .black, design: .rounded))
                                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                                    .background(palette.accent).foregroundColor(.white).cornerRadius(5)
                                            }
                                        }

                                        Text("\(listing.item.spec) • \(listing.item.uniqueCode)")
                                            .font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary).lineLimit(1)

                                        HStack(spacing: 8) {
                                            Text(formatGrn(listing.askPrice))
                                                .font(.system(.caption, design: .rounded).weight(.black))
                                                .padding(.horizontal, 9).padding(.vertical, 4)
                                                .background(listing.priceTagTheme.bg)
                                                .foregroundColor(listing.priceTagTheme.fg)
                                                .cornerRadius(8)

                                            let p = vm.estimatedNetProfit(for: listing)
                                            if p > 0 {
                                                Text("+\(formatGrn(p))")
                                                    .font(.system(.caption2, design: .rounded).weight(.black))
                                                    .padding(.horizontal, 7).padding(.vertical, 4)
                                                    .background(Color.green.opacity(0.20))
                                                    .foregroundColor(Color(red: 0.14, green: 0.85, blue: 0.45))
                                                    .cornerRadius(7)
                                            }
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
                                .overlay(GlareHighlightOverlay(cornerRadius: 17, tint: .white, intensity: 0.08))
                                .cornerRadius(17)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 8).padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(palette.bg)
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
    }
}

struct FilterSheetView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    CartoonTermLabel(term: "Состояние товара", meaning: "Новый — из коробки; Б/у — уже был у владельца", palette: palette)
                    Picker("Состояние", selection: $vm.conditionFilter) {
                        ForEach(ItemConditionState.allCases, id: \.self) { st in Text(st.rawValue).tag(st) }
                    }.pickerStyle(.segmented)

                    Toggle("Только редкие издания", isOn: $vm.onlyRareDeals)
                        .font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)

                    Text("Цена от и до (грн)").font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                    HStack(spacing: 12) {
                        TextField("От какой цены", text: $vm.minPriceFilterText)
                            .keyboardType(.numberPad)
                            .foregroundColor(palette.textPrimary).padding(12).background(palette.card).cornerRadius(12)
                        TextField("До какой цены", text: $vm.maxPriceFilterText)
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
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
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

    private var current: MarketListing { vm.listings.first(where: { $0.id == listing.id }) ?? listing }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        StudioProductArtworkView(
                            item: current.item, condition: current.condition, isNewItem: current.isNewItem,
                            editionBadge: current.editionBadge, hasGlareWrap: true, palette: palette, width: 108, height: 126,
                            zoomed: zoomPhoto, phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                        )
                        VStack(alignment: .leading, spacing: 7) {
                            Text(current.item.title)
                                .font(.system(.title3, design: .rounded).weight(.black))
                                .foregroundColor(palette.textPrimary).lineLimit(2)
                            Text("Код: \(current.item.uniqueCode)")
                                .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                            Text(formatGrn(current.askPrice))
                                .font(.system(.headline, design: .rounded).weight(.black))
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(current.priceTagTheme.bg).foregroundColor(current.priceTagTheme.fg).cornerRadius(8)
                            let est = vm.estimatedNetProfit(for: current)
                            Text("Ориентир выгоды: \(est >= 0 ? "+" : "")\(formatGrn(est))")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(est >= 0 ? palette.mint : palette.textSecondary)
                            Button("Сменить цвет ценника") { vm.rerollListingPriceTag(listingId: current.id) }
                                .font(.system(.caption, design: .rounded).weight(.bold)).padding(.horizontal, 10).padding(.vertical, 6)
                                .background(palette.card).cornerRadius(8)
                            Button(zoomPhoto ? "Обычный ракурс" : "Осмотреть крупно") { zoomPhoto.toggle() }
                                .font(.system(.caption, design: .rounded).weight(.bold)).padding(.horizontal, 10).padding(.vertical, 6)
                                .background(palette.card).cornerRadius(8)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        CartoonTermLabel(term: "История и проверка", meaning: "Что было с вещью и какие минусы можно исправить", palette: palette)
                        Text(current.storyDetail).font(.system(.caption, design: .rounded)).foregroundColor(palette.textPrimary)
                        Text("• \(current.condition.rawValue) — \(current.condition.plainExplanation)")
                            .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(current.condition.badgeColor)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(16)

                    VStack(alignment: .leading, spacing: 10) {
                        CartoonTermLabel(term: "Доставка и отделение", meaning: "Куда приедет товар после покупки", palette: palette)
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
                    .padding(16).background(palette.card).cornerRadius(16)

                    HStack(spacing: 12) {
                        Button { vm.inspectListing(current.id) } label: {
                            Text(current.isChecked ? "Осмотрено ✓" : "Осмотр (250)")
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
                            .overlay(GlareHighlightOverlay(cornerRadius: 14, tint: palette.mint, intensity: 0.18))
                    }
                }
                .padding(18)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(palette.bg)
            .navigationTitle("Карточка товара")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }
}

// MARK: - 11. Stock & Workshop Tab

struct StockTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            CartoonTermLabel(
                                term: "Мастерская ур. \(vm.workshopLevel)",
                                meaning: "Снижает цену ремонта и повышает качество подготовки вещей к продаже",
                                palette: palette
                            )
                            Text("Баланс: \(formatGrn(vm.balance)) • Склад: \(formatGrn(vm.stockEstimatedValue))")
                                .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                        }
                        Spacer()
                        Button { vm.upgradeWorkshop() } label: {
                            Text("Апгрейд (\(formatGrn(vm.workshopLevel * 4500)))")
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 10)
                                .background(palette.gold).foregroundColor(.black).cornerRadius(11)
                        }
                    }
                    .padding(16)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .leading, endPoint: .trailing))
                    .overlay(GlareHighlightOverlay(cornerRadius: 18, tint: .white, intensity: 0.12))
                    .cornerRadius(18)

                    if vm.inventory.isEmpty {
                        Text("На складе пока пусто. Выбери товар в «Покупках» или открой посылку.")
                            .font(.system(.subheadline, design: .rounded)).foregroundColor(palette.textSecondary).padding(24).frame(maxWidth: .infinity).background(palette.card).cornerRadius(16)
                    } else {
                        ForEach(vm.inventory) { lot in
                            StockLotCard(vm: vm, lot: lot, palette: palette)
                        }
                    }
                }
                .padding(18).padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralBadgeButtonView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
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

    private var rebuildDelta: Int {
        lot.refurbishedValue - lot.totalInvested
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                StudioProductArtworkView(
                    item: lot.item, condition: lot.condition, isNewItem: lot.isNewItem,
                    editionBadge: lot.editionBadge, hasGlareWrap: lot.hasGlareWrap,
                    palette: palette, width: 88, height: 102,
                    phoneAnimationsEnabled: vm.phoneAnimationsEnabled
                )
                VStack(alignment: .leading, spacing: 5) {
                    Text(lot.item.title).font(.system(.headline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                    Text("Вложено: \(formatGrn(lot.totalInvested))").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                    Text("Сейчас: ~\(formatGrn(lot.currentValue))").font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.accent)
                    Text("После ребилда: ~\(formatGrn(lot.refurbishedValue)) (\(rebuildDelta >= 0 ? "+" : "")\(formatGrn(rebuildDelta)) к вложениям)")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundColor(rebuildDelta >= 0 ? palette.mint : palette.textSecondary)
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
                            Text("Батарея (600)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isPolished {
                        Button { vm.polishLot(lot.id) } label: {
                            Text("Чистка (350)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
                        }
                    }
                    if !lot.hasGlassOrProtect {
                        Button { vm.addProtection(lot.id) } label: {
                            Text("Защита (250)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.hasExtraKit {
                        Button { vm.addKit(lot.id) } label: {
                            Text("Комплект (450)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                        }
                    }
                    if !lot.isBoosted {
                        Button { vm.boostLot(lot.id) } label: {
                            Text("ТОП (500)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                        }
                    }
                    if !lot.isInsured {
                        Button { vm.insureLot(lot.id) } label: {
                            Text("Страховка (300)").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                        }
                    }
                    Button { vm.quickFlipLot(lot.id) } label: {
                        Text("Быстрый сбыт").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(CustomEditionBadge.allCases.filter { $0 != .none }, id: \.self) { badge in
                        Button { vm.applyEditionBadge(badge, to: lot.id) } label: {
                            Text("+ \(badge.rawValue) (700)")
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(lot.editionBadge == badge ? palette.gold : palette.bg)
                                .foregroundColor(lot.editionBadge == badge ? .black : palette.textPrimary)
                                .cornerRadius(9)
                        }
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
                    vm.listLotForSale(lot.id, price: max(1000, p))
                }
                .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 13).padding(.vertical, 12).background(palette.accent).foregroundColor(.white).cornerRadius(11)
            }
        }
        .padding(16).background(palette.card).overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.border, lineWidth: 2)).cornerRadius(18)
    }
}

// MARK: - 12. Chats Tab

struct ChatsTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool

    var body: some View {
        NavigationStack {
            List {
                if vm.chats.isEmpty {
                    Text("Чатов пока нет. Открой товар в «Покупках» для торга или выставь лот со «Склада».")
                        .font(.system(.subheadline, design: .rounded)).foregroundColor(palette.textSecondary)
                } else {
                    ForEach(vm.chats) { session in
                        NavigationLink {
                            ChatRoomView(vm: vm, chatId: session.id, palette: palette, showGameAiSheet: $showGameAiSheet)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("@\(session.partnerName)").font(.system(.headline, design: .rounded).weight(.bold))
                                    if session.isScammer {
                                        Text("СКАМЕР")
                                            .font(.system(size: 9, weight: .black, design: .rounded))
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(Color.red.opacity(0.2)).foregroundColor(.red).cornerRadius(5)
                                    }
                                    Spacer()
                                    Text(session.isWalkedAway ? "Ушёл" : (session.isClosed ? "Закрыто" : formatGrn(session.currentOffer)))
                                        .font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(session.isClosed ? .gray : palette.accent)
                                }
                                Text("\(session.title) • \(session.style.rawValue)").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary).lineLimit(1)
                                Text(session.messages.last?.text ?? "").font(.system(.caption, design: .rounded)).lineLimit(1)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Чаты (\(vm.chats.count))")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralBadgeButtonView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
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
    @Binding var showGameAiSheet: Bool
    @State private var draft: String = ""

    private var chat: ChatSession? { vm.chats.first(where: { $0.id == chatId }) }

    var body: some View {
        VStack(spacing: 0) {
            if let chat = chat {
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("@\(chat.partnerName)")
                                .font(.system(.subheadline, design: .rounded).weight(.black))
                                .foregroundColor(palette.textPrimary).lineLimit(1)
                            Text("\(chat.style.rawValue) • \(formatGrn(chat.currentOffer))")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundColor(palette.accent).lineLimit(1)
                        }
                        Spacer()
                        if !chat.isClosed {
                            Button("Сделка \(formatGrn(chat.currentOffer))") { vm.completeDeal(in: chatId) }
                                .font(.system(.caption, design: .rounded).weight(.black))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(Color.black).foregroundColor(palette.mint).cornerRadius(10)
                        }
                    }

                    if !chat.isClosed {
                        Button { vm.reportScammer(in: chatId) } label: {
                            Text("🚨 Забанить скамера (+2 000 грн)")
                                .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 8)
                                .background(Color.red.opacity(0.16)).foregroundColor(.red).cornerRadius(9)
                        }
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
                .background(palette.bg)

                if !chat.isClosed {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 9) {
                            ForEach(["-1 000 грн", "-500 грн", "+500 грн", "Кто ты?", "Как дела?", "Какое состояние?", "Сделаешь скидку?"], id: \.self) { label in
                                Button {
                                    switch label {
                                    case "-1 000 грн": vm.adjustOffer(in: chatId, delta: -1000)
                                    case "-500 грн": vm.adjustOffer(in: chatId, delta: -500)
                                    case "+500 грн": vm.adjustOffer(in: chatId, delta: 500)
                                    default: vm.sendMessage(in: chatId, text: label)
                                    }
                                } label: {
                                    Text(label).font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 9)
                    }
                    .background(palette.bg)
                }

                HStack(spacing: 10) {
                    TextField("Напиши любой вопрос...", text: $draft)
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
        .navigationTitle(chat?.title ?? "Чат")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NeuralBadgeButtonView(palette: palette) {
                    showGameAiSheet = true
                    CartoonSoundEngine.shared.playSfx(.ai)
                }
            }
        }
    }
}

// MARK: - 13. Business & Leaders Tab

struct BusinessAndLeadersTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @State private var branchRenameDrafts: [UUID: String] = [:]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Мой бизнес lvzh_shop").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Касса: \(formatGrn(vm.businessPendingTotal)) • Сеть: \(formatGrn(vm.businessValuation))")
                                    .font(.system(.caption, design: .rounded)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            Button { vm.collectBusinessCash() } label: {
                                Text("Забрать").font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 13).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                            }
                        }

                        Text("Событие дня: \(vm.marketEvent.rawValue) — \(vm.marketEvent.simpleExplain)")
                            .font(.system(.caption, design: .rounded)).foregroundColor(.white.opacity(0.9))

                        ForEach(vm.businessBranches) { branch in
                            VStack(alignment: .leading, spacing: 9) {
                                HStack {
                                    Text(branch.name).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                    Spacer()
                                    Text(branch.isOpen ? "Ур. \(branch.level) • +\(formatGrn(branch.dailyIncome))/д" : "Закрыто")
                                        .font(.system(.caption2, design: .rounded).weight(.black)).foregroundColor(branch.isOpen ? palette.accent : palette.textSecondary)
                                }
                                Text(branch.whatItDoes).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)

                                if branch.isOpen {
                                    HStack(spacing: 9) {
                                        TextField("Новое название точки", text: Binding(
                                            get: { branchRenameDrafts[branch.id] ?? "" },
                                            set: { branchRenameDrafts[branch.id] = $0 }
                                        ))
                                        .font(.system(.caption, design: .rounded)).foregroundColor(palette.textPrimary)
                                        .padding(.horizontal, 11).padding(.vertical, 8).background(palette.bg).cornerRadius(9)

                                        Button("Сохранить") {
                                            hideKeyboard()
                                            let n = branchRenameDrafts[branch.id] ?? ""
                                            vm.renameBusinessBranch(branch.id, newName: n)
                                            branchRenameDrafts[branch.id] = ""
                                        }
                                        .font(.system(.caption, design: .rounded).weight(.black))
                                        .padding(.horizontal, 11).padding(.vertical, 8).background(palette.mint).foregroundColor(.black).cornerRadius(9)
                                    }

                                    HStack(spacing: 9) {
                                        Button { vm.upgradeBusinessBranch(branch.id) } label: {
                                            Text("Ур. (\(branch.level * 8000))").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.accent).foregroundColor(.white).cornerRadius(9)
                                        }
                                        Button { vm.hireBranchStaff(branch.id) } label: {
                                            Text("Штат (4000)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.mint).foregroundColor(.black).cornerRadius(9)
                                        }
                                        Button { vm.boostBranchAds(branch.id) } label: {
                                            Text("Реклама (3500)").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 9).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                                        }
                                    }
                                } else {
                                    Button { vm.openBusinessBranch(branch.id) } label: {
                                        Text("Открыть точку за 15 000 грн (+\(formatGrn(branch.dailyIncome))/день)")
                                            .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(9)
                                    }
                                }
                            }
                            .padding(13).background(palette.card).cornerRadius(14)
                        }
                    }
                    .padding(16)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(GlareHighlightOverlay(cornerRadius: 18, tint: .white, intensity: 0.12))
                    .cornerRadius(18)

                    VStack(alignment: .leading, spacing: 11) {
                        CartoonTermLabel(term: "Таблица лидеров lvzh_shop", meaning: "Рейтинг игроков по общему капиталу (деньги + вещи + бизнес)", palette: palette)
                        ForEach(vm.leaderboard) { entry in
                            HStack(spacing: 10) {
                                Text("#\(entry.rank)").font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(entry.rank <= 3 ? palette.gold : palette.textSecondary).frame(width: 30)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.nickname).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(entry.isPlayer ? palette.accent : palette.textPrimary)
                                    Text("\(entry.roleTitle) • Покупок: \(entry.purchasesCount)").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(formatGrn(entry.capital)).font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                                    Text("Очки: \(entry.score)").font(.system(.caption2, design: .rounded)).foregroundColor(palette.textSecondary)
                                }
                            }
                            .padding(12).background(entry.isPlayer ? palette.accent.opacity(0.14) : palette.bg).cornerRadius(12)
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 11) {
                        CartoonTermLabel(term: "Сейф, займы и навыки", meaning: "Сейф хранит деньги; займ даёт деньги под +15%; навыки усиливают игру", palette: palette)
                        Text("Сейф: \(formatGrn(vm.safeVault)) • Долг: \(formatGrn(vm.debtAmount))").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                        HStack(spacing: 9) {
                            Button { vm.moveToSafe(amount: 5000) } label: {
                                Text("В сейф 5 000").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.mint).foregroundColor(.black).cornerRadius(10)
                            }
                            Button { vm.withdrawFromSafe(amount: 5000) } label: {
                                Text("Из сейфа 5 000").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).foregroundColor(palette.textPrimary).cornerRadius(10)
                            }
                            if vm.debtAmount == 0 {
                                Button { vm.takeLoan() } label: {
                                    Text("Займ 15 000").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.gold).foregroundColor(.black).cornerRadius(10)
                                }
                            } else {
                                Button { vm.repayLoan() } label: {
                                    Text("Вернуть \(formatGrn(vm.debtAmount))").font(.system(.caption2, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(Color.orange).foregroundColor(.white).cornerRadius(10)
                                }
                            }
                        }

                        HStack(spacing: 9) {
                            Button { vm.upgradePerk("eye") } label: {
                                Text("Осмотр ур.\(vm.perkEye)").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).cornerRadius(10)
                            }
                            Button { vm.upgradePerk("talk") } label: {
                                Text("Торг ур.\(vm.perkTalk)").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).cornerRadius(10)
                            }
                            Button { vm.upgradePerk("radar") } label: {
                                Text("Доставка ур.\(vm.perkRadar)").font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 10).background(palette.bg).cornerRadius(10)
                            }
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 11) {
                        CartoonTermLabel(term: "Аукцион и контракты", meaning: "Аукцион — быстрый выкуп лота; контракты — награды за цели", palette: palette)
                        ForEach(vm.auctionLots.filter { !$0.isClaimed }) { lot in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(lot.item.title).font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text("Старт: \(formatGrn(lot.currentBid)) • Блиц: \(formatGrn(lot.buyNowPrice))").font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                                }
                                Spacer()
                                Button("Взять") { vm.placeAuctionBid(lot.id, amount: lot.buyNowPrice) }
                                    .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(9)
                            }
                            .padding(11).background(palette.bg).cornerRadius(12)
                        }

                        ForEach(vm.contracts) { task in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(task.title).font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                                    Text(task.hint).font(.system(.caption2, design: .rounded)).foregroundColor(palette.textSecondary)
                                    Text("Награда: +\(formatGrn(task.rewardMoney)) • +\(task.rewardXp) XP").font(.system(.caption2, design: .rounded).weight(.bold)).foregroundColor(palette.accent)
                                }
                                Spacer()
                                Text(task.isCompleted ? "Готово ✓" : "В работе").font(.system(.caption, design: .rounded).weight(.black)).foregroundColor(task.isCompleted ? .green : palette.textSecondary)
                            }
                            .padding(11).background(palette.bg).cornerRadius(12)
                        }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)
                }
                .padding(18).padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") { hideKeyboard() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NeuralBadgeButtonView(palette: palette) {
                        showGameAiSheet = true
                        CartoonSoundEngine.shared.playSfx(.ai)
                    }
                }
            }
            .background(palette.bg)
            .navigationTitle("Бизнес и лидеры")
        }
    }
}

// MARK: - 14. Daily Roulette Tab (40% Win / 60% Loss)

struct DailyRouletteTabView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGameAiSheet: Bool
    @Binding var showGuideSheet: Bool
    @Binding var showHundredSheet: Bool
    @Binding var showSettingsSheet: Bool

    @State private var resultTitle: String = "Рулетка готова (40% / 60%)"
    @State private var resultDesc: String = "Шанс выигрыша — 40%, проигрыша — 60%. Выбери ежедневный приз или крутку за 2 000 грн"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            GameAppIconView(palette: palette, size: 42)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Рулетка (40% / 60%)")
                                    .font(.system(.headline, design: .rounded).weight(.black)).foregroundColor(.white)
                                Text("Серия: \(vm.rouletteStreak) • День \(vm.worldDay) • \(formatGrn(vm.balance))")
                                    .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.mint)
                            }
                            Spacer()
                            NeuralBadgeButtonView(palette: palette) {
                                showGameAiSheet = true
                                CartoonSoundEngine.shared.playSfx(.ai)
                            }
                            Button { showGuideSheet = true } label: {
                                Image(systemName: "questionmark.circle.fill").foregroundColor(.white).padding(7).background(Color.white.opacity(0.15)).clipShape(Circle())
                            }
                            Button { showSettingsSheet = true } label: {
                                Image(systemName: "gearshape.fill").foregroundColor(.white).padding(7).background(Color.white.opacity(0.15)).clipShape(Circle())
                            }
                        }
                        CartoonTermLabel(
                            term: "Шансы: 40% выигрыш, 60% проигрыш",
                            meaning: "Каждый прокрут проверяет удачу 40/60: при победе получаешь приз, при проигрыше теряешь ставку 2 000 грн",
                            palette: palette
                        )
                    }
                    .padding(16)
                    .background(LinearGradient(colors: [palette.headerTop, palette.headerBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(GlareHighlightOverlay(cornerRadius: 18, tint: .white, intensity: 0.14))
                    .cornerRadius(18)

                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AngularGradient(colors: [palette.accent, palette.gold, palette.mint, Color.pink, Color.cyan, palette.accent], center: .center))
                                .frame(width: 148, height: 148)
                                .overlay(Circle().stroke(palette.textPrimary.opacity(0.35), lineWidth: 3))
                            Circle()
                                .fill(palette.card)
                                .frame(width: 80, height: 80)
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
                                    let res = vm.spinLuckyWheel(extraBonus: 2500, labelPrefix: "Ежедневный")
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
                                    .overlay(GlareHighlightOverlay(cornerRadius: 12, tint: .white, intensity: 0.22))
                            }
                        }
                    }
                    .padding(18).background(palette.card).overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.border, lineWidth: 2)).cornerRadius(18)

                    VStack(alignment: .leading, spacing: 11) {
                        CartoonTermLabel(term: "Выбор фоновой мелодии", meaning: vm.musicTrack.hint, palette: palette)
                        Picker("Мелодия", selection: $vm.musicTrack) {
                            ForEach(MusicTrack.allCases, id: \.self) { t in Text(t.rawValue).tag(t) }
                        }.pickerStyle(.segmented)
                        .onChange(of: vm.musicTrack) { _ in vm.syncAudioSettings() }
                    }
                    .padding(16).background(palette.card).cornerRadius(18)

                    if !vm.spinHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 11) {
                            CartoonTermLabel(term: "История прокрутов", meaning: "Последние результаты (40% выигрыш / 60% проигрыш)", palette: palette)
                            ForEach(vm.spinHistory.prefix(6)) { item in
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
            .background(palette.bg)
            .navigationTitle("Рулетка")
        }
    }
}

// MARK: - 15. Settings View

struct SettingsContentView: View {
    @ObservedObject var vm: LvzhShopViewModel
    let palette: ThemePalette
    @Binding var showGoogleSheet: Bool
    @Binding var showGameAiSheet: Bool
    @Binding var showHundredSheet: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        GameAppIconView(palette: palette, size: 48)
                        CartoonTermLabel(
                            term: "Профиль и вход через Google",
                            meaning: "Подключает твой Google-аккаунт и даёт бонус +10 000 грн",
                            palette: palette
                        )
                    }
                    HStack(spacing: 12) {
                        Circle().fill(Color.fromHex(vm.googleAccount.badgeColorHex)).frame(width: 44, height: 44)
                            .overlay(Text(vm.googleAccount.avatarInitials).font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(.white))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("@\(vm.activeDisplayName)").font(.system(.subheadline, design: .rounded).weight(.black)).foregroundColor(palette.textPrimary)
                            Text(vm.googleAccount.email).font(.system(.caption, design: .rounded)).foregroundColor(palette.textSecondary)
                        }
                        Spacer()
                        Button("Google") { showGoogleSheet = true }
                            .font(.system(.caption, design: .rounded).weight(.black)).padding(.horizontal, 12).padding(.vertical, 8).background(palette.accent).foregroundColor(.white).cornerRadius(10)
                    }
                    Button { showGameAiSheet = true; CartoonSoundEngine.shared.playSfx(.ai) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "brain.head.profile")
                            Text("Открыть нейросеть lvzh_AI")
                        }
                        .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(palette.mint).foregroundColor(.black).cornerRadius(12)
                    }
                    Button { showHundredSheet = true; CartoonSoundEngine.shared.playSfx(.click) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles.tv.fill")
                            Text("Показать 100 фишек и приколов")
                        }
                        .font(.system(.caption, design: .rounded).weight(.black)).frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(palette.gold).foregroundColor(.black).cornerRadius(12)
                    }
                }
                .padding(16).background(palette.card).cornerRadius(18)

                VStack(alignment: .leading, spacing: 13) {
                    CartoonTermLabel(term: "Стиль, цвета, звуки и мелодии", meaning: "Настрой внешний вид и звук под себя", palette: palette)

                    CartoonTermLabel(term: "Режим дизайна карточек", meaning: vm.designMode.hint, palette: palette)
                    Picker("Режим дизайна", selection: $vm.designMode) {
                        ForEach(DesignStyleMode.allCases, id: \.self) { d in Text(d.rawValue).tag(d) }
                    }.pickerStyle(.segmented)
                    .onChange(of: vm.designMode) { _ in vm.persist() }

                    CartoonTermLabel(term: "Тема экрана", meaning: vm.themeMode.hint, palette: palette)
                    Picker("Тема", selection: $vm.themeMode) {
                        ForEach(AppThemeMode.allCases, id: \.self) { m in Text(m.rawValue).tag(m) }
                    }.pickerStyle(.segmented)
                    .onChange(of: vm.themeMode) { _ in vm.persist() }

                    CartoonTermLabel(term: "Цвет акцента", meaning: vm.accentPreset.hint, palette: palette)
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

                    CartoonTermLabel(term: "Фоновая мелодия", meaning: vm.musicTrack.hint, palette: palette)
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

                    Toggle("Агрессивный торг", isOn: $vm.aggressiveBargain)
                        .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                        .onChange(of: vm.aggressiveBargain) { _ in vm.persist() }

                    Toggle("Виброотклик", isOn: $vm.hapticsEnabled)
                        .font(.system(.caption, design: .rounded).weight(.bold)).foregroundColor(palette.textPrimary)
                        .onChange(of: vm.hapticsEnabled) { _ in vm.persist() }

                    Button { vm.reopenGuideOnboarding() } label: {
                        Text("Повторить гид-обучение")
                            .font(.system(.caption, design: .rounded).weight(.black))
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(palette.accent).foregroundColor(.white).cornerRadius(12)
                    }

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
                    Text("Версия 1.0 • Приколюх активировано: \(vm.funActionsUsed)").font(.system(.caption, design: .rounded).weight(.semibold)).foregroundColor(palette.textSecondary)
                }
                .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(palette.card).cornerRadius(18)

                Button(role: .destructive) { vm.resetGame() } label: {
                    Text("Сбросить прогресс").font(.system(.caption, design: .rounded).weight(.bold)).frame(maxWidth: .infinity).padding(.vertical, 14).background(palette.card).cornerRadius(12)
                }
            }
            .padding(18).padding(.bottom, 28)
        }
        .background(palette.bg)
    }
}

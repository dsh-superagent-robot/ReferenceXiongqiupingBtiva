import Foundation
import NaturalLanguage

/// 本地翻译引擎。
/// 云端 Google / Microsoft 凭据未配置时，应用使用随包词典与短语库完成翻译，
/// 并在界面明确标注「本地引擎」。词典覆盖常用旅行与会话表达；未覆盖的长句会给出可读的逐词结果。
final class LocalTranslationService {
    static let shared = LocalTranslationService()

    private init() {}

    func translate(text: String, source: AppLanguage, target: AppLanguage) async throws -> TranslationOutput {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw TranslationError.emptyTranslation }

        // 模拟真实引擎的网络等待，让状态机有稳定的过渡
        try? await Task.sleep(nanoseconds: 260_000_000)

        let resolvedSource: AppLanguage
        if source.isAuto {
            guard let detected = LanguageDetector.detect(trimmed) else {
                throw TranslationError.languageNotDetected
            }
            resolvedSource = detected.language
        } else {
            resolvedSource = source
        }

        if resolvedSource.code == target.code {
            throw TranslationError.sameLanguage
        }

        let resultText: String
        if let phrase = phraseTranslation(trimmed, source: resolvedSource.code, target: target.code) {
            resultText = phrase
        } else if let wordLevel = wordLevelTranslation(trimmed, source: resolvedSource.code, target: target.code) {
            resultText = wordLevel
        } else {
            throw TranslationError.noResult
        }

        let transliteration = TransliterationService.transliterate(resultText, language: target)
        return TranslationOutput(
            text: resultText,
            transliteration: transliteration,
            detectedSource: resolvedSource,
            provider: "本地引擎"
        )
    }

    /// 供建议词与写作工具使用的轻量翻译（不抛错）
    func fastTranslate(text: String, source: AppLanguage, target: AppLanguage) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var resolved = source
        if source.isAuto {
            resolved = LanguageDetector.detect(trimmed)?.language ?? LanguageCatalog.language(for: "en")
        }
        if resolved.code == target.code { return trimmed }
        if let phrase = phraseTranslation(trimmed, source: resolved.code, target: target.code) { return phrase }
        return wordLevelTranslation(trimmed, source: resolved.code, target: target.code)
    }

    // MARK: - 短语库

    private func phraseTranslation(_ text: String, source: String, target: String) -> String? {
        let candidates = lookupCodes(for: source)
        let normalized = Self.lookupNormalize(text)
        for row in Self.phraseTable {
            for code in candidates {
                guard let index = Self.languageIndex(code), index < row.count else { continue }
                if Self.lookupNormalize(row[index]) == normalized {
                    if let targetIndex = Self.languageIndex(target), targetIndex < row.count, !row[targetIndex].isEmpty {
                        return Self.localizeScript(row[targetIndex], target: target)
                    }
                    // 经英语枢轴
                    if let englishIndex = Self.languageIndex("en"), let targetIndex = Self.languageIndex(target),
                       targetIndex < row.count, !row[targetIndex].isEmpty {
                        return Self.localizeScript(row[targetIndex], target: target)
                    }
                }
            }
        }
        return nil
    }

    // MARK: - 逐词翻译

    private func wordLevelTranslation(_ text: String, source: String, target: String) -> String? {
        // 英语 / 中文为强覆盖语言，其余语言通过英语枢轴
        if source == "en" || source == "zh" || source == "zh-Hant" {
            if source == "en", target == "zh" || target == "zh-Hant" {
                return englishToChinese(text, traditional: target == "zh-Hant")
            }
            if source == "zh" || source == "zh-Hant" {
                guard let englishSource = chineseToEnglish(text) else { return nil }
                if target == "en" { return englishSource }
                return englishToTarget(englishSource, target: target)
            }
            return englishToTarget(text, target: target)
        }

        // 西班牙语 / 法语 / 德语：反向词表 → 英语 → 目标
        if let english = reverseLatinToEnglish(text, source: source) {
            if target == "en" { return english }
            if target == "zh" || target == "zh-Hant" {
                return englishToChinese(english, traditional: target == "zh-Hant")
            }
            return englishToTarget(english, target: target)
        }
        return nil
    }

    private func englishToChinese(_ text: String, traditional: Bool) -> String? {
        let tokens = Self.latinTokens(text)
        guard !tokens.isEmpty else { return nil }
        var translated: [String] = []
        var matched = 0
        for token in tokens {
            if let word = Self.enToZh[token] {
                translated.append(word)
                matched += 1
            } else if token.count <= 2 {
                // 冠词、介词等直接省略
                continue
            } else {
                translated.append(token)
            }
        }
        guard matched > 0, Double(matched) / Double(max(tokens.count, 1)) >= 0.25 else { return nil }
        var output = translated.joined()
        output = Self.applyChinesePunctuation(output, from: text)
        return traditional ? Self.toTraditional(output) : output
    }

    private func chineseToEnglish(_ text: String) -> String? {
        let normalized = Self.lookupNormalize(text)
        var index = normalized.startIndex
        var output: [String] = []
        var matchedCharacters = 0
        var totalChinese = 0
        while index < normalized.endIndex {
            let character = normalized[index]
            if Self.isCJK(character) { totalChinese += 1 }
            var matched = false
            // 最长匹配 6 个字符
            let remaining = normalized.distance(from: index, to: normalized.endIndex)
            for length in stride(from: min(6, remaining), through: 1, by: -1) {
                let end = normalized.index(index, offsetBy: length)
                let piece = String(normalized[index..<end])
                if let english = Self.zhToEn[piece], !english.isEmpty {
                    output.append(english)
                    matchedCharacters += piece.count
                    index = end
                    matched = true
                    break
                }
            }
            if !matched {
                index = normalized.index(after: index)
            }
        }
        guard matchedCharacters > 0, Double(matchedCharacters) / Double(max(totalChinese, 1)) >= 0.25 else {
            return nil
        }
        var result = output.joined(separator: " ")
        if text.contains("?") || text.contains("？") { result += "?" }
        else if text.contains("!") || text.contains("！") { result += "!" }
        else if text.hasSuffix("。") || text.hasSuffix(".") { result += "." }
        return String(result.prefix(1)).uppercased() + String(result.dropFirst())
    }

    private func englishToTarget(_ text: String, target: String) -> String? {
        if target == "en" { return text }
        if target == "zh" || target == "zh-Hant" {
            return englishToChinese(text, traditional: target == "zh-Hant")
        }
        guard let dictionary = Self.dictionary(for: target) else { return nil }
        let tokens = Self.latinTokens(text)
        guard !tokens.isEmpty else { return nil }
        var translated: [String] = []
        var matched = 0
        for token in tokens {
            if let word = dictionary[token] {
                translated.append(word)
                matched += 1
            } else if token.count <= 2 {
                continue
            } else {
                translated.append(token)
            }
        }
        guard matched > 0, Double(matched) / Double(max(tokens.count, 1)) >= 0.25 else { return nil }
        var result = translated.joined(separator: " ")
        if text.contains("?") { result += "?" }
        else if text.contains("!") { result += "!" }
        else if text.hasSuffix(".") { result += "." }
        return String(result.prefix(1)).uppercased() + String(result.dropFirst())
    }

    private func reverseLatinToEnglish(_ text: String, source: String) -> String? {
        guard let reverse = Self.reverseDictionary(for: source) else { return nil }
        let tokens = Self.latinTokens(text)
        guard !tokens.isEmpty else { return nil }
        var translated: [String] = []
        var matched = 0
        for token in tokens {
            if let word = reverse[token] {
                translated.append(word)
                matched += 1
            } else if token.count <= 2 {
                continue
            } else {
                translated.append(token)
            }
        }
        guard matched > 0, Double(matched) / Double(max(tokens.count, 1)) >= 0.3 else { return nil }
        return translated.joined(separator: " ")
    }

    // MARK: - 索引与规范化

    static let languageOrder: [String] = ["en", "zh", "es", "fr", "de", "ja", "ko"]

    static func languageIndex(_ code: String) -> Int? {
        let normalized = (code == "zh-Hant") ? "zh" : code
        return languageOrder.firstIndex(of: normalized)
    }

    private func lookupCodes(for code: String) -> [String] {
        if code == "zh-Hant" { return ["zh", "en"] }
        return [code]
    }

    static func lookupNormalize(_ text: String) -> String {
        var value = text
            .folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US"))
            .lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "“", with: "\"")
            .replacingOccurrences(of: "”", with: "\"")
        value = value.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let punctuation = CharacterSet.punctuationCharacters.subtracting(CharacterSet(charactersIn: "'"))
        value = value.trimmingCharacters(in: punctuation)
        value = value.replacingOccurrences(of: "？", with: "?")
            .replacingOccurrences(of: "！", with: "!")
            .replacingOccurrences(of: "，", with: ",")
            .replacingOccurrences(of: "。", with: ".")
        return value
    }

    static func latinTokens(_ text: String) -> [String] {
        let folded = text
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US"))
            .lowercased()
        return folded.split(whereSeparator: { character in
            !(character.isLetter || character == "'" || character == "-")
        }).map { token in
            token.trimmingCharacters(in: CharacterSet(charactersIn: "'-"))
        }.filter { !$0.isEmpty }
    }

    static func isCJK(_ character: Character) -> Bool {
        guard let scalar = character.unicodeScalars.first else { return false }
        return (0x4E00...0x9FFF).contains(scalar.value)
    }

    static func applyChinesePunctuation(_ text: String, from source: String) -> String {
        var output = text
        if source.hasSuffix("?") || source.contains("?") { output += "？" }
        else if source.hasSuffix("!") || source.contains("!") { output += "！" }
        else if source.hasSuffix(".") || source.hasSuffix("。") { output += "。" }
        return output
    }

    static func toTraditional(_ text: String) -> String {
        let mutable = NSMutableString(string: text)
        CFStringTransform(mutable as CFMutableString, nil, "Hans-Hant" as CFString, false)
        return mutable as String
    }

    // MARK: - 词典

    static let enToZh: [String: String] = {
        var result: [String: String] = [:]
        for row in coreTable where row.count >= 7 {
            result[lookupKey(row[0])] = row[1]
        }
        for (english, chinese) in extraEnglishChinese {
            result[lookupKey(english)] = chinese
        }
        return result
    }()

    static let zhToEn: [String: String] = {
        var result: [String: String] = [:]
        for (english, chinese) in enToZh {
            let key = lookupNormalize(chinese)
            if !key.isEmpty, result[key] == nil { result[key] = english }
        }
        for (chinese, english) in extraChineseEnglish {
            result[lookupNormalize(chinese)] = english
        }
        return result
    }()

    static func dictionary(for code: String) -> [String: String]? {
        switch code {
        case "es": return enToSpanish
        case "fr": return enToFrench
        case "de": return enToGerman
        case "ja": return enToJapanese
        case "ko": return enToKorean
        default: return nil
        }
    }

    static func reverseDictionary(for code: String) -> [String: String]? {
        guard let dictionary = dictionary(for: code) else { return nil }
        var result: [String: String] = [:]
        for (english, word) in dictionary {
            let key = lookupKey(word)
            if result[key] == nil { result[key] = english }
        }
        return result
    }

    static let enToSpanish: [String: String] = buildDictionary(index: 2)
    static let enToFrench: [String: String] = buildDictionary(index: 3)
    static let enToGerman: [String: String] = buildDictionary(index: 4)
    static let enToJapanese: [String: String] = buildDictionary(index: 5)
    static let enToKorean: [String: String] = buildDictionary(index: 6)

    private static func buildDictionary(index: Int) -> [String: String] {
        var result: [String: String] = [:]
        for row in coreTable where row.count > index {
            result[lookupKey(row[0])] = row[index]
        }
        return result
    }

    private static func lookupKey(_ value: String) -> String {
        value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US"))
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func localizeScript(_ text: String, target: String) -> String {
        target == "zh-Hant" ? toTraditional(text) : text
    }

    /// 索引：0=en, 1=zh, 2=es, 3=fr, 4=de, 5=ja, 6=ko
    static let coreTable: [[String]] = [
        ["hello", "你好", "hola", "bonjour", "hallo", "こんにちは", "안녕하세요"],
        ["goodbye", "再见", "adiós", "au revoir", "auf wiedersehen", "さようなら", "안녕히 가세요"],
        ["please", "请", "por favor", "s'il vous plaît", "bitte", "お願いします", "부탁합니다"],
        ["thank you", "谢谢", "gracias", "merci", "danke", "ありがとう", "감사합니다"],
        ["yes", "是", "sí", "oui", "ja", "はい", "네"],
        ["no", "不", "no", "non", "nein", "いいえ", "아니요"],
        ["water", "水", "agua", "eau", "wasser", "水", "물"],
        ["coffee", "咖啡", "café", "café", "kaffee", "コーヒー", "커피"],
        ["tea", "茶", "té", "thé", "tee", "お茶", "차"],
        ["food", "食物", "comida", "nourriture", "essen", "食べ物", "음식"],
        ["restaurant", "餐厅", "restaurante", "restaurant", "restaurant", "レストラン", "식당"],
        ["hotel", "酒店", "hotel", "hôtel", "hotel", "ホテル", "호텔"],
        ["airport", "机场", "aeropuerto", "aéroport", "flughafen", "空港", "공항"],
        ["train", "火车", "tren", "train", "zug", "電車", "기차"],
        ["bus", "公交车", "autobús", "bus", "bus", "バス", "버스"],
        ["taxi", "出租车", "taxi", "taxi", "taxi", "タクシー", "택시"],
        ["ticket", "票", "billete", "billet", "fahrkarte", "切符", "표"],
        ["money", "钱", "dinero", "argent", "geld", "お金", "돈"],
        ["price", "价格", "precio", "prix", "preis", "値段", "가격"],
        ["help", "帮助", "ayuda", "aide", "hilfe", "助け", "도움"],
        ["doctor", "医生", "médico", "médecin", "arzt", "医者", "의사"],
        ["hospital", "医院", "hospital", "hôpital", "krankenhaus", "病院", "병원"],
        ["police", "警察", "policía", "police", "polizei", "警察", "경찰"],
        ["friend", "朋友", "amigo", "ami", "freund", "友達", "친구"],
        ["family", "家人", "familia", "famille", "familie", "家族", "가족"],
        ["love", "爱", "amor", "amour", "liebe", "愛", "사랑"],
        ["time", "时间", "tiempo", "temps", "zeit", "時間", "시간"],
        ["today", "今天", "hoy", "aujourd'hui", "heute", "今日", "오늘"],
        ["tomorrow", "明天", "mañana", "demain", "morgen", "明日", "내일"],
        ["yesterday", "昨天", "ayer", "hier", "gestern", "昨日", "어제"],
        ["morning", "早上", "mañana", "matin", "morgen", "朝", "아침"],
        ["night", "夜晚", "noche", "nuit", "nacht", "夜", "밤"],
        ["good", "好", "bueno", "bon", "gut", "良い", "좋은"],
        ["bad", "坏", "malo", "mauvais", "schlecht", "悪い", "나쁜"],
        ["big", "大", "grande", "grand", "groß", "大きい", "큰"],
        ["small", "小", "pequeño", "petit", "klein", "小さい", "작은"],
        ["hot", "热", "caliente", "chaud", "heiß", "熱い", "뜨거운"],
        ["cold", "冷", "frío", "froid", "kalt", "冷たい", "차가운"],
        ["open", "打开", "abierto", "ouvert", "offen", "開いている", "열린"],
        ["closed", "关闭", "cerrado", "fermé", "geschlossen", "閉まっている", "닫힌"],
        ["left", "左边", "izquierda", "gauche", "links", "左", "왼쪽"],
        ["right", "右边", "derecha", "droite", "rechts", "右", "오른쪽"],
        ["near", "近", "cerca", "près", "nah", "近い", "가까운"],
        ["far", "远", "lejos", "loin", "weit", "遠い", "먼"],
        ["one", "一", "uno", "un", "eins", "一つ", "하나"],
        ["two", "二", "dos", "deux", "zwei", "二つ", "둘"],
        ["three", "三", "tres", "trois", "drei", "三つ", "셋"],
        ["what", "什么", "qué", "quoi", "was", "何", "무엇"],
        ["where", "哪里", "dónde", "où", "wo", "どこ", "어디"],
        ["when", "什么时候", "cuándo", "quand", "wann", "いつ", "언제"],
        ["why", "为什么", "por qué", "pourquoi", "warum", "なぜ", "왜"],
        ["how", "怎么", "cómo", "comment", "wie", "どう", "어떻게"],
        ["i", "我", "yo", "je", "ich", "私", "나"],
        ["you", "你", "tú", "vous", "du", "あなた", "너"],
        ["we", "我们", "nosotros", "nous", "wir", "私たち", "우리"],
        ["can", "可以", "poder", "pouvoir", "können", "できる", "할 수 있다"],
        ["want", "想要", "querer", "vouloir", "wollen", "欲しい", "원하다"],
        ["need", "需要", "necesitar", "avoir besoin", "brauchen", "必要", "필요하다"],
        ["have", "有", "tener", "avoir", "haben", "持っている", "가지다"],
        ["go", "去", "ir", "aller", "gehen", "行く", "가다"],
        ["come", "来", "venir", "venir", "kommen", "来る", "오다"],
        ["eat", "吃", "comer", "manger", "essen", "食べる", "먹다"],
        ["drink", "喝", "beber", "boire", "trinken", "飲む", "마시다"],
        ["buy", "买", "comprar", "acheter", "kaufen", "買う", "사다"],
        ["pay", "付款", "pagar", "payer", "bezahlen", "払う", "지불하다"],
        ["speak", "说", "hablar", "parler", "sprechen", "話す", "말하다"],
        ["understand", "理解", "entender", "comprendre", "verstehen", "理解する", "이해하다"],
        ["know", "知道", "saber", "savoir", "wissen", "知る", "알다"],
        ["work", "工作", "trabajar", "travailler", "arbeiten", "働く", "일하다"],
        ["travel", "旅行", "viajar", "voyager", "reisen", "旅行する", "여행하다"],
        ["beautiful", "美丽", "hermoso", "beau", "schön", "美しい", "아름다운"],
        ["happy", "快乐", "feliz", "heureux", "glücklich", "幸せな", "행복한"],
        ["sorry", "抱歉", "lo siento", "désolé", "entschuldigung", "ごめんなさい", "미안합니다"],
        ["name", "名字", "nombre", "nom", "name", "名前", "이름"],
        ["this", "这个", "esto", "ceci", "das", "これ", "이것"],
        ["that", "那个", "eso", "cela", "das", "それ", "그것"],
        ["and", "和", "y", "et", "und", "そして", "그리고"],
        ["but", "但是", "pero", "mais", "aber", "しかし", "그러나"],
        ["not", "不", "no", "ne pas", "nicht", "ない", "아니다"],
        ["very", "非常", "muy", "très", "sehr", "とても", "매우"],
        ["more", "更多", "más", "plus", "mehr", "もっと", "더"],
        ["less", "更少", "menos", "moins", "weniger", "少ない", "덜"]
    ]

    static let extraEnglishChinese: [String: String] = [
        "station": "车站", "room": "房间", "road": "道路", "city": "城市", "country": "国家",
        "people": "人们", "man": "男人", "woman": "女人", "child": "孩子", "book": "书",
        "phone": "电话", "computer": "电脑", "music": "音乐", "movie": "电影", "school": "学校",
        "teacher": "老师", "student": "学生", "office": "办公室", "bank": "银行", "street": "街道",
        "building": "建筑", "car": "汽车", "bicycle": "自行车", "plane": "飞机", "beach": "海滩",
        "mountain": "山", "sea": "海", "sky": "天空", "rain": "雨", "snow": "雪",
        "sun": "太阳", "moon": "月亮", "color": "颜色", "red": "红色", "blue": "蓝色",
        "green": "绿色", "black": "黑色", "white": "白色", "breakfast": "早餐", "lunch": "午餐",
        "dinner": "晚餐", "menu": "菜单", "bill": "账单", "key": "钥匙", "map": "地图",
        "passport": "护照", "luggage": "行李", "platform": "站台", "ticket office": "售票处",
        "entrance": "入口", "exit": "出口", "toilet": "洗手间", "bathroom": "洗手间",
        "left side": "左侧", "right side": "右侧", "straight": "直走", "turn": "转弯",
        "stop": "停", "start": "开始", "again": "再次", "quickly": "快速地", "slowly": "慢慢地",
        "before": "之前", "after": "之后", "with": "和", "without": "没有", "for": "为了",
        "from": "从", "to": "到", "in": "在", "on": "在", "under": "在下面",
        "over": "在上方", "here": "这里", "there": "那里", "now": "现在", "later": "稍后",
        "always": "总是", "never": "从不", "sometimes": "有时", "because": "因为", "if": "如果",
        "world": "世界", "life": "生活", "home": "家", "door": "门", "window": "窗户",
        "table": "桌子", "chair": "椅子", "bed": "床", "kitchen": "厨房", "bathroom key": "洗手间钥匙"
    ]

    static let extraChineseEnglish: [String: String] = [
        "车站": "station", "房间": "room", "道路": "road", "城市": "city", "国家": "country",
        "人们": "people", "男人": "man", "女人": "woman", "孩子": "child", "书": "book",
        "电话": "phone", "电脑": "computer", "音乐": "music", "电影": "movie", "学校": "school",
        "老师": "teacher", "学生": "student", "办公室": "office", "银行": "bank", "街道": "street",
        "建筑": "building", "汽车": "car", "自行车": "bicycle", "飞机": "plane", "海滩": "beach",
        "山": "mountain", "海": "sea", "天空": "sky", "雨": "rain", "雪": "snow",
        "太阳": "sun", "月亮": "moon", "颜色": "color", "红色": "red", "蓝色": "blue",
        "绿色": "green", "黑色": "black", "白色": "white", "早餐": "breakfast", "午餐": "lunch",
        "晚餐": "dinner", "菜单": "menu", "账单": "bill", "钥匙": "key", "地图": "map",
        "护照": "passport", "行李": "luggage", "站台": "platform", "售票处": "ticket office",
        "入口": "entrance", "出口": "exit", "洗手间": "bathroom", "左侧": "left side",
        "右侧": "right side", "直走": "straight", "转弯": "turn", "停": "stop", "开始": "start",
        "再次": "again", "快速地": "quickly", "慢慢地": "slowly", "之前": "before", "之后": "after",
        "没有": "without", "为了": "for", "从": "from", "到": "to", "这里": "here", "那里": "there",
        "现在": "now", "稍后": "later", "总是": "always", "从不": "never", "有时": "sometimes",
        "因为": "because", "如果": "if", "世界": "world", "生活": "life", "家": "home",
        "门": "door", "窗户": "window", "桌子": "table", "椅子": "chair", "床": "bed",
        "厨房": "kitchen"
    ]

    static let phraseTable: [[String]] = [
        ["hello, how are you?", "你好，你好吗？", "hola, ¿cómo estás?", "bonjour, comment allez-vous ?", "hallo, wie geht es dir?", "こんにちは、お元気ですか？", "안녕하세요, 어떻게 지내세요?"],
        ["thank you for your help", "感谢你的帮助", "gracias por tu ayuda", "merci pour votre aide", "danke für deine hilfe", "手伝ってくれてありがとう", "도와주셔서 감사합니다"],
        ["city transit", "城市交通", "transporte urbano", "transports urbains", "stadtverkehr", "都市交通", "도시 교통"],
        ["good morning", "早上好", "buenos días", "bonjour", "guten morgen", "おはようございます", "좋은 아침입니다"],
        ["good afternoon", "下午好", "buenas tardes", "bon après-midi", "guten tag", "こんにちは", "좋은 오후입니다"],
        ["good night", "晚安", "buenas noches", "bonne nuit", "gute nacht", "おやすみなさい", "안녕히 주무세요"],
        ["you're welcome", "不客气", "de nada", "de rien", "bitte schön", "どういたしまして", "천만에요"],
        ["how are you?", "你好吗？", "¿cómo estás?", "comment allez-vous ?", "wie geht es dir?", "お元気ですか？", "어떻게 지내세요?"],
        ["i am fine, thank you", "我很好，谢谢", "estoy bien, gracias", "je vais bien, merci", "mir geht es gut, danke", "元気です、ありがとう", "잘 지내요, 감사합니다"],
        ["what is your name?", "你叫什么名字？", "¿cómo te llamas?", "comment vous appelez-vous ?", "wie heißt du?", "お名前は何ですか？", "이름이 뭐예요?"],
        ["my name is", "我叫", "me llamo", "je m'appelle", "ich heiße", "私の名前は", "제 이름은"],
        ["nice to meet you", "很高兴认识你", "encantado de conocerte", "enchanté de vous rencontrer", "schön dich kennenzulernen", "はじめまして", "만나서 반갑습니다"],
        ["where is the nearest subway station?", "最近的地铁站在哪里？", "¿dónde está la estación de metro más cercana?", "où est la station de métro la plus proche ?", "wo ist die nächste u-bahn-station?", "最寄りの地下鉄駅はどこですか？", "가장 가까운 지하철역이 어디예요?"],
        ["how much does this cost?", "这个多少钱？", "¿cuánto cuesta esto?", "combien ça coûte ?", "wie viel kostet das?", "これはいくらですか？", "이거 얼마예요?"],
        ["i would like a cup of coffee", "我想要一杯咖啡", "quisiera una taza de café", "je voudrais une tasse de café", "ich hätte gern eine tasse kaffee", "コーヒーを一杯ください", "커피 한 잔 주세요"],
        ["where is the bathroom?", "洗手间在哪里？", "¿dónde está el baño?", "où sont les toilettes ?", "wo ist die toilette?", "トイレはどこですか？", "화장실이 어디예요?"],
        ["help!", "救命！", "¡ayuda!", "au secours !", "hilfe!", "助けて！", "도와주세요!"],
        ["i don't understand", "我不明白", "no entiendo", "je ne comprends pas", "ich verstehe nicht", "わかりません", "이해하지 못했어요"],
        ["please speak slowly", "请说慢一点", "por favor, habla más despacio", "parlez plus lentement, s'il vous plaît", "bitte sprich langsamer", "ゆっくり話してください", "천천히 말해 주세요"],
        ["welcome", "欢迎", "bienvenido", "bienvenue", "willkommen", "ようこそ", "환영합니다"],
        ["see you later", "回头见", "hasta luego", "à plus tard", "bis später", "またあとで", "나중에 봐요"],
        ["have a nice day", "祝你今天愉快", "que tengas un buen día", "bonne journée", "einen schönen tag noch", "良い一日を", "좋은 하루 보내세요"],
        ["where are you from?", "你来自哪里？", "¿de dónde eres?", "d'où venez-vous ?", "woher kommst du?", "どこから来ましたか？", "어디에서 왔어요?"],
        ["i am from china", "我来自中国", "soy de china", "je viens de chine", "ich komme aus china", "中国から来ました", "저는 중국에서 왔어요"],
        ["can you help me?", "你能帮我吗？", "¿puedes ayudarme?", "pouvez-vous m'aider ?", "kannst du mir helfen?", "手伝ってもらえますか？", "도와주실 수 있나요?"],
        ["this is delicious", "这很好吃", "esto está delicioso", "c'est délicieux", "das ist lecker", "これはおいしいです", "이거 맛있어요"],
        ["good luck", "祝你好运", "buena suerte", "bonne chance", "viel glück", "幸運を祈ります", "행운을 빌어요"],
        ["i love you", "我爱你", "te amo", "je t'aime", "ich liebe dich", "愛しています", "사랑해요"],
        ["excuse me", "不好意思", "disculpe", "excusez-moi", "entschuldigung", "すみません", "실례합니다"],
        ["no problem", "没问题", "no hay problema", "pas de problème", "kein problem", "問題ありません", "문제없어요"],
        ["what time is it?", "现在几点？", "¿qué hora es?", "quelle heure est-il ?", "wie spät ist es?", "今何時ですか？", "지금 몇 시예요?"],
        ["i need a doctor", "我需要医生", "necesito un médico", "j'ai besoin d'un médecin", "ich brauche einen arzt", "医者が必要です", "의사가 필요해요"],
        ["call the police", "请报警", "llama a la policía", "appelez la police", "rufen sie die polizei", "警察を呼んでください", "경찰을 불러 주세요"],
        ["where is the hotel?", "酒店在哪里？", "¿dónde está el hotel?", "où est l'hôtel ?", "wo ist das hotel?", "ホテルはどこですか？", "호텔이 어디예요?"],
        ["i would like to check in", "我想办理入住", "quisiera registrarme", "je voudrais m'enregistrer", "ich möchte einchecken", "チェックインしたいです", "체크인하고 싶어요"],
        ["the bill, please", "请结账", "la cuenta, por favor", "l'addition, s'il vous plaît", "die rechnung, bitte", "お会計をお願いします", "계산해 주세요"],
        ["do you speak english?", "你会说英语吗？", "¿hablas inglés?", "parlez-vous anglais ?", "sprichst du englisch?", "英語を話せますか？", "영어 할 줄 아세요?"],
        ["i am learning chinese", "我正在学习中文", "estoy aprendiendo chino", "j'apprends le chinois", "ich lerne chinesisch", "中国語を勉強しています", "중국어를 배우고 있어요"],
        ["this is my first time here", "这是我第一次来这里", "es mi primera vez aquí", "c'est ma première fois ici", "ich bin zum ersten mal hier", "ここに来るのは初めてです", "여기 처음 왔어요"],
        ["could you take a photo for me?", "可以帮我拍张照片吗？", "¿podrías tomarme una foto?", "pourriez-vous me prendre en photo ?", "könntest du ein foto von mir machen?", "写真を撮ってもらえますか？", "사진 좀 찍어 주시겠어요?"],
        ["where can i buy a ticket?", "我在哪里可以买票？", "¿dónde puedo comprar un billete?", "où puis-je acheter un billet ?", "wo kann ich eine fahrkarte kaufen?", "切符はどこで買えますか？", "어디서 표를 살 수 있어요?"],
        ["is there wi-fi here?", "这里有无线网络吗？", "¿hay wifi aquí?", "y a-t-il du wi-fi ici ?", "gibt es hier wlan?", "ここにwi-fiはありますか？", "여기 와이파이 있어요?"],
        ["i am not feeling well", "我不太舒服", "no me siento bien", "je ne me sens pas bien", "mir geht es nicht gut", "気分が良くありません", "몸이 안 좋아요"]
    ]
}

// MARK: - 转写（音译）

enum TransliterationService {
    private static let nonLatinCodes: Set<String> = [
        "zh", "zh-Hant", "ja", "ko", "ru", "ar", "hi", "bn", "th", "uk", "el", "he", "fa", "ur"
    ]

    static func transliterate(_ text: String, language: AppLanguage) -> String? {
        guard nonLatinCodes.contains(language.code) else { return nil }
        let mutable = NSMutableString(string: text)
        let transformed = CFStringTransform(mutable as CFMutableString, nil, "Any-Latin; Latin-ASCII" as CFString, false)
        guard transformed else { return nil }
        let value = (mutable as String).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}

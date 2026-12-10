import Foundation

/// 本地语境信息服务。
/// 真实的 AI 语境服务需要自备端点与凭据；未配置时根据本地词典生成可读的语境参考，
/// 并在界面展示「AI 生成内容可能不准确」的免责声明。
@MainActor
final class ContextInfoService {
    static let shared = ContextInfoService()

    private init() {}

    func makeContext(
        sourceText: String,
        output: TranslationOutput,
        sourceLanguage: AppLanguage,
        targetLanguage: AppLanguage
    ) async -> [ContextInfoItem] {
        // 模拟语境请求耗时
        try? await Task.sleep(nanoseconds: 420_000_000)

        var items: [ContextInfoItem] = []
        let targetText = output.text

        // 1. 含义（单句以内）
        let meaning = makeMeaning(targetText: targetText, targetLanguage: targetLanguage)
        items.append(ContextInfoItem(
            category: "含义",
            section: "含义",
            rows: [[meaning, "", ""]]
        ))

        // 2. 词典：取源文中的关键词
        let dictionaryRows = makeDictionaryRows(sourceText: sourceText, sourceLanguage: sourceLanguage, targetLanguage: targetLanguage)
        if !dictionaryRows.isEmpty {
            items.append(ContextInfoItem(category: "词典", section: "词典", rows: dictionaryRows))
        }

        // 3. 同义词 / 反义词（各 3 条）
        let synonymRows = makeSynonymRows(text: targetText, targetLanguage: targetLanguage)
        if !synonymRows.isEmpty {
            items.append(ContextInfoItem(category: "同义词", section: "同义词 / 反义词", rows: synonymRows))
        }

        // 4. 例句：严格三行
        let exampleRows = makeExampleRows(targetLanguage: targetLanguage)
        items.append(ContextInfoItem(category: "例句", section: "例句", rows: exampleRows))

        // 5. 语气：固定五行，顺序固定
        let toneRows = makeToneRows(text: targetText)
        items.append(ContextInfoItem(category: "语气", section: "语气", rows: toneRows))

        return items
    }

    private func makeMeaning(targetText: String, targetLanguage: AppLanguage) -> String {
        if targetLanguage.code == "zh" || targetLanguage.code == "zh-Hant" {
            return "这是在日常交流中表达「\(targetText)」含义的一句话。"
        }
        return "这是在日常交流中表达「\(targetText)」的常用说法。"
    }

    private func makeDictionaryRows(sourceText: String, sourceLanguage: AppLanguage, targetLanguage: AppLanguage) -> [[String]] {
        var rows: [[String]] = []
        let tokens = LocalTranslationService.latinTokens(sourceText)
        let dictionary: [String: String]
        if sourceLanguage.code == "en" {
            dictionary = LocalTranslationService.enToZh
        } else if sourceLanguage.code == "zh" || sourceLanguage.code == "zh-Hant" {
            dictionary = LocalTranslationService.zhToEn
        } else {
            dictionary = LocalTranslationService.reverseDictionary(for: sourceLanguage.code) ?? [:]
        }

        let unique = Array(Set(tokens)).prefix(4)
        for token in unique {
            guard let meaning = dictionary[token], meaning != token else { continue }
            let type = token.count <= 2 ? "虚词" : (token.hasSuffix("ly") ? "副词" : "名词 / 常用词")
            rows.append([token, type, meaning])
            if rows.count >= 3 { break }
        }
        if rows.isEmpty {
            rows.append([sourceText.prefix(20).description, "短语", targetLanguage.name + "释义"])
        }
        return rows
    }

    private func makeSynonymRows(text: String, targetLanguage: AppLanguage) -> [[String]] {
        let synonyms: [String: [String]]
        switch targetLanguage.code {
        case "zh", "zh-Hant":
            synonyms = [
                "你好": ["您好", "嗨", "早上好"],
                "谢谢": ["多谢", "感谢", "非常感谢"],
                "再见": ["拜拜", "回头见", "告辞"],
                "没关系": ["没事", "不要紧", "不客气"],
                "好的": ["可以", "没问题", "行"]
            ]
        default:
            synonyms = [
                "hello": ["hi", "hey", "greetings"],
                "thank you": ["thanks", "many thanks", "much appreciated"],
                "goodbye": ["bye", "see you", "farewell"],
                "yes": ["sure", "of course", "certainly"],
                "no": ["nope", "not really", "negative"]
            ]
        }
        let key = text.lowercased()
        let words = synonyms[key] ?? synonyms.first(where: { key.contains($0.key) })?.value ?? []
        guard !words.isEmpty else { return [] }
        var rows = words.prefix(3).map { [$0, "近义词", ""] }
        if rows.count < 3 {
            rows.append([text, "近义词", ""])
        }
        return rows
    }

    private func makeExampleRows(targetLanguage: AppLanguage) -> [[String]] {
        switch targetLanguage.code {
        case "zh", "zh-Hant":
            return [
                ["你好，很高兴认识你。", "Nice to meet you.", ""],
                ["请问，最近的地铁站怎么走？", "Excuse me, how do I get to the nearest subway station?", ""],
                ["谢谢你今天的帮助。", "Thank you for your help today.", ""]
            ]
        default:
            return [
                ["Hello, nice to meet you.", "你好，很高兴认识你。", ""],
                ["Excuse me, how do I get to the nearest station?", "请问，最近的车站怎么走？", ""],
                ["Thank you for your help today.", "谢谢你今天的帮助。", ""]
            ]
        }
    }

    private func makeToneRows(text: String) -> [[String]] {
        [
            ["友好 Friendly", text, "自然、亲切"],
            ["专业 Professional", text, "正式、简洁"],
            ["幽默 Funny", text, "轻松、幽默"],
            ["俏皮 Flirty", text, "俏皮、热情"],
            ["简洁 Simplified", text, "更短、更直接"]
        ]
    }
}

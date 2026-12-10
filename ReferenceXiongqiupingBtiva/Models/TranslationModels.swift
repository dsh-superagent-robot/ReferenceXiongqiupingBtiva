import Foundation
import SwiftUI

// MARK: - 数据模型

enum TranslationSource: String, Codable, CaseIterable {
    case text
    case camera
    case voice
    case conversation
    case news

    var displayName: String {
        switch self {
        case .text: return "文本"
        case .camera: return "相机"
        case .voice: return "语音"
        case .conversation: return "对话"
        case .news: return "新闻"
        }
    }

    var icon: String {
        switch self {
        case .text: return "text.alignleft"
        case .camera: return "camera.fill"
        case .voice: return "mic.fill"
        case .conversation: return "bubble.left.and.bubble.right.fill"
        case .news: return "newspaper.fill"
        }
    }
}

struct ContextInfoItem: Codable, Identifiable, Hashable {
    var id: String = UUID().uuidString
    var category: String
    var section: String
    var rows: [[String]]
}

struct TranslationRecord: Identifiable, Codable, Hashable {
    var id: String = UUID().uuidString
    var sourceText: String
    var targetText: String
    var sourceLanguageCode: String
    var targetLanguageCode: String
    var sourceLanguageName: String
    var targetLanguageName: String
    var transliteration: String?
    var meaning: String?
    var contextItems: [ContextInfoItem]
    var source: TranslationSource
    var provider: String
    var dateCreate: Date
    var dateUpdate: Date
    var isFavorite: Bool
    var isSync: Bool
    var groupSessionId: String?

    var languagePairTitle: String {
        "\(sourceLanguageName) - \(targetLanguageName)"
    }

    init(
        sourceText: String,
        targetText: String,
        sourceLanguageCode: String,
        targetLanguageCode: String,
        sourceLanguageName: String,
        targetLanguageName: String,
        transliteration: String? = nil,
        meaning: String? = nil,
        contextItems: [ContextInfoItem] = [],
        source: TranslationSource = .text,
        provider: String = "本地词典",
        isFavorite: Bool = false,
        groupSessionId: String? = nil
    ) {
        self.sourceText = sourceText
        self.targetText = targetText
        self.sourceLanguageCode = sourceLanguageCode
        self.targetLanguageCode = targetLanguageCode
        self.sourceLanguageName = sourceLanguageName
        self.targetLanguageName = targetLanguageName
        self.transliteration = transliteration
        self.meaning = meaning
        self.contextItems = contextItems
        self.source = source
        self.provider = provider
        self.dateCreate = Date()
        self.dateUpdate = Date()
        self.isFavorite = isFavorite
        self.isSync = false
        self.groupSessionId = groupSessionId
    }
}

// MARK: - 本地存储

@MainActor
final class TranslationStore: ObservableObject {
    static let shared = TranslationStore()

    @Published private(set) var records: [TranslationRecord] = []

    private let fileURL: URL
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let folder = support.appendingPathComponent("LiveTranslation", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.fileURL = folder.appendingPathComponent("translations.json")
        }
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
        if ProcessInfo.processInfo.arguments.contains("-resetTranslations") {
            try? FileManager.default.removeItem(at: self.fileURL)
        }
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? decoder.decode([TranslationRecord].self, from: data) else {
            records = []
            return
        }
        records = decoded.sorted { $0.dateCreate > $1.dateCreate }
    }

    private func persist() {
        guard let data = try? encoder.encode(records) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    var sortedRecords: [TranslationRecord] {
        records.sorted { $0.dateCreate > $1.dateCreate }
    }

    var favorites: [TranslationRecord] {
        sortedRecords.filter(\.isFavorite)
    }

    var recent: [TranslationRecord] {
        Array(sortedRecords.prefix(5))
    }

    func record(id: String) -> TranslationRecord? {
        records.first(where: { $0.id == id })
    }

    @discardableResult
    func add(_ record: TranslationRecord) -> TranslationRecord {
        records.insert(record, at: 0)
        persist()
        return record
    }

    func update(_ record: TranslationRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else {
            records.insert(record, at: 0)
            persist()
            return
        }
        var updated = record
        updated.dateUpdate = Date()
        records[index] = updated
        records.sort { $0.dateCreate > $1.dateCreate }
        persist()
    }

    func toggleFavorite(_ id: String) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].isFavorite.toggle()
        records[index].dateUpdate = Date()
        persist()
    }

    func delete(ids: Set<String>) {
        records.removeAll { ids.contains($0.id) }
        persist()
    }

    func delete(_ id: String) {
        records.removeAll { $0.id == id }
        persist()
    }

    func clearAll() {
        records.removeAll()
        persist()
    }

    func search(_ query: String, favoritesOnly: Bool) -> [TranslationRecord] {
        let base = favoritesOnly ? favorites : sortedRecords
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        return base.filter {
            $0.sourceText.localizedCaseInsensitiveContains(trimmed)
                || $0.targetText.localizedCaseInsensitiveContains(trimmed)
                || $0.sourceLanguageName.localizedCaseInsensitiveContains(trimmed)
                || $0.targetLanguageName.localizedCaseInsensitiveContains(trimmed)
        }
    }

    func records(in languages: [String]) -> [TranslationRecord] {
        guard !languages.isEmpty else { return sortedRecords }
        return sortedRecords.filter {
            languages.contains($0.sourceLanguageCode) || languages.contains($0.targetLanguageCode)
        }
    }

    // 仅用于验证/演示的种子数据；真实使用不会调用
    func seedDemoDataIfNeeded() {
        guard records.isEmpty else { return }
        let samples: [(String, String, String, String, String, String)] = [
            ("Hello, how are you?", "你好，你好吗？", "en", "zh", "英语", "简体中文"),
            ("Where is the nearest subway station?", "最近的地铁站在哪里？", "en", "zh", "英语", "简体中文"),
            ("Thank you for your help.", "感谢你的帮助。", "en", "zh", "英语", "简体中文"),
            ("这是一份使用实时翻译整理的旅行笔记。", "This is a travel note organized with Live Translation.", "zh", "en", "简体中文", "英语")
        ]
        for sample in samples {
            var record = TranslationRecord(
                sourceText: sample.0,
                targetText: sample.1,
                sourceLanguageCode: sample.2,
                targetLanguageCode: sample.3,
                sourceLanguageName: sample.4,
                targetLanguageName: sample.5,
                source: .text
            )
            record.isFavorite = sample.0.hasPrefix("Hello")
            records.append(record)
        }
        persist()
    }
}

// MARK: - PDF 导出结构

struct PDFTranslationPair {
    let languagePairTitle: String
    let pdfTranslations: [String]
    let sourceText: [String]
    let targetText: [String]
}

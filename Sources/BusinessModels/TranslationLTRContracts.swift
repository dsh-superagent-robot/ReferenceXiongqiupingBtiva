// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

enum TranslationLTRModel: String, CaseIterable, Codable, Identifiable, Sendable {
    case volcanoLTR = "volcano"
    case deepseekLTR = "deepseek1"
    case doubaoLTR = "doubao"

    var id: String { rawValue }

    var modelLTRTitle: String {
        switch self {
        case .volcanoLTR: return "火山引擎"
        case .deepseekLTR: return "DeepSeek"
        case .doubaoLTR: return "豆包"
        }
    }

    var modelLTRSummary: String {
        switch self {
        case .volcanoLTR: return "默认在线引擎，稳定快速"
        case .deepseekLTR: return "中文理解出色，适合长句"
        case .doubaoLTR: return "表达自然，适合日常文本"
        }
    }

    var modelLTRSymbol: String {
        switch self {
        case .volcanoLTR: return "bolt.fill"
        case .deepseekLTR: return "sparkle"
        case .doubaoLTR: return "bubble.left.and.bubble.right.fill"
        }
    }

    var modelLTRIsPremium: Bool {
        switch self {
        case .volcanoLTR: return false
        case .deepseekLTR, .doubaoLTR: return true
        }
    }

    static var defaultLTRModel: TranslationLTRModel { .volcanoLTR }
}

struct TranslationLTRRequest: Sendable {
    let requestLTRText: String
    let requestLTRSourceCode: String
    let requestLTRTargetCode: String
    let requestLTRModel: TranslationLTRModel
    let requestLTRPreferOffline: Bool
    let requestLTRTextSource: String
}

struct ContextualInfoLTRRow: Identifiable, Equatable, Sendable {
    let id: UUID
    let rowLTRColumns: [String]

    init(columnsLTRValue: [String]) {
        self.id = UUID()
        self.rowLTRColumns = columnsLTRValue
    }
}

enum ContextualInfoLTRCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case meaningLTR
    case dictionaryLTR
    case synonymsLTR
    case examplesLTR
    case toneLTR

    var id: String { rawValue }

    var categoryLTRTitle: String {
        switch self {
        case .meaningLTR: return "含义"
        case .dictionaryLTR: return "词典"
        case .synonymsLTR: return "同义词 / 反义词"
        case .examplesLTR: return "例句"
        case .toneLTR: return "语气"
        }
    }

    var categoryLTRSymbol: String {
        switch self {
        case .meaningLTR: return "text.book.closed"
        case .dictionaryLTR: return "character.book.closed"
        case .synonymsLTR: return "arrow.left.arrow.right"
        case .examplesLTR: return "quote.bubble"
        case .toneLTR: return "face.smiling"
        }
    }

    var categoryLTRPromptKey: String {
        switch self {
        case .meaningLTR: return "meaning"
        case .dictionaryLTR: return "dictionary"
        case .synonymsLTR: return "synonyms"
        case .examplesLTR: return "examples"
        case .toneLTR: return "tone"
        }
    }
}

struct ContextualInfoLTRItem: Identifiable, Equatable, Sendable {
    let id: UUID
    let itemLTRCategory: ContextualInfoLTRCategory
    let itemLTRRows: [ContextualInfoLTRRow]
    let itemLTRError: String?

    init(categoryLTRValue: ContextualInfoLTRCategory, rowsLTRValue: [ContextualInfoLTRRow], errorLTRValue: String? = nil) {
        self.id = UUID()
        self.itemLTRCategory = categoryLTRValue
        self.itemLTRRows = rowsLTRValue
        self.itemLTRError = errorLTRValue
    }
}

struct TranslationLTRResult: Equatable, Sendable {
    var resultLTRTranslatedText: String
    var resultLTRDetectedSourceCode: String
    var resultLTRTransliteration: String
    var resultLTRMeaning: String
    var resultLTRContexts: [ContextualInfoLTRItem]
    var resultLTRUsedOffline: Bool
    var resultLTRModel: TranslationLTRModel
}

enum WritingLTROption: String, CaseIterable, Codable, Identifiable, Sendable {
    case keepOriginalLTR
    case fixGrammarLTR
    case friendlyLTR
    case professionalLTR
    case funnyLTR
    case flirtyLTR
    case simplifiedLTR
    case conciseLTR
    case extendedLTR

    var id: String { rawValue }

    var optionLTRTitle: String {
        switch self {
        case .keepOriginalLTR: return "保持原文"
        case .fixGrammarLTR: return "修正语法"
        case .friendlyLTR: return "友好"
        case .professionalLTR: return "专业"
        case .funnyLTR: return "幽默"
        case .flirtyLTR: return "浪漫"
        case .simplifiedLTR: return "简化"
        case .conciseLTR: return "简洁"
        case .extendedLTR: return "扩展"
        }
    }

    var optionLTRGroup: String {
        switch self {
        case .keepOriginalLTR, .fixGrammarLTR: return "语法"
        case .friendlyLTR, .professionalLTR, .funnyLTR, .flirtyLTR: return "语气"
        case .simplifiedLTR, .conciseLTR, .extendedLTR: return "长度"
        }
    }

    var optionLTRInstruction: String {
        switch self {
        case .keepOriginalLTR: return "保持原文语气与长度不变，仅确保拼写与语法正确"
        case .fixGrammarLTR: return "修正拼写与语法错误，不改变原意"
        case .friendlyLTR: return "使用友好、亲切的语气改写"
        case .professionalLTR: return "使用专业、正式的语气改写"
        case .funnyLTR: return "使用幽默、轻松的语气改写"
        case .flirtyLTR: return "使用浪漫、俏皮的语气改写"
        case .simplifiedLTR: return "改用更简单、易懂的表达"
        case .conciseLTR: return "压缩篇幅，使表达更简洁"
        case .extendedLTR: return "适当扩展内容，使表达更丰富完整"
        }
    }
}

enum ChatLTRRole: String, Codable, Sendable {
    case userLTR
    case assistantLTR
    case systemLTR
}

enum ChatLTRMessageState: String, Codable, Sendable {
    case loadingLTR
    case messageLTR
    case errorLTR
}

struct ChatLTRMessage: Identifiable, Equatable, Sendable {
    let id: UUID
    let messageLTRRole: ChatLTRRole
    var messageLTRContent: String
    var messageLTRReasoning: String
    var messageLTRState: ChatLTRMessageState
    var messageLTRError: String?
    var messageLTRIsLiked: Bool?
    var messageLTRCreatedAt: Date

    init(
        idLTRValue: UUID = UUID(),
        roleLTRValue: ChatLTRRole,
        contentLTRValue: String,
        reasoningLTRValue: String = "",
        stateLTRValue: ChatLTRMessageState = .messageLTR,
        errorLTRValue: String? = nil,
        likedLTRValue: Bool? = nil
    ) {
        self.id = idLTRValue
        self.messageLTRRole = roleLTRValue
        self.messageLTRContent = contentLTRValue
        self.messageLTRReasoning = reasoningLTRValue
        self.messageLTRState = stateLTRValue
        self.messageLTRError = errorLTRValue
        self.messageLTRIsLiked = likedLTRValue
        self.messageLTRCreatedAt = Date()
    }
}

struct ChatLTRDelta: Sendable {
    let deltaLTRContent: String
    let deltaLTRReasoning: String
}

struct ChatLTRPayloadMessage: Codable, Sendable {
    let role: String
    let content: String
}

enum QuotaLTRFeature: String, CaseIterable, Sendable {
    case aiTranslateLTR
    case contextualLTR
    case writingLTR
    case chatLTR
    case arLTR

    var quotaLTRDailyLimit: Int {
        switch self {
        case .aiTranslateLTR: return 3
        case .contextualLTR: return 3
        case .writingLTR: return 5
        case .chatLTR: return 10
        case .arLTR: return 5
        }
    }

    var quotaLTRTitle: String {
        switch self {
        case .aiTranslateLTR: return "AI 译文"
        case .contextualLTR: return "语境信息"
        case .writingLTR: return "写作工具"
        case .chatLTR: return "AI 对话"
        case .arLTR: return "实时翻译"
        }
    }
}

struct CameraBlockLTR: Equatable, Sendable {
    let blockLTRSourceText: String
    let blockLTRTranslatedText: String
    let blockLTRPoints: [CGPoint]
    let blockLTRLineCount: Int
}

struct CameraTranslationLTRResult: Sendable {
    let cameraLTRSourceText: String
    let cameraLTRTranslatedText: String
    let cameraLTRDetectedSourceCode: String
    let cameraLTRPasteImageBase64: String
    let cameraLTRBlocks: [CameraBlockLTR]
    let cameraLTRImagePixelSize: CGSize
}

enum OfflineModelLTRStatus: Equatable, Sendable {
    case downloadedLTR
    case downloadingLTR(Double)
    case notDownloadedLTR
    case unsupportedLTR

    var offlineLTRTitle: String {
        switch self {
        case .downloadedLTR: return "已下载"
        case .downloadingLTR(let progressLTR): return "下载中 \(Int(progressLTR * 100))%"
        case .notDownloadedLTR: return "下载"
        case .unsupportedLTR: return "不支持离线"
        }
    }
}

// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor AIServiceLTR {
    private let configLTRClient: AIConfigLTRClient
    private let sessionLTRValue: URLSession

    init(configLTRClient: AIConfigLTRClient = AIConfigLTRClient()) {
        self.configLTRClient = configLTRClient
        let configurationLTRValue = URLSessionConfiguration.default
        configurationLTRValue.timeoutIntervalForRequest = 90
        configurationLTRValue.timeoutIntervalForResource = 180
        self.sessionLTRValue = URLSession(configuration: configurationLTRValue)
    }

    func streamChatLTR(
        messagesLTRValue: [ChatLTRPayloadMessage],
        deepThinkingLTR: Bool,
        onDeltaLTR: @Sendable (ChatLTRDelta) async -> Void
    ) async throws -> String {
        let configLTRValue = try await configLTRClient.loadConfigLTR()
        var answerLTRValue = ""
        var finishReasonLTR: String?
        var terminatedLTR = false

        do {
            let resultLTRValue = try await streamOnceLTR(
                configLTRValue: configLTRValue,
                messagesLTRValue: messagesLTRValue,
                deepThinkingLTR: deepThinkingLTR,
                onDeltaLTR: onDeltaLTR
            )
            answerLTRValue = resultLTRValue.content
            finishReasonLTR = resultLTRValue.finishReason
            terminatedLTR = resultLTRValue.terminated
        } catch {
            if let appError = error as? AppLTRError, case .serverLTRFailure = appError {
                throw error
            }
            throw error
        }

        if answerLTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && finishReasonLTR == "length" {
            let retryLTRValue = try await streamOnceLTR(
                configLTRValue: configLTRValue,
                messagesLTRValue: messagesLTRValue,
                deepThinkingLTR: deepThinkingLTR,
                maxTokensLTR: 16384,
                onDeltaLTR: onDeltaLTR
            )
            answerLTRValue = retryLTRValue.content
            finishReasonLTR = retryLTRValue.finishReason
            terminatedLTR = retryLTRValue.terminated
        }

        guard !answerLTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppLTRError.emptyLTRTranslation
        }
        guard terminatedLTR else {
            throw AppLTRError.parseLTRFailure
        }
        return answerLTRValue
    }

    private func streamOnceLTR(
        configLTRValue: AIConfigLTRValue,
        messagesLTRValue: [ChatLTRPayloadMessage],
        deepThinkingLTR: Bool,
        maxTokensLTR: Int = 8192,
        onDeltaLTR: @Sendable (ChatLTRDelta) async -> Void
    ) async throws -> (content: String, finishReason: String?, terminated: Bool) {
        guard let urlLTRValue = URL(string: configLTRValue.providerLTRURL) else {
            throw AppLTRError.serverLTRFailure
        }
        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 120
        requestLTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTRValue.setValue("Bearer \(configLTRValue.apiKeyLTR)", forHTTPHeaderField: "Authorization")
        var bodyLTRValue: [String: Any] = [
            "model": configLTRValue.modelLTR,
            "stream": true,
            "messages": messagesLTRValue.map { ["role": $0.role, "content": $0.content] },
            "max_tokens": maxTokensLTR
        ]
        bodyLTRValue["enable_thinking"] = deepThinkingLTR
        requestLTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyLTRValue)

        let bytesLTRValue: URLSession.AsyncBytes
        let responseLTRValue: URLResponse
        do {
            (bytesLTRValue, responseLTRValue) = try await sessionLTRValue.bytes(for: requestLTRValue)
        } catch let errorLTRValue as URLError {
            throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
        } catch {
            throw AppLTRError.networkLTRUnavailable
        }
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse else {
            throw AppLTRError.serverLTRFailure
        }
        guard (200..<300).contains(httpLTRValue.statusCode) else {
            throw AppLTRError.serverLTRFailure
        }

        var contentLTRValue = ""
        var finishReasonLTR: String?
        var terminatedLTR = false
        var lineBufferLTR = Data()
        var dataLinesLTR: [String] = []

        do {
            for try await byteLTRValue in bytesLTRValue {
                if byteLTRValue == 0x0A {
                    let lineLTRValue = String(decoding: lineBufferLTR, as: UTF8.self)
                    lineBufferLTR.removeAll(keepingCapacity: true)
                    let trimmedLineLTR = lineLTRValue.trimmingCharacters(in: CharacterSet(charactersIn: "\r"))
                    if trimmedLineLTR.isEmpty {
                        if !dataLinesLTR.isEmpty {
                            let payloadLTR = dataLinesLTR.joined(separator: "\n")
                            dataLinesLTR.removeAll(keepingCapacity: true)
                            if let parsedLTR = decodeSSELTR(payloadLTR) {
                                if parsedLTR.isDoneLTR {
                                    terminatedLTR = true
                                } else {
                                    if let finishLTR = parsedLTR.finishReasonLTR { finishReasonLTR = finishLTR }
                                    contentLTRValue += parsedLTR.contentLTR
                                    if !parsedLTR.contentLTR.isEmpty || !parsedLTR.reasoningLTR.isEmpty {
                                        await onDeltaLTR(ChatLTRDelta(deltaLTRContent: parsedLTR.contentLTR, deltaLTRReasoning: parsedLTR.reasoningLTR))
                                    }
                                }
                            }
                        }
                    } else if trimmedLineLTR.hasPrefix(":") {
                        continue
                    } else if trimmedLineLTR.hasPrefix("data:") {
                        let payloadLTR = String(trimmedLineLTR.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                        if payloadLTR == "[DONE]" {
                            if !dataLinesLTR.isEmpty {
                                let joinedLTR = dataLinesLTR.joined(separator: "\n")
                                dataLinesLTR.removeAll(keepingCapacity: true)
                                if let parsedLTR = decodeSSELTR(joinedLTR) {
                                    contentLTRValue += parsedLTR.contentLTR
                                    if let finishLTR = parsedLTR.finishReasonLTR { finishReasonLTR = finishLTR }
                                    if !parsedLTR.contentLTR.isEmpty || !parsedLTR.reasoningLTR.isEmpty {
                                        await onDeltaLTR(ChatLTRDelta(deltaLTRContent: parsedLTR.contentLTR, deltaLTRReasoning: parsedLTR.reasoningLTR))
                                    }
                                }
                            }
                            terminatedLTR = true
                        } else if payloadLTR.hasPrefix("{") && payloadLTR.hasSuffix("}") {
                            if let parsedLTR = decodeSSELTR(payloadLTR) {
                                if parsedLTR.isDoneLTR {
                                    terminatedLTR = true
                                } else {
                                    if let finishLTR = parsedLTR.finishReasonLTR { finishReasonLTR = finishLTR }
                                    contentLTRValue += parsedLTR.contentLTR
                                    if !parsedLTR.contentLTR.isEmpty || !parsedLTR.reasoningLTR.isEmpty {
                                        await onDeltaLTR(ChatLTRDelta(deltaLTRContent: parsedLTR.contentLTR, deltaLTRReasoning: parsedLTR.reasoningLTR))
                                    }
                                }
                            }
                        } else {
                            dataLinesLTR.append(payloadLTR)
                        }
                    }
                } else {
                    lineBufferLTR.append(byteLTRValue)
                }
                if terminatedLTR { break }
            }
            if !terminatedLTR {
                if !lineBufferLTR.isEmpty {
                    let lineLTRValue = String(decoding: lineBufferLTR, as: UTF8.self)
                    if lineLTRValue.hasPrefix("data:") {
                        let payloadLTR = String(lineLTRValue.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                        if !payloadLTR.isEmpty, let parsedLTR = decodeSSELTR(payloadLTR), !parsedLTR.isDoneLTR {
                            if let finishLTR = parsedLTR.finishReasonLTR { finishReasonLTR = finishLTR }
                            contentLTRValue += parsedLTR.contentLTR
                            if !parsedLTR.contentLTR.isEmpty || !parsedLTR.reasoningLTR.isEmpty {
                                await onDeltaLTR(ChatLTRDelta(deltaLTRContent: parsedLTR.contentLTR, deltaLTRReasoning: parsedLTR.reasoningLTR))
                            }
                        }
                    }
                }
                if !dataLinesLTR.isEmpty && !terminatedLTR {
                    let joinedLTR = dataLinesLTR.joined(separator: "\n")
                    if let parsedLTR = decodeSSELTR(joinedLTR) {
                        if let finishLTR = parsedLTR.finishReasonLTR { finishReasonLTR = finishLTR }
                        contentLTRValue += parsedLTR.contentLTR
                        if !parsedLTR.contentLTR.isEmpty || !parsedLTR.reasoningLTR.isEmpty {
                            await onDeltaLTR(ChatLTRDelta(deltaLTRContent: parsedLTR.contentLTR, deltaLTRReasoning: parsedLTR.reasoningLTR))
                        }
                    }
                }
            }
        } catch let errorLTRValue as URLError {
            if contentLTRValue.isEmpty {
                throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
            }
        } catch {
            if contentLTRValue.isEmpty { throw AppLTRError.parseLTRFailure }
        }
        return (contentLTRValue, finishReasonLTR, terminatedLTR)
    }

    func completeLTR(
        systemLTRValue: String,
        userLTRValue: String,
        maxTokensLTR: Int = 4096
    ) async throws -> String {
        let configLTRValue = try await configLTRClient.loadConfigLTR()
        let resultLTRValue = try await completeOnceLTR(
            configLTRValue: configLTRValue,
            systemLTRValue: systemLTRValue,
            userLTRValue: userLTRValue,
            maxTokensLTR: maxTokensLTR
        )
        if resultLTRValue.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           resultLTRValue.finishReason == "length" {
            let retryLTRValue = try await completeOnceLTR(
                configLTRValue: configLTRValue,
                systemLTRValue: systemLTRValue,
                userLTRValue: userLTRValue,
                maxTokensLTR: min(maxTokensLTR * 2, 16384)
            )
            guard !retryLTRValue.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw AppLTRError.emptyLTRTranslation
            }
            return retryLTRValue.content.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard !resultLTRValue.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppLTRError.emptyLTRTranslation
        }
        return resultLTRValue.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func completeOnceLTR(
        configLTRValue: AIConfigLTRValue,
        systemLTRValue: String,
        userLTRValue: String,
        maxTokensLTR: Int
    ) async throws -> (content: String, finishReason: String?) {
        guard let urlLTRValue = URL(string: configLTRValue.providerLTRURL) else {
            throw AppLTRError.serverLTRFailure
        }
        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 90
        requestLTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTRValue.setValue("Bearer \(configLTRValue.apiKeyLTR)", forHTTPHeaderField: "Authorization")
        let bodyLTRValue: [String: Any] = [
            "model": configLTRValue.modelLTR,
            "stream": false,
            "max_tokens": maxTokensLTR,
            "messages": [
                ["role": "system", "content": systemLTRValue],
                ["role": "user", "content": userLTRValue]
            ]
        ]
        requestLTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyLTRValue)
        let dataLTRValue: Data
        let responseLTRValue: URLResponse
        do {
            (dataLTRValue, responseLTRValue) = try await sessionLTRValue.data(for: requestLTRValue)
        } catch let errorLTRValue as URLError {
            throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
        } catch {
            throw AppLTRError.networkLTRUnavailable
        }
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse,
              (200..<300).contains(httpLTRValue.statusCode) else {
            throw AppLTRError.serverLTRFailure
        }
        let responseObjectLTR: ChatCompletionLTR
        do {
            responseObjectLTR = try JSONDecoder().decode(ChatCompletionLTR.self, from: dataLTRValue)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard let choiceLTRValue = responseObjectLTR.choices.first else {
            throw AppLTRError.parseLTRFailure
        }
        return (choiceLTRValue.message.content ?? "", choiceLTRValue.finishReason)
    }

    func transliterateLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        let latinLTR = LanguageLTRCatalog.isLatinScriptLTR(targetLTRCode)
        let sourceNameLTR = LanguageLTRCatalog.nameLTR(sourceLTRCode)
        let targetNameLTR = LanguageLTRCatalog.nameLTR(targetLTRCode)
        let pronunciationRuleLTR = latinLTR
            ? "用英文字母写出目标语言译文在\(targetNameLTR)中的读音，不要使用国际音标。"
            : "用\(sourceNameLTR)的字符写出目标语言译文在\(targetNameLTR)中的读音。"
        let systemLTRValue = """
        你是一名专业的语言学习助手。请只输出一行音译结果，不要解释、不要引号、不要前后缀。
        \(pronunciationRuleLTR)
        """
        let userLTRValue = """
        源语言：\(sourceNameLTR)
        目标语言：\(targetNameLTR)
        源文：\(sourceLTRText)
        译文：\(translatedLTRText)
        """
        let resultLTRValue = try await completeLTR(systemLTRValue: systemLTRValue, userLTRValue: userLTRValue, maxTokensLTR: 2048)
        return resultLTRValue.replacingOccurrences(of: "\"", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func alternativeLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        let systemLTRValue = """
        你是翻译助手。请基于上下文给出一条新的译文，作为现有译文的替代方案。
        只输出译文本身，不要解释、不要引号、不要编号。
        必须严格使用目标语言，不得输出英文解释。
        """
        let userLTRValue = """
        源语言：\(LanguageLTRCatalog.nameLTR(sourceLTRCode))
        目标语言：\(LanguageLTRCatalog.nameLTR(targetLTRCode))
        原文：\(sourceLTRText)
        当前译文：\(translatedLTRText)
        """
        return try await completeLTR(systemLTRValue: systemLTRValue, userLTRValue: userLTRValue, maxTokensLTR: 2048)
    }

    func contextualInfoLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String,
        categoriesLTR: [ContextualInfoLTRCategory]
    ) async -> [ContextualInfoLTRItem] {
        let sourceNameLTR = LanguageLTRCatalog.nameLTR(sourceLTRCode)
        let targetNameLTR = LanguageLTRCatalog.nameLTR(targetLTRCode)
        return await withTaskGroup(of: ContextualInfoLTRItem.self) { groupLTR in
            for categoryLTR in categoriesLTR {
                groupLTR.addTask {
                    do {
                        let rowsLTRValue = try await self.fetchContextRowsLTR(
                            categoryLTR: categoryLTR,
                            sourceLTRText: sourceLTRText,
                            translatedLTRText: translatedLTRText,
                            sourceNameLTR: sourceNameLTR,
                            targetNameLTR: targetNameLTR
                        )
                        return ContextualInfoLTRItem(categoryLTRValue: categoryLTR, rowsLTRValue: rowsLTRValue)
                    } catch {
                        return ContextualInfoLTRItem(
                            categoryLTRValue: categoryLTR,
                            rowsLTRValue: [],
                            errorLTRValue: (error as? LocalizedError)?.errorDescription ?? "语境信息加载失败"
                        )
                    }
                }
            }
            var itemsLTRValue: [ContextualInfoLTRItem] = []
            for await itemLTRValue in groupLTR {
                itemsLTRValue.append(itemLTRValue)
            }
            return categoriesLTR.compactMap { categoryLTR in
                itemsLTRValue.first { $0.itemLTRCategory == categoryLTR }
            }
        }
    }

    private func fetchContextRowsLTR(
        categoryLTR: ContextualInfoLTRCategory,
        sourceLTRText: String,
        translatedLTRText: String,
        sourceNameLTR: String,
        targetNameLTR: String
    ) async throws -> [ContextualInfoLTRRow] {
        let rulesLTR: String
        switch categoryLTR {
        case .meaningLTR:
            rulesLTR = "只输出一行含义解释，必须控制在 1 句话以内，使用\(targetNameLTR)。"
        case .dictionaryLTR:
            rulesLTR = """
            输出词典信息，每行格式为「Section|内容」。Section 只能是 Noun、Verb、Origin、Etymology。
            需要给出完整同形异义词、目标语同义词、复数、动词、词源与词源学等 6 类信息，可分多行。
            """
        case .synonymsLTR:
            rulesLTR = """
            输出两行，第一行以 Synonyms| 开头，给出 3 个目标语同义词；第二行以 Antonyms| 开头，给出 3 个目标语反义词。
            词语之间用英文逗号分隔，不要编号。
            """
        case .examplesLTR:
            rulesLTR = """
            输出严格 CSV，最多 3 行，每行两列：原文,译文。不要表头、不要编号、不要解释。
            """
        case .toneLTR:
            rulesLTR = """
            输出固定 5 行，每行格式为「Option: description」。
            Option 顺序必须严格为 Friendly,Professional,Funny,Flirty,Simplified，逗号之间不得有空格。
            description 使用\(targetNameLTR)。
            """
        }
        let systemLTRValue = """
        你是专业词典与语境分析助手。请严格按照格式输出，不要输出 Markdown 代码块、不要解释。
        目标语言固定为\(targetNameLTR)。源语言为\(sourceNameLTR)。
        \(rulesLTR)
        """
        let userLTRValue = "原文：\(sourceLTRText)\n译文：\(translatedLTRText)"
        let contentLTRValue = try await completeLTR(systemLTRValue: systemLTRValue, userLTRValue: userLTRValue, maxTokensLTR: 4096)
        return parseContextRowsLTR(categoryLTR: categoryLTR, contentLTRValue: contentLTRValue)
    }

    private func parseContextRowsLTR(categoryLTR: ContextualInfoLTRCategory, contentLTRValue: String) -> [ContextualInfoLTRRow] {
        let linesLTRValue = contentLTRValue
            .replacingOccurrences(of: "```", with: "")
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        switch categoryLTR {
        case .meaningLTR:
            return linesLTRValue.prefix(1).map { ContextualInfoLTRRow(columnsLTRValue: ["含义", $0]) }
        case .dictionaryLTR:
            return linesLTRValue.prefix(8).map { lineLTRValue in
                let partsLTRValue = lineLTRValue.components(separatedBy: "|")
                if partsLTRValue.count >= 2 {
                    return ContextualInfoLTRRow(columnsLTRValue: [partsLTRValue[0], partsLTRValue.dropFirst().joined(separator: "|")])
                }
                return ContextualInfoLTRRow(columnsLTRValue: ["词典", lineLTRValue])
            }
        case .synonymsLTR:
            return linesLTRValue.prefix(2).map { lineLTRValue in
                let partsLTRValue = lineLTRValue.components(separatedBy: "|")
                if partsLTRValue.count >= 2 {
                    return ContextualInfoLTRRow(columnsLTRValue: [partsLTRValue[0], partsLTRValue.dropFirst().joined(separator: "|")])
                }
                return ContextualInfoLTRRow(columnsLTRValue: ["同义词", lineLTRValue])
            }
        case .examplesLTR:
            return linesLTRValue.prefix(3).map { lineLTRValue in
                let partsLTRValue = lineLTRValue.components(separatedBy: ",")
                if partsLTRValue.count >= 2 {
                    return ContextualInfoLTRRow(columnsLTRValue: [partsLTRValue[0], partsLTRValue.dropFirst().joined(separator: ",")])
                }
                return ContextualInfoLTRRow(columnsLTRValue: ["例句", lineLTRValue])
            }
        case .toneLTR:
            return linesLTRValue.prefix(5).map { lineLTRValue in
                let partsLTRValue = lineLTRValue.components(separatedBy: ":")
                if partsLTRValue.count >= 2 {
                    return ContextualInfoLTRRow(columnsLTRValue: [partsLTRValue[0], partsLTRValue.dropFirst().joined(separator: ":")])
                }
                return ContextualInfoLTRRow(columnsLTRValue: ["语气", lineLTRValue])
            }
        }
    }

    func suggestionsLTR(preferredLTRCode: String) async throws -> [String] {
        let targetNameLTR = LanguageLTRCatalog.nameLTR(preferredLTRCode)
        let systemLTRValue = """
        你是一个翻译应用的建议词生成器。请生成 5 条不重复的短语，每条不超过 5 个词，只使用\(targetNameLTR)。
        短语之间用竖线 | 分隔，只输出一行，不要编号、不要解释。
        """
        let contentLTRValue = try await completeLTR(
            systemLTRValue: systemLTRValue,
            userLTRValue: "请生成适合初次使用翻译应用时点击尝试的短语。",
            maxTokensLTR: 2048
        )
        let suggestionsLTRValue = contentLTRValue
            .replacingOccurrences(of: "\n", with: "|")
            .components(separatedBy: "|")
            .map { rawLTRValue in
                rawLTRValue
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "^[0-9]+[.、)]\\s*", with: "", options: .regularExpression)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "-•* "))
            }
            .filter { !$0.isEmpty && $0.components(separatedBy: .whitespaces).count <= 5 }
        var uniqueLTRValue: [String] = []
        for suggestionLTRValue in suggestionsLTRValue where !uniqueLTRValue.contains(suggestionLTRValue) {
            uniqueLTRValue.append(suggestionLTRValue)
        }
        guard uniqueLTRValue.count == 5 else {
            throw AppLTRError.parseLTRFailure
        }
        return uniqueLTRValue
    }

    func writingLTR(
        inputLTRText: String,
        optionLTRValue: WritingLTROption,
        previousLTRText: String?
    ) async throws -> String {
        let wordsLTRValue = inputLTRText.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        guard wordsLTRValue.count >= 2 else {
            throw AppLTRError.invalidLTRInput
        }
        let systemLTRValue = """
        你是写作助手。请严格使用用户输入所使用的语言输出，不要翻译成英文，不要加引号，不要解释。
        如果语气与长度都未改变，不得改动内容。语法选项为“修正语法”时修正拼写与语法。
        输出全新变体，不得重复上一次结果中的相同词句。
        """
        var userLTRValue = """
        修改要求：\(optionLTRValue.optionLTRInstruction)
        原文：\(inputLTRText)
        """
        if let previousLTRText, !previousLTRText.isEmpty {
            userLTRValue += "\n上一次结果（不要重复）：\(previousLTRText)"
        }
        let resultLTRValue = try await completeLTR(systemLTRValue: systemLTRValue, userLTRValue: userLTRValue, maxTokensLTR: 4096)
        return resultLTRValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"“”"))
    }

    func followUpsLTR(forLTRText: String) async -> [String] {
        var poolLTRValue = [
            "能再举一个例子吗？",
            "请用更简单的说法解释。",
            "这句话在正式场合怎么说？",
            "帮我总结成三点。",
            "还有哪些相近的表达？",
            "请给出一个日常对话示例。",
            "这个说法有礼貌吗？",
            "请把回答翻译成中文。"
        ]
        if let firstLTRValue = poolLTRValue.randomElement(),
           let indexLTRValue = poolLTRValue.firstIndex(of: firstLTRValue) {
            poolLTRValue.remove(at: indexLTRValue)
            poolLTRValue.insert(firstLTRValue, at: 0)
        }
        return Array(poolLTRValue.prefix(3))
    }
}

private struct SSEPayloadLTR {
    let contentLTR: String
    let reasoningLTR: String
    let finishReasonLTR: String?
    let isDoneLTR: Bool
}

private func decodeSSELTR(_ payloadLTRValue: String) -> SSEPayloadLTR? {
    let trimmedLTR = payloadLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmedLTR.isEmpty else { return nil }
    if trimmedLTR == "[DONE]" {
        return SSEPayloadLTR(contentLTR: "", reasoningLTR: "", finishReasonLTR: nil, isDoneLTR: true)
    }
    guard let dataLTR = trimmedLTR.data(using: .utf8),
          let chunkLTR = try? JSONDecoder().decode(ChatSSEChunkLTR.self, from: dataLTR),
          let choiceLTR = chunkLTR.choices.first else {
        return nil
    }
    return SSEPayloadLTR(
        contentLTR: choiceLTR.delta.content ?? "",
        reasoningLTR: choiceLTR.delta.reasoningContent ?? "",
        finishReasonLTR: choiceLTR.finishReason,
        isDoneLTR: false
    )
}

private struct ChatSSEChunkLTR: Decodable {
    let choices: [ChatSSEChoiceLTR]
}

private struct ChatSSEChoiceLTR: Decodable {
    let delta: ChatSSEDeltaLTR
    let finishReason: String?

    private enum CodingKeys: String, CodingKey {
        case delta
        case finishReason = "finish_reason"
    }
}

private struct ChatSSEDeltaLTR: Decodable {
    let content: String?
    let reasoningContent: String?

    private enum CodingKeys: String, CodingKey {
        case content
        case reasoningContent = "reasoning_content"
    }
}

private struct ChatCompletionLTR: Decodable {
    let choices: [ChatCompletionChoiceLTR]
}

private struct ChatCompletionChoiceLTR: Decodable {
    let message: ChatCompletionMessageLTR
    let finishReason: String?

    private enum CodingKeys: String, CodingKey {
        case message
        case finishReason = "finish_reason"
    }
}

private struct ChatCompletionMessageLTR: Decodable {
    let content: String?
}

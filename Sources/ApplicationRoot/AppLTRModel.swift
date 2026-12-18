// Architecture: MicrokernelModules
// Layer: Application

import Foundation

@MainActor
final class AppLTRModel: ObservableObject {
    let dataLTRRepository: any TranslationsLTRRepository
    let translationsFeatureLTR: TranslationsLTRFeature
    let chatFeatureLTR: ChatLTRFeature
    let cameraFeatureLTR: CameraLTRFeature
    let voiceFeatureLTR: VoiceLTRFeature
    let offlineFeatureLTR: OfflineLTRFeature
    let networkMonitorLTR: NetworkLTRMonitor
    let kernelLTR: ModuleLTRKernel

    @Published var recentRecordsLTR: [TranslationsLTRRecord] = []
    @Published var bootErrorLTR: String?
    @Published var isLoadingRecentLTR = false

    init() {
        let storageLTRValue = FileLTRStorage(fileLTRURL: FileLTRStorage.defaultLTRFileURL())
        let translationsLTRValue = TranslationsLTRFeature(dataLTRRepository: storageLTRValue)
        let chatLTRValue = ChatLTRFeature()
        let cameraLTRValue = CameraLTRFeature()
        let voiceLTRValue = VoiceLTRFeature()
        let offlineLTRValue = OfflineLTRFeature()
        let monitorLTRValue = NetworkLTRMonitor()

        var kernelLTRValue = ModuleLTRKernel()
        var bootErrorLTRValue: String?
        do {
            try kernelLTRValue.registerLTRValue(
                FeatureLTRModule(recordLTRID: translationsLTRValue.featureLTRIdentifier, activeLTRFeature: translationsLTRValue)
            )
            try kernelLTRValue.registerLTRValue(
                FeatureLTRModule(recordLTRID: chatLTRValue.featureLTRIdentifier, activeLTRFeature: chatLTRValue)
            )
            try kernelLTRValue.registerLTRValue(
                FeatureLTRModule(recordLTRID: cameraLTRValue.featureLTRIdentifier, activeLTRFeature: cameraLTRValue)
            )
            try kernelLTRValue.registerLTRValue(
                FeatureLTRModule(recordLTRID: voiceLTRValue.featureLTRIdentifier, activeLTRFeature: voiceLTRValue)
            )
            try kernelLTRValue.registerLTRValue(
                FeatureLTRModule(recordLTRID: offlineLTRValue.featureLTRIdentifier, activeLTRFeature: offlineLTRValue)
            )
        } catch {
            bootErrorLTRValue = "功能模块装配失败：\(error.localizedDescription)"
        }

        self.dataLTRRepository = storageLTRValue
        self.translationsFeatureLTR = translationsLTRValue
        self.chatFeatureLTR = chatLTRValue
        self.cameraFeatureLTR = cameraLTRValue
        self.voiceFeatureLTR = voiceLTRValue
        self.offlineFeatureLTR = offlineLTRValue
        self.networkMonitorLTR = monitorLTRValue
        self.kernelLTR = kernelLTRValue
        self.bootErrorLTR = bootErrorLTRValue
    }

    var modulesLTR: [FeatureLTRAPI] {
        kernelLTR.orderedModuleIDsLTR.compactMap { kernelLTR.modulesLTRValue[$0]?.activeLTRFeature }
    }

    func reloadRecentLTR() async {
        guard !isLoadingRecentLTR else { return }
        isLoadingRecentLTR = true
        defer { isLoadingRecentLTR = false }
        do {
            let snapshotLTRValue = try await translationsFeatureLTR.loadLTROverview()
            recentRecordsLTR = Array(EditLTRRules.sortedLTROverview(snapshotLTRValue).prefix(5))
        } catch {
            recentRecordsLTR = []
        }
    }

    func saveLTRRecord(_ recordLTRValue: TranslationsLTRRecord) async throws -> TranslationsLTRSnapshot {
        let snapshotLTRValue = try await translationsFeatureLTR.applyLTRChange(.saveLTRRecord(recordLTRValue))
        recentRecordsLTR = Array(EditLTRRules.sortedLTROverview(snapshotLTRValue).prefix(5))
        return snapshotLTRValue
    }

    func deleteLTRRecord(_ idLTRValue: UUID) async throws -> TranslationsLTRSnapshot {
        let snapshotLTRValue = try await translationsFeatureLTR.applyLTRChange(.deleteLTRRecord(idLTRValue))
        recentRecordsLTR = Array(EditLTRRules.sortedLTROverview(snapshotLTRValue).prefix(5))
        return snapshotLTRValue
    }

    func toggleFavoriteLTR(_ idLTRValue: UUID) async throws -> TranslationsLTRSnapshot {
        let snapshotLTRValue = try await translationsFeatureLTR.applyLTRChange(.toggleLTRFavorite(idLTRValue))
        recentRecordsLTR = Array(EditLTRRules.sortedLTROverview(snapshotLTRValue).prefix(5))
        return snapshotLTRValue
    }

    func clearHistoryLTR() async throws {
        let snapshotLTRValue = try await translationsFeatureLTR.loadLTROverview()
        let favoritesLTRValue = snapshotLTRValue.snapshotLTRRecords.filter(\.recordLTRIsFavorite)
        var clearedLTRValue = TranslationsLTRSnapshot(
            snapshotLTRRevision: snapshotLTRValue.snapshotLTRRevision,
            snapshotLTRRecords: favoritesLTRValue
        )
        clearedLTRValue.snapshotLTRRevision = snapshotLTRValue.snapshotLTRRevision
        _ = try await dataLTRRepository.commitLTRChange(
            clearedLTRValue,
            expectedLTRRevision: snapshotLTRValue.snapshotLTRRevision
        )
        recentRecordsLTR = Array(EditLTRRules.sortedLTROverview(clearedLTRValue).prefix(5))
    }
}

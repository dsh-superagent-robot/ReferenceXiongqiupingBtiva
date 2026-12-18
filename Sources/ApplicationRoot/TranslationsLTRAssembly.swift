// Architecture: MicrokernelModules
// Layer: Application

import Foundation

enum TranslationsLTRAssembly {
    static func makeLTRFeature(fileLTRURL: URL = FileLTRStorage.defaultLTRFileURL()) throws -> any TranslationsLTRAPI {
        try makeLTRFeature(dataLTRRepository: FileLTRStorage(fileLTRURL: fileLTRURL))
    }

    static func makeLTRFeature(dataLTRRepository: any TranslationsLTRRepository) throws -> any TranslationsLTRAPI {
        try makeLTRKernel(dataLTRRepository: dataLTRRepository)
            .resolveLTRModule("translations") as? TranslationsLTRAPI
            ?? TranslationsLTRFeature(dataLTRRepository: dataLTRRepository)
    }

    static func makeLTRKernel(dataLTRRepository: any TranslationsLTRRepository) throws -> ModuleLTRKernel {
        var kernelLTRValue = ModuleLTRKernel()
        let translationsLTRValue = TranslationsLTRFeature(dataLTRRepository: dataLTRRepository)
        try kernelLTRValue.registerLTRValue(
            FeatureLTRModule(recordLTRID: translationsLTRValue.featureLTRIdentifier, activeLTRFeature: translationsLTRValue)
        )
        return kernelLTRValue
    }
}

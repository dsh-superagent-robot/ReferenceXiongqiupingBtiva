// Architecture: MicrokernelModules
// Layer: Application

import Foundation

struct ModuleLTRKernel: Sendable {
    private(set) var modulesLTRValue: [String: FeatureLTRModule] = [:]

    mutating func registerLTRValue(_ moduleLTRValue: FeatureLTRModule) throws {
        guard modulesLTRValue[moduleLTRValue.recordLTRID] == nil else {
            throw AppLTRError.duplicateLTRID
        }
        modulesLTRValue[moduleLTRValue.recordLTRID] = moduleLTRValue
    }

    func resolveLTRModule(_ recordLTRID: String) throws -> any FeatureLTRAPI {
        guard let moduleLTRValue = modulesLTRValue[recordLTRID] else {
            throw AppLTRError.notLTRFound
        }
        return moduleLTRValue.activeLTRFeature
    }

    var orderedModuleIDsLTR: [String] {
        modulesLTRValue.keys.sorted()
    }
}

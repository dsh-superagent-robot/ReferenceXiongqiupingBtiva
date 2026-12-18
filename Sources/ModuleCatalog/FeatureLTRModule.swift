// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

struct FeatureLTRModule: Sendable {
    let recordLTRID: String
    let activeLTRFeature: any FeatureLTRAPI
}

// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import AudioToolbox

enum SoundLTR {
    static func playSuccessLTR() {
        guard UserDefaults.standard.object(forKey: "soundEffects") as? Bool ?? true else { return }
        AudioServicesPlaySystemSound(1104)
    }

    static func playTapLTR() {
        guard UserDefaults.standard.object(forKey: "soundEffects") as? Bool ?? true else { return }
        AudioServicesPlaySystemSound(1105)
    }
}

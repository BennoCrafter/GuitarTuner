import Foundation
import ObservableDefaults

/// Everything the user picks, saved in UserDefaults. Property names are the keys the old `@AppStorage`
/// properties used, so existing installs keep their values.
@ObservableDefaults(defaultIsolationIsMainActor: true)
final class Settings {
    var style = DisplayStyle.preferred
    var theme = Theme.system
    var tuning = Tuning.standard
    var a4 = 440.0
    var haptics = true
    var tolerance = 5
    var naming = NoteNaming.preferred
    var showOctave = true
    var onboarded = false
    var inputGain = 1.0
    /// See `RatingPrompt`.
    var ratingPromptDueDate = 0.0
}

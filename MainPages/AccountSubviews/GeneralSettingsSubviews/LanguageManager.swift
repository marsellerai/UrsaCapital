import Foundation

/// A singleton class that manages the application's language settings.
/// Provides functionality to get the current language and set a new language.
class LanguageManager {
    
    /// The shared singleton instance of `LanguageManager`.
    static let shared = LanguageManager()
    
    /// Retrieves the current language of the application.
    /// - Returns: A `String` representing the current language code (e.g., "en" for English).
    /// If a custom language is set in `UserDefaults`, that language is returned.
    /// Otherwise, it returns the first preferred language from `Locale.preferredLanguages`,
    /// or "en" (English) as a default if no preferred languages are found.
    func currentLanguage() -> String {
        if let language = UserDefaults.standard.string(forKey: "appLanguage") {
            return language
        } else {
            return Locale.preferredLanguages.first ?? "en"
        }
    }
    
    /// Sets the application's language to the specified language code.
    /// Updates the `UserDefaults` with the new language and posts a notification to
    /// inform observers that the language has changed.
    /// - Parameter language: A `String` representing the language code to set (e.g., "en" for English, "fr" for French).
    func setLanguage(to language: String) {
        // Store the selected language in UserDefaults
        UserDefaults.standard.set(language, forKey: "appLanguage")
        
        // Update the AppleLanguages array in UserDefaults with the selected language
        UserDefaults.standard.set([language], forKey: "AppleLanguages")
        
        // Post a notification to notify the application that the language has changed
        NotificationCenter.default.post(name: NSNotification.Name("LanguageChanged"), object: nil)
    }
}

import Foundation

struct Lesson: Identifiable, Codable, Equatable {
    let id: String
    
    let title: String
    
    let identifier: String?
    
    let isAdvanced: Bool
    
    init(title: String, identifier: String? = nil, isAdvanced: Bool = false) {
        self.id = UUID().uuidString
        self.title = title
        self.isAdvanced = isAdvanced
        self.identifier = identifier
    }
}

struct LessonSection: Identifiable, Codable, Equatable {
    var id = UUID()
    
    let title: String
    
    let lessons: [Lesson]
}

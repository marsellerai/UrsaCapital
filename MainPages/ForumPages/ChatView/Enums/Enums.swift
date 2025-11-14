import Foundation
import PhotosUI

enum ChatError: Error {
    case networkFailure(String)
    case databaseError(String)
    case invalidData(String)
    case deallocated
    
    var localizedDescription: String {
        switch self {
        case .networkFailure(let message): return "Network error: \(message)"
        case .databaseError(let message): return "Database error: \(message)"
        case .invalidData(let message): return "Invalid data: \(message)"
        case .deallocated: return "Object was deallocated" 
        }
    }
}

enum Section: Hashable {
    case main(Date)
    var date: Date { if case .main(let d) = self { return d } else { return Date() } }
}

enum PickedMedia {
    case image(thumbnail: UIImage, provider: NSItemProvider, assetId: String, attachmentId: String)
    case video(thumbnail: UIImage, provider: NSItemProvider, assetId: String, attachmentId: String)
    
    var provider: NSItemProvider {
        switch self {
        case .image(_, let p, _, _), .video(_, let p, _, _): return p
        }
    }
    
    var assetId: String {
        switch self {
        case .image(_, _, let id, _), .video(_, _, let id, _): return id
        }
    }
    
    var attachmentId: String {
        switch self {
        case .image(_, _, _, let id), .video(_, _, _, let id): return id
        }
    }
    
    var thumbnail: UIImage {
        switch self {
        case .image(let t, _, _, _), .video(let t, _, _, _): return t
        }
    }
}

enum LayoutMode {
    case noMedia
    case singleMedia
    case carousel
    case stack
}

enum MediaType: String, Codable {
    case image = "image"
    case video = "video"
}

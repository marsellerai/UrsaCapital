import UIKit
import FirebaseStorage
import CoreData

protocol MessageCellDelegate: AnyObject {
    
}

protocol MediaViewerDelegate: AnyObject {
    func mediaViewer(_ viewer: MediaViewerController,
                     didUpdate items: [PickedMedia])
}

import UIKit
import Firebase
import FirebaseAuth
import FirebaseStorage
import FirebaseFirestoreSwift

extension BaseChatViewController {
    // UITextFieldDelegate
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendButtonTapped()
        return false
    }
    
    @objc func sendButtonTapped() {
            print("Кнопка отправить нажата")
            
            // Очищаем поле ввода и UI
            textView.text = ""
            removeMediaPreview()
            resetMessageInput()
            adjustTextViewHeight()
            updateSendButtonVisibility(animated: true)
            view.layoutIfNeeded()
        }

    @MainActor
    func resetMessageInput() {
        updateTextFieldConstraints(animated: true)
    }
}

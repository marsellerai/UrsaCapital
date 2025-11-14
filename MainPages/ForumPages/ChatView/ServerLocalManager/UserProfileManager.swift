import Firebase
import CoreData

class UserProfileManager {
    static let shared = UserProfileManager()
    let context: NSManagedObjectContext
    private var userListeners: [String: ListenerRegistration] = [:]
    var activeListeners = Set<String>()
    
    private init() {
        if !Thread.isMainThread {
            fatalError("UserProfileManager should be initialized on the main thread")
        }
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("Unable to access AppDelegate")
        }
        self.context = appDelegate.persistentContainer.viewContext
    }

    func saveContext() {
        guard self.context.hasChanges else { return }
        do {
            try self.context.save()
            print("Context saved")
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
    
    deinit {
        removeAllUserProfileListeners()
    }
    
    //MARK: - User listener
    func listenForUserProfileChanges(uid: String) {
        guard !activeListeners.contains(uid) else { return }
            activeListeners.insert(uid)
            
            let db = Firestore.firestore()
            let listener = db.collection("users").document(uid).addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("Failed to listen for user profile changes: \(error.localizedDescription)")
                    return
                }
                
                guard let data = snapshot?.data() else {
                    print("No user data found")
                    return
                }
                
                let name = data["name"] as? String ?? ""
                let lastName = data["lastName"] as? String ?? ""
                let email = data["email"] as? String ?? ""
                let userStatus = data["userStatus"] as? String ?? ""
                let userType = data["userType"] as? String ?? ""
                
                self.saveUserProfile(uid: uid, name: name, lastName: lastName, email: email, userStatus: userStatus, userType: userType)
            }
            userListeners[uid] = listener
        }
    
    func removeUserProfileListener(uid: String) {
        if let listener = userListeners[uid] {
            listener.remove()
            userListeners.removeValue(forKey: uid)
            activeListeners.remove(uid)
        }
    }

    func removeAllUserProfileListeners() {
        userListeners.forEach { $0.value.remove() }
        userListeners.removeAll()
        activeListeners.removeAll()
    }
    
    //MARK: - User saving
    func saveUserProfile(uid: String, name: String, lastName: String, email: String, userStatus: String, userType: String) {
        DispatchQueue.main.async {
            let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "uid == %@", uid)

            do {
                let users = try self.context.fetch(fetchRequest)
                let user = users.first ?? User(context: self.context)
                
                let hasChanged = user.name != name || user.lastName != lastName || user.email != email || user.userStatus != userStatus || user.userType != userType
                
                if hasChanged {
                    user.uid = uid
                    user.name = name
                    user.lastName = lastName
                    user.email = email
                    user.userStatus = userStatus
                    user.userType = userType

                    self.saveContext()
                }
                
            } catch let error as NSError {
                print("Failed to save user profile: \(error), \(error.userInfo)")
            }
        }
    }
    
    //MARK: - User fetch
    func fetchUserType(uid: String, completion: @escaping (String?) -> Void) {
        Firestore.firestore().collection("users").document(uid).getDocument { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print("Failed to fetch user type: \(error?.localizedDescription ?? "No error")")
                completion(nil)
                return
            }
            
            let userType = data["userType"] as? String
            completion(userType)
        }
    }
    
    func fetchUserProfileFromCore(uid: String) -> User? {
        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "uid == %@", uid)

        do {
            return try context.fetch(fetchRequest).first
        } catch {
            print("Failed to fetch user profile: \(error.localizedDescription)")
            return nil
        }
    }
    
    func fetchUserProfile(uid: String, completion: @escaping (User?, Error?) -> Void) {
        // Check Core Data cache first
        if let cachedUser = self.fetchUserProfileFromCore(uid: uid) {
            completion(cachedUser, nil)
            return
        }
        
        // Fetch from Firestore
        Firestore.firestore().collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else {
                completion(nil, ChatError.databaseError("UserProfileManager deallocated"))
                return
            }
            if let error = error {
                print("Failed to fetch user profile from Firestore: \(error.localizedDescription)")
                completion(nil, error)
                return
            }
            
            guard let data = snapshot?.data() else {
                print("Document does not exist or no data found.")
                completion(nil, ChatError.invalidData("No user data found"))
                return
            }
            
            let name = data["name"] as? String ?? ""
            let lastName = data["lastName"] as? String ?? ""
            let email = data["email"] as? String ?? ""
            let userStatus = data["userStatus"] as? String ?? ""
            let userType = data["userType"] as? String ?? ""
            
            // Save to Core Data cache
            self.saveUserProfile(uid: uid, name: name, lastName: lastName, email: email, userStatus: userStatus, userType: userType)
            
            // Return the user profile
            completion(self.fetchUserProfileFromCore(uid: uid), nil)
        }
    }

    func fetchSpecialistId(completion: @escaping (String?) -> Void) {
        Firestore.firestore().collection("users").whereField("userType", isEqualTo: "specialist").getDocuments { snapshot, error in
            guard let documents = snapshot?.documents, error == nil else {
                print("Failed to fetch specialist ID: \(error?.localizedDescription ?? "No error")")
                completion(nil)
                return
            }
            
            let specialistId = documents.first?.documentID
            completion(specialistId)
        }
    }
    
    // MARK: - Real-time profile synchronization handler
    func synchronizeUserProfile(uid: String, completion: @escaping (Error?) -> Void) {
        Firestore.firestore().collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else {
                completion(ChatError.databaseError("UserProfileManager deallocated"))
                return
            }
            
            if let error = error {
                print("Failed to fetch user profile from Firestore: \(error.localizedDescription)")
                completion(error)
                return
            }
            
            guard let data = snapshot?.data() else {
                print("Failed to fetch user profile from Firestore: No data found")
                completion(ChatError.invalidData("No user data found"))
                return
            }
            
            let name = data["name"] as? String ?? ""
            let lastName = data["lastName"] as? String ?? ""
            let email = data["email"] as? String ?? ""
            let userStatus = data["userStatus"] as? String ?? ""
            let userType = data["userType"] as? String ?? ""
            
            // Update Core Data
            self.saveUserProfile(uid: uid, name: name, lastName: lastName, email: email, userStatus: userStatus, userType: userType)
            
            completion(nil)
        }
    }
    
    //MARK: - User delete
    func deleteUserProfile(uid: String, completion: @escaping (Error?) -> Void) {
        // Delete from Core Data
        DispatchQueue.main.async {
            let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "uid == %@", uid)
            
            do {
                let users = try self.context.fetch(fetchRequest)
                if let user = users.first {
                    self.context.delete(user)
                    self.saveContext()
                } else {
                    print("User not found in Core Data")
                }
            } catch {
                print("Failed to delete user from Core Data: \(error.localizedDescription)")
            }
        }

        // Delete from Firestore
        let db = Firestore.firestore()
        db.collection("users").document(uid).delete { error in
            if let error = error {
                print("Failed to delete user from Firestore: \(error.localizedDescription)")
            }
            completion(error)
        }
    }
    
    //MARK: - User update
    func updateUserProfile(uid: String, firstName: String?, lastName: String?, email: String?, completion: @escaping (Error?) -> Void) {
        // Update in Core Data
        DispatchQueue.main.async {
            let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "uid == %@", uid)
            
            do {
                let users = try self.context.fetch(fetchRequest)
                if let user = users.first {
                    if let firstName = firstName {
                        user.name = firstName
                    }
                    if let lastName = lastName {
                        user.lastName = lastName
                    }
                    if let email = email {
                        user.email = email
                    }
                    self.saveContext()
                } else {
                    print("User not found in Core Data")
                }
            } catch {
                print("Failed to update user in Core Data: \(error.localizedDescription)")
            }
        }

        // Update in Firestore
        let db = Firestore.firestore()
        var userData: [String: Any] = [:]
        if let firstName = firstName {
            userData["name"] = firstName
        }
        if let lastName = lastName {
            userData["lastName"] = lastName
        }
        if let email = email {
            userData["email"] = email
        }
        db.collection("users").document(uid).updateData(userData) { error in
            if let error = error {
                print("Failed to update user in Firestore: \(error.localizedDescription)")
            }
            completion(error)
        }
    }
    
    //MARK: - User signOut
    @MainActor func signOutAndEndSession(alertTitle: String? = nil, alertMessage: String? = nil) {
        let auth = Auth.auth()
        do {
            try auth.signOut()
            
            for scene in UIApplication.shared.connectedScenes {
                if let sceneDelegate = scene.delegate as? SceneDelegate {
                    sceneDelegate.checkAuthenticationStatus(alertTitle: alertTitle, alertMessage: alertMessage)
                    break
                }
            }
        } catch {
            print("Failed to sign out: \(error.localizedDescription)")
        }
    }
}

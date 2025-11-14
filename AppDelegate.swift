//
//  AppDelegate.swift
//  UrsaCapital
//
//  Created by Еркебулан Рай on 7/19/24.
//

import UIKit
import CoreData
import Firebase

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        FirebaseApp.configure()
        
        let settings = FirestoreSettings()
            settings.cacheSettings = MemoryCacheSettings() // or PersistentCacheSettings() for disk
            Firestore.firestore().settings = settings
        UINavigationBar.appearance().barTintColor = .systemRed

        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
    }

    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "UrsaCapital")
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                print("CoreData load error: \(error.localizedDescription)")
            }
        }
        return container
    }()


    // MARK: - Core Data Saving support

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                print("CoreData save error: \(nserror.localizedDescription)")
            }
        }
    }
}


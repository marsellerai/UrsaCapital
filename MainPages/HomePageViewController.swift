import UIKit

final class HomePageViewController: UITabBarController, UITabBarControllerDelegate {
    
    private enum Tab: Int, CaseIterable {
        case home = 0
        case lessons = 1
        case forum = 2
        case account = 3
        
        var iconName: String {
            switch self {
            case .home: return "house"
            case .lessons: return "book"
            case .forum: return "bubble.left.and.bubble.right"
            case .account: return "person"
            }
        }
        
        var selectedIconName: String {
            switch self {
            case .home: return "house.fill"
            case .lessons: return "book.fill"
            case .forum: return "bubble.left.and.bubble.right.fill"
            case .account: return "person.fill"
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        setupTabs()
    }
    
    private func setupTabs() {
        tabBarMinimizeBehavior = .onScrollDown
        // Root controllers
        let main = MainPageViewController()
        let lessons = LessonsViewController()
        let forum = ForumViewController()
        let account = AccountViewController()
        
        // Embed in navigation controllers
        let mainNav = UINavigationController(rootViewController: main)
        let lessonsNav = UINavigationController(rootViewController: lessons)
        let forumNav = UINavigationController(rootViewController: forum)
        let accountNav = UINavigationController(rootViewController: account)
        
        // Configure regular tab bar items (без текста)
        mainNav.tabBarItem = UITabBarItem(
            title: nil,
            image: UIImage(systemName: Tab.home.iconName),
            selectedImage: UIImage(systemName: Tab.home.selectedIconName)
        )
        mainNav.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
        
        lessonsNav.tabBarItem = UITabBarItem(
            title: nil,
            image: UIImage(systemName: Tab.lessons.iconName),
            selectedImage: UIImage(systemName: Tab.lessons.selectedIconName)
        )
        lessonsNav.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
        
        forumNav.tabBarItem = UITabBarItem(
            title: nil,
            image: UIImage(systemName: Tab.forum.iconName),
            selectedImage: UIImage(systemName: Tab.forum.selectedIconName)
        )
        forumNav.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
        
        // iOS 26: Account как отдельная плавающая кнопка
        // Используем .search system item для автоматического отделения от остальных табов
        accountNav.tabBarItem = UITabBarItem(
            tabBarSystemItem: .search,
            tag: Tab.account.rawValue
        )
        // Переопределяем иконку для account (сохраняя поведение .search) и убираем текст
        accountNav.tabBarItem.image = UIImage(systemName: Tab.account.iconName)
        accountNav.tabBarItem.selectedImage = UIImage(systemName: Tab.account.selectedIconName)
        accountNav.tabBarItem.title = nil
        accountNav.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
        
        viewControllers = [mainNav, lessonsNav, forumNav, accountNav]
        selectedIndex = Tab.home.rawValue
    }
}

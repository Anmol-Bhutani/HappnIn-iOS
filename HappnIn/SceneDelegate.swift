//
//  SceneDelegate.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit
import Supabase

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        self.window = window
        
        // Force light mode - ignore system dark mode settings
        if #available(iOS 13.0, *) {
            window.overrideUserInterfaceStyle = .light
        }

        // Show a launch placeholder while we check the session
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let initialVC = storyboard.instantiateInitialViewController() {
            window.rootViewController = initialVC
        }
        window.makeKeyAndVisible()

        // Check Supabase session asynchronously
        Task {
            await checkSessionAndNavigate()
        }
    }

    // MARK: - Session Check

    private func checkSessionAndNavigate() async {
        do {
            // Attempt to restore a valid session from disk.
            // This throws if no session exists or it couldn't be refreshed.
            let session = try await SupabaseManager.shared.client.auth.session

            // Valid session found — get role and navigate directly to home
            let role = UserDefaults.standard.string(forKey: "userRole") ?? session.user.userMetadata["role"]?.stringValue ?? "user"

            await MainActor.run {
                navigateToHome(role: role)
            }
        } catch {
            // No valid session — stay on the initial (Role Selection) screen
            print("ℹ️ No active session: \(error.localizedDescription)")
        }
    }

    func navigateToHome(role: String) {
        guard let window else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        let destinationID = (role == "organiser") ? "OrganiserHome-01-ID" : "UserHome-01-ID"
        guard let homeVC = storyboard.instantiateViewController(withIdentifier: destinationID) as? UIViewController else { return }

        let nav = UINavigationController(rootViewController: homeVC)
        nav.setNavigationBarHidden(true, animated: false)

        UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
            window.rootViewController = nav
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}


//
//  RoleSelectionViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit

class RoleSelectionViewController: UIViewController {

    @IBOutlet weak var userButton: UIButton!
    @IBOutlet weak var organiserButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func userButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        // User selected User role
        UserDefaults.standard.set("user", forKey: "selectedRole")
        navigateToSignUp(with: "user")
    }
    
    @IBAction func organiserButtonTapped(_ sender: UIButton) {
        sender.preventDoubleTap()
        // User selected Organiser role
        UserDefaults.standard.set("organiser", forKey: "selectedRole")
        navigateToSignUp(with: "organiser")
    }
    
    private func navigateToSignUp(with role: String) {
        let signUpVC = SignUpViewController()
        signUpVC.selectedRole = role
        signUpVC.modalPresentationStyle = .fullScreen
        navigationController?.pushViewController(signUpVC, animated: true)
    }
}

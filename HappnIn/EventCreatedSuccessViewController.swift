//
//  EventCreatedSuccessViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 10/12/25.
//

import UIKit

class EventCreatedSuccessViewController: UIViewController {
    
    // Store the created event details
    var eventName: String?
    var eventDate: Date?
    var eventLocation: String?
    var ticketPrice: Double?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
    }
    
    // MARK: - Actions
    @IBAction func continueButtonTapped(_ sender: UIButton) {
        // Navigate back to Organiser Home screen
        navigateToOrganiserHome()
    }
    
    private func navigateToOrganiserHome() {
        // Find the tab bar controller and navigate to organiser home
        if let navigationController = self.navigationController {
            // Pop to root view controller (Organiser Home)
            navigationController.popToRootViewController(animated: true)
        } else {
            // If not in navigation controller, dismiss modally
            dismiss(animated: true, completion: nil)
        }
    }
}

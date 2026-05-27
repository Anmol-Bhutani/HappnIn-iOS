//
//  BookingSuccessViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 10/12/25.
//

import UIKit

class BookingSuccessViewController: UIViewController {
    
    // Store the booked event details
    var eventName: String?
    var numberOfTickets: Int?
    var ticketType: String?
    var totalAmount: Double?
    var eventDate: Date?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
    }
    
    // MARK: - Actions
    @IBAction func viewTicketButtonTapped(_ sender: UIButton) {
        // Navigate to Booked Events screen to view ticket
        navigateToBookedEvents()
    }
    
    private func navigateToBookedEvents() {
        // Find the tab bar controller in the navigation stack
        if let navigationController = self.navigationController {
            // Pop to root and switch to Booked Events tab
            navigationController.popToRootViewController(animated: false)
            
            // Find the tab bar controller
            if let tabBarController = navigationController.tabBarController {
                // Switch to the Booked Events tab (index 1)
                tabBarController.selectedIndex = 1
            }
        }
    }
}

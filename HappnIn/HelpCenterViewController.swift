//
//  HelpCenterViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 10/12/25.
//

import UIKit
import MessageUI

// MARK: - Help Item Model
struct HelpItem {
    let title: String
    let type: HelpItemType
    let action: (() -> Void)?
    
    init(title: String, type: HelpItemType, action: (() -> Void)? = nil) {
        self.title = title
        self.type = type
        self.action = action
    }
}

enum HelpItemType {
    case faq
    case contact
    case info
    case separator
}

class HelpCenterViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchField: UITextField!
    
    // MARK: - Properties
    private var helpSections: [(header: String?, items: [HelpItem])] = []
    private var filteredSections: [(header: String?, items: [HelpItem])] = []
    private var isSearching = false
    private var searchText = ""
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSearchField()
        setupTableView()
        setupHelpData()
    }
    
    // MARK: - Setup
    private func setupSearchField() {
        searchField.delegate = self
        searchField.addTarget(self, action: #selector(searchFieldDidChange), for: .editingChanged)
        
        // Add left padding for text (to accommodate the search icon)
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: searchField.frame.height))
        searchField.leftView = paddingView
        searchField.leftViewMode = .always
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "HelpCell")
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "SeparatorCell")
        tableView.separatorStyle = .none
        tableView.backgroundColor = .white
        tableView.keyboardDismissMode = .interactive
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        swipeDown.direction = .down
        view.addGestureRecognizer(swipeDown)
        
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        swipeUp.direction = .up
        view.addGestureRecognizer(swipeUp)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupHelpData() {
        // Getting Started & Account Section
        let gettingStartedItems = [
            HelpItem(title: "How do I create an account?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I create an account?", 
                                   answer: "To create an account:\n\n1. Open the app and tap 'Get Started'\n2. Select your role:\n   • User - to browse and book events\n   • Organiser - to create and manage events\n3. Tap 'Sign Up'\n4. Enter your:\n   • Full Name\n   • Email Address\n   • Phone Number\n   • Password (min. 8 characters with uppercase, lowercase, and number)\n5. Tap 'Sign Up' to create your account\n\nYou'll be automatically logged in!")
            },
            HelpItem(title: "How do I sign in to my account?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I sign in to my account?",
                                   answer: "To sign in:\n\n1. Open the app\n2. Select your role (User or Organiser)\n3. Tap 'Sign In'\n4. Enter your email and password\n5. Toggle 'Remember Me' to save your login\n6. Tap 'Sign In'\n\nForgot password? Tap 'Forget Password?' to reset it.")
            },
            HelpItem(title: "How do I reset my password?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I reset my password?",
                                   answer: "To reset your password:\n\n1. From Sign In screen, tap 'Forget Password?'\n2. Enter your registered email\n3. Tap 'Continue'\n4. Check your email for OTP code\n5. Enter the 6-digit OTP\n6. Tap 'Continue'\n7. Create and confirm new password\n8. Tap 'Reset Password'\n\nYou can now sign in with your new password!")
            },
            HelpItem(title: "How do I edit my profile?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I edit my profile?",
                                   answer: "To edit your profile:\n\n1. Go to Profile tab\n2. Tap 'Edit Profile'\n3. Update your:\n   • Profile photo\n   • Full name\n   • Email address\n   • Phone number\n4. Tap 'Update Profile' to save\n\nYour changes will be reflected immediately across the app.")
            },
            HelpItem(title: "How do I change my password?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I change my password?",
                                   answer: "To change your password:\n\n1. Go to Profile\n2. Tap 'Settings'\n3. Tap 'Change Password'\n4. Enter old password twice (for verification)\n5. Enter new password\n6. Confirm new password\n7. Tap 'Continue'\n\nPassword Requirements:\n• Minimum 8 characters\n• At least one uppercase letter\n• At least one lowercase letter\n• At least one number")
            }
        ]
        
        // Event Discovery & Browsing (For Users)
        let browsingItems = [
            HelpItem(title: "How do I browse events?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I browse events?",
                                   answer: "Browse events on the Home screen:\n\nTIME FILTERS:\n• Today - Events happening today\n• Weekend - Saturday & Sunday events\n• All - All upcoming events\n\nSEARCH:\nUse the search bar to find events by name or keyword\n\nFAVORITES:\nTap the heart icon on any event to save it\n\nTap any event card to view full details!")
            },
            HelpItem(title: "How do I view event details?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I view event details?",
                                   answer: "On the Event Detail screen you can see:\n\nINFORMATION:\n• Event name and category\n• Date, time, and location\n• Full description\n• Organiser details\n• Guest artist information\n• Ticket price and availability\n\nLOCATION:\nView event location on map and get directions\n\nBOOKING:\nTap 'Book Now' to purchase tickets\n\nFAVORITE:\nTap heart icon to save to favorites")
            }
        ]
        
        // Booking & Tickets  (For Users)
        let bookingItems = [
            HelpItem(title: "How do I book tickets for an event?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I book tickets for an event?", 
                                   answer: "To book tickets:\n\n1. Browse events on Home screen\n2. Tap on an event to view details\n3. Tap 'Book Now' button\n4. Select number of tickets\n5. Choose ticket type:\n   • Regular Ticket\n   • VIP Ticket\n6. Review total price\n7. Enter your guest name\n8. Tap 'Proceed to Pay'\n9. Complete payment via Cashfree checkout\n\nYour ticket will appear in 'Booked Events' with a Cashfree Payment ID!")
            },
            HelpItem(title: "What payment methods are accepted?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "What payment methods are accepted?",
                                   answer: "HappnIn uses Cashfree — India's most trusted payment gateway.\n\nACCEPTED METHODS:\n• UPI (Google Pay, PhonePe, Paytm, BHIM)\n• Credit Cards (Visa, MasterCard, RuPay, AmEx)\n• Debit Cards\n• Net Banking (All major banks)\n• Wallets (Mobikwik, Airtel, Ola Money)\n• Pay Later / EMI options\n\nAll transactions are:\n• Secured by Cashfree\n• PCI-DSS Level 1 compliant\n• 256-bit SSL encrypted\n• Instantly confirmed with Payment ID")
            },
            HelpItem(title: "Where can I find my booked tickets?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Where can I find my booked tickets?",
                                   answer: "Your tickets are in 'Booked Events':\n\nACCESS TICKETS:\n1. Go to Profile tab\n2. Tap 'Booked Events'\n3. Select:\n   • Upcoming - Future events\n   • Past - Previous events\n4. Tap any event to view ticket\n\nTICKET DETAILS:\n• QR code for venue entry\n• Event information\n• Booking reference (Booking ID)\n• Cashfree Payment ID\n• Payment status badge (Paid ✓ / Free ✓)\n• Download and share option\n\nTIP: Show the QR code at the event venue for entry!")
            },
            HelpItem(title: "Can I cancel my booking?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Can I cancel my booking?",
                                   answer: "Booking cancellation policy:\n\nGENERAL POLICY:\nCancellation policies are set by individual event organisers.\n\nTYPICAL TIMEFRAMES:\n• 48+ hours before event - Full refund\n• 24-48 hours before event - 50% refund\n• Less than 24 hours - No refund\n\nTO REQUEST CANCELLATION:\n1. Contact the event organiser directly\n2. Or email happnin.connect@gmail.com\n3. Include your Booking ID and Cashfree Payment ID\n\nREFUND TIMELINE:\nApproved refunds are processed via Cashfree and credited back to your original payment method within 5-7 business days.")
            }
        ]
        
        // Payment & Refunds (NEW SECTION - Cashfree specific)
        let paymentRefundItems = [
            HelpItem(title: "Is my payment 100% secure?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Is my payment 100% secure?",
                                   answer: "Yes, absolutely! HappnIn uses Cashfree — India's most trusted payment gateway.\n\nSECURITY FEATURES:\n• PCI-DSS Level 1 Certified (highest standard)\n• 256-bit SSL/TLS encryption on all transactions\n• Cashfree's advanced fraud detection system\n• 3D Secure authentication for cards\n• Your card/bank details are NEVER stored on HappnIn servers\n• All payment data handled exclusively by Cashfree's secure servers\n\nYou are fully protected on every transaction!")
            },
            HelpItem(title: "What is a Cashfree Payment ID?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "What is a Cashfree Payment ID?",
                                   answer: "After every successful payment, Cashfree generates a unique Payment ID.\n\nEXAMPLE: pay_AbCdEf1234567890\n\nWHERE TO FIND IT:\n• On your Booked Events screen (shown under price)\n• On your downloadable PDF ticket\n• In email confirmation (if enabled)\n\nWHY IT MATTERS:\n• Proof of your successful payment\n• Required for refund requests\n• Used to resolve any payment disputes\n• Links your booking to Cashfree's transaction records\n\nAlways save your Payment ID after booking!")
            },
            HelpItem(title: "What if my payment fails or gets stuck?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "What if my payment fails or gets stuck?",
                                   answer: "If your payment fails:\n\nSTEP 1 - WAIT:\nDon't retry immediately. Check your bank statement — money is usually not deducted on failed payments.\n\nSTEP 2 - CHECK BOOKING:\nGo to 'Booked Events'. If your ticket appears there, the payment was successful even if the app showed an error.\n\nSTEP 3 - RETRY:\nIf no ticket appeared and money was NOT deducted, simply try booking again.\n\nSTEP 4 - CONTACT SUPPORT:\nIf money was deducted but no ticket was created:\n• Email: happnin.connect@gmail.com\n• Include: Your registered email, event name, and bank transaction reference\n• Refund will be processed within 5-7 business days via Cashfree")
            },
            HelpItem(title: "How do refunds work?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do refunds work?",
                                   answer: "REFUND POLICY:\n\nELIGIBILITY:\n• Refunds depend on the event organiser's cancellation policy\n• Event cancellation by organiser = Full refund guaranteed\n• User-initiated cancellation = As per organiser's policy\n• Failed payment with deduction = Full refund guaranteed\n\nREFUND PROCESS:\n1. Submit request to happnin.connect@gmail.com\n2. Include your Cashfree Payment ID\n3. Our team verifies with Cashfree's records\n4. Refund is initiated through Cashfree\n5. Amount credited to original payment method\n\nTIMELINE:\n• UPI payments: 2-3 business days\n• Cards: 5-7 business days\n• Net Banking: 5-7 business days\n• Wallets: 1-2 business days\n\nNon-refundable: Cashfree convenience fees (if applicable)")
            },
            HelpItem(title: "Will I receive a payment receipt?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Will I receive a payment receipt?",
                                   answer: "Yes! After every successful payment you receive:\n\nIN THE APP:\n• 'Paid ✓' badge on your booked event card\n• Cashfree Payment ID shown under your ticket price\n• Downloadable PDF ticket with Payment ID printed on it\n• QR code for venue entry\n\nFROM CASHFREE:\n• Cashfree may send an SMS/email payment confirmation to your registered number\n\nFROM YOUR BANK:\n• Your bank will show the debit transaction\n• Description: 'HappnIn' or 'Cashfree'\n\nTIP: Download your PDF ticket as your official payment receipt!")
            }
        ]
        
        // Favorites (For Users)
        let favoritesItems = [
            HelpItem(title: "How do I add events to favorites?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I add events to favorites?",
                                   answer: "To save events to favorites:\n\nADD TO FAVORITES:\n1. On Home screen or Event Details\n2. Tap the heart icon\n3. Event is saved instantly\n\nVIEW FAVORITES:\n1. Go to Profile tab\n2. Tap 'Favorites'\n3. See all saved events\n\nREMOVE:\nTap the heart icon again to remove from favorites\n\nTIP: Favorites help you quickly access events you're interested in!")
            },
            HelpItem(title: "Why did an event disappear from favorites?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Why did an event disappear from favorites?",
                                   answer: "Events may be removed from favorites if:\n\nPAST EVENTS:\nOnly upcoming events show in favorites. Past events are automatically removed.\n\nDELETED BY ORGANISER:\nIf the organiser cancels or deletes the event, it will be removed.\n\nEVENT ENDED:\nEvents are removed after they conclude.\n\nTIP: Book tickets early for events you really want to attend!")
            }
        ]
        
        // Event Creation & Management (For Organisers)
        let organiserItems = [
            HelpItem(title: "How do I create an event as organiser?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I create an event as organiser?",
                                   answer: "To create an event:\n\n1. Sign in as Organiser\n2. Tap '+' button (bottom right)\n3. Fill in event details:\n   • Event Name\n   • Category\n   • Date & Time\n   • Location\n   • Description\n   • Guest Artist (optional)\n   • Total Tickets\n   • Regular Ticket Price\n   • VIP Ticket Price\n4. Upload event image:\n   • From Camera\n   • From Photo Library\n5. Tap 'Create Event'\n\nYour event will be published instantly!")
            },
            HelpItem(title: "How do I manage my events?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I manage my events?",
                                   answer: "Manage events from Organiser Home:\n\nDASHBOARD:\n• View total revenue\n• See tickets sold\n• Track total events\n\nMY EVENTS:\n1. Tap 'My Events' in Profile\n2. View all your events\n3. For each event:\n   • Edit details\n   • View sales analytics\n   • Delete event\n\nANALYTICS:\n• Revenue per event\n• Tickets sold count\n• Event performance\n\nUpdates reflect immediately for all users!")
            },
            HelpItem(title: "How do I edit an existing event?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I edit an existing event?",
                                   answer: "To edit an event:\n\n1. Go to 'My Events'\n2. Tap on the event to edit\n3. Tap 'Event Management'\n4. Tap 'Edit Event'\n5. Update any details:\n   • Name, category, description\n   • Date, time, location\n   • Guest artist\n   • Ticket prices\n   • Event image\n6. Tap 'Update Event'\n\nAll changes are visible immediately to users!")
            },
            HelpItem(title: "How do I delete an event?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I delete an event?",
                                   answer: "To delete an event:\n\n1. Go to 'My Events'\n2. Find the event to delete\n3. Tap 'Event Management'\n4. Tap 'Delete Event' (red button)\n5. Confirm deletion\n\nWARNING:\n• This cannot be undone\n• All booking data will be lost\n• Users with tickets should be notified\n\nContact attendees before deleting!")
            },
            HelpItem(title: "How do I track event revenue?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I track event revenue?",
                                   answer: "Track revenue from Organiser Home:\n\nDASHBOARD OVERVIEW:\n• Total Revenue - All-time earnings\n• Tickets Sold - Total count\n• Total Events - Events created\n\nPER EVENT:\n1. Tap 'My Events'\n2. Select an event\n3. View:\n   • Revenue from this event\n   • Tickets sold\n   • Remaining tickets\n\nRevenue updates in real-time as tickets are booked!")
            }
        ]
        
        // Notifications
        let notificationItems = [
            HelpItem(title: "What notifications will I receive?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "What notifications will I receive?",
                                   answer: "You'll receive notifications for:\n\nBOOKING CONFIRMATIONS:\n• Successful ticket purchase\n• Booking reference details\n• Event information\n\nREMINDERS:\n• Event happening soon\n• 24 hours before event\n• Day of event\n\nUPDATES:\n• Event changes\n• Organiser announcements\n• Event cancellations\n\nTIP: Enable push notifications in Settings to stay updated!")
            },
            HelpItem(title: "How do I view my notifications?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I view my notifications?",
                                   answer: "To view notifications:\n\n1. Go to Profile tab\n2. Tap 'Notifications'\n3. See all your notifications\n\nNotifications include:\n• Booking confirmations\n• Event reminders\n• Updates from organisers\n• System announcements\n\nStay informed about all your events!")
            }
        ]
        
        // Settings & Privacy
        let settingsItems = [
            HelpItem(title: "Is my payment information secure?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "Is my payment information secure?",
                                   answer: "Your security is our top priority:\n\nENCRYPTION:\n• All data encrypted using SSL/TLS\n• Industry-standard security\n• Secure payment gateways\n\nCOMPLIANCE:\n• PCI-DSS certified\n• Regular security audits\n• Fraud detection systems\n\nPRIVACY:\n• We never store card details\n• Payment processed securely\n• Data never shared with third parties\n\nYou're always protected with HappnIn!")
            },
            HelpItem(title: "How do I delete my account?", type: .faq) { [weak self] in
                self?.showFAQAnswer(question: "How do I delete my account?",
                                   answer: "To delete your account:\n\n1. Go to Profile tab\n2. Scroll to bottom\n3. Tap 'Delete Account' (red button)\n4. Confirm deletion\n\nWARNING:\nThis cannot be undone. All your data will be permanently deleted:\n• Booked tickets\n• Favorite events\n• Profile information\n• Event history\n\nConsider carefully before proceeding!")
            }
        ]
        
        // Contact Section
        let contactItems = [
            HelpItem(title: "Email Support", type: .contact) { [weak self] in
                self?.openEmailSupport()
            }
        ]
        
        // App Info Section
        let infoItems = [
            HelpItem(title: "Terms & Conditions", type: .info) { [weak self] in
                self?.showTermsAndConditions()
            },
            HelpItem(title: "", type: .separator),
            HelpItem(title: "Privacy Policy", type: .info) { [weak self] in
                self?.showPrivacyPolicy()
            },
            HelpItem(title: "", type: .separator),
            HelpItem(title: "About HappnIn", type: .info) { [weak self] in
                self?.showAboutApp()
            }
        ]
        
        helpSections = [
            (header: "Getting Started & Account", items: gettingStartedItems),
            (header: "Event Discovery & Browse", items: browsingItems),
            (header: "Booking & Tickets", items: bookingItems),
            (header: "Payments & Refunds", items: paymentRefundItems),
            (header: "Favorites", items: favoritesItems),
            (header: "For Event Organisers", items: organiserItems),
            (header: "Notifications", items: notificationItems),
            (header: "Settings & Privacy", items: settingsItems),
            (header: "Contact Us", items: contactItems),
            (header: "App Information", items: infoItems)
        ]
        
        filteredSections = helpSections
    }
    
    // MARK: - Helper Methods
    private func displayAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    @IBAction func backButtonTapped(_ sender: UIButton) {
        sender.isEnabled = false
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - FAQ Actions
    private func showFAQAnswer(question: String, answer: String) {
        let alert = UIAlertController(title: question, message: answer, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Got it", style: .default))
        alert.addAction(UIAlertAction(title: "Contact Support", style: .default) { [weak self] _ in
            self?.openEmailSupport()
        })
        present(alert, animated: true)
    }
    
    // MARK: - Contact Actions
    private func openEmailSupport() {
        let supportEmail = "happnin.connect@gmail.com"
        
        let alert = UIAlertController(title: "Contact Support", message: "For any help or queries, reach out to us at:\n\n\(supportEmail)", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    // MARK: - Info Actions
    private func showTermsAndConditions() {
        let termsVC = UIViewController()
        termsVC.view.backgroundColor = .white
        termsVC.title = "Terms & Conditions"
        
        let scrollView = UIScrollView(frame: termsVC.view.bounds)
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        termsVC.view.addSubview(scrollView)
        
        let textView = UITextView()
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textContainerInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        textView.text = """
        TERMS & CONDITIONS
        
        Last updated: March 2026
        
        1. ACCEPTANCE OF TERMS
        By accessing and using HappnIn, you accept and agree to be bound by these Terms and Conditions. If you do not agree with any part of these terms, you may not use our service.
        
        2. USER ACCOUNTS
        • You must provide accurate and complete information when creating an account
        • You are solely responsible for maintaining the confidentiality of your account credentials
        • You must be at least 18 years old to use this service
        • You must not share your account with others
        • You are responsible for all activities under your account
        • We reserve the right to suspend or terminate accounts that violate these terms
        
        3. USER ROLES
        • User Role: Browse and book tickets for events
        • Organiser Role: Create, manage, and delete events
        • You may switch between roles but must maintain separate accounts for each
        
        4. TICKET BOOKING
        • All ticket sales are subject to availability and payment confirmation
        • Prices are set by event organisers and may change without prior notice
        • Once booked, tickets are non-transferable unless authorised by the organiser
        • Refund and cancellation policies are determined by event organisers
        • HappnIn facilitates bookings but is not responsible for event execution
        
        5. EVENT ORGANISERS
        • Organisers must provide accurate and truthful event information
        • Organisers are solely responsible for event execution and delivery
        • Organisers must honor all ticket sales unless extraordinary circumstances occur
        • HappnIn is not liable for event cancellations, changes, or poor quality
        • Organisers agree to HappnIn's commission structure on ticket sales
        
        6. PAYMENTS & CASHFREE
        • All payments in HappnIn are processed through Cashfree — a PCI-DSS Level 1 certified, RBI-regulated payment gateway
        • Payment information (card numbers, bank credentials, UPI IDs) is NEVER stored on HappnIn servers
        • All transactions are secured with 256-bit SSL encryption
        • Upon successful payment, a unique Cashfree Payment ID is issued as your transaction proof
        • Payment disputes must include your Cashfree Payment ID and should be directed to happnin.connect@gmail.com
        • HappnIn facilitates payments but refund eligibility is subject to the event organiser's policy
        • For failed payments where money was deducted, contact us within 24 hours for a full refund via Cashfree
        • Cashfree's terms of service also apply: https://www.cashfree.com/terms-and-conditions
        
        7. PROHIBITED ACTIVITIES
        • Fraudulent bookings or payment chargebacks
        • Creating fake events or misleading event information
        • Reselling tickets at inflated prices without authorization
        • Harassing other users or organisers
        • Attempting to hack, scrape, or misuse the platform
        • Posting illegal, obscene, or inappropriate content
        
        8. INTELLECTUAL PROPERTY
        • All content, logos, and trademarks are property of HappnIn
        • Event images and descriptions remain property of event organisers
        • Users may not copy, reproduce, or distribute platform content without permission
        
        9. LIMITATION OF LIABILITY
        HappnIn is not responsible for any direct, indirect, incidental, special, consequential, or punitive damages arising from:
        • Use or inability to use the service
        • Event cancellations or changes
        • Payment processing errors
        • Data breaches from third-party services
        • Unauthorized access to user accounts
        
        10. MODIFICATIONS
        We reserve the right to modify these terms at any time. Users will be notified of significant changes via email or app notification. Continued use after modifications constitutes acceptance of modified terms.
        
        11. DISPUTE RESOLUTION
        Any disputes arising from use of HappnIn shall be resolved through binding arbitration in accordance with local laws.
        
        12. TERMINATION
        We reserve the right to terminate or suspend accounts at our sole discretion for violations of these terms, without prior notice.
        
        13. CONTACT
        For questions about these terms, contact us at:
        Email: happnin.connect@gmail.com
        
        By using HappnIn, you acknowledge that you have read, understood, and agree to be bound by these Terms and Conditions.
        """
        scrollView.addSubview(textView)
        
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            textView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Add close button
        let closeButton = UIBarButtonItem(title: "Close", style: .done, target: self, action: #selector(dismissModal))
        closeButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        termsVC.navigationItem.rightBarButtonItem = closeButton
        
        // Wrap in navigation controller and present modally
        let navController = UINavigationController(rootViewController: termsVC)
        navController.navigationBar.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.view.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }
    
    @objc private func dismissModal() {
        dismiss(animated: true)
    }
    
    private func showPrivacyPolicy() {
        let privacyVC = UIViewController()
        privacyVC.view.backgroundColor = .white
        privacyVC.title = "Privacy Policy"
        
        let scrollView = UIScrollView(frame: privacyVC.view.bounds)
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        privacyVC.view.addSubview(scrollView)
        
        let textView = UITextView()
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textContainerInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        textView.text = """
        PRIVACY POLICY
        
        Last updated: March 2026
        
        At HappnIn, we are committed to protecting your privacy and personal information. This policy explains how we collect, use, and safeguard your data.
        
        1. INFORMATION WE COLLECT
        
        Personal Information:
        • Full name
        • Email address
        • Phone number
        • Profile photo (optional)
        
        Booking Information:
        • Event bookings and tickets
        • Payment transaction details
        • Booking history
        
        Usage Data:
        • Events viewed and searched
        • Favorite events
        • App usage patterns
        • Device information
        
        Location Data:
        • Event locations (with your permission)
        • Used only for displaying nearby events
        
        2. HOW WE USE YOUR INFORMATION
        
        We use your data to:
        • Process and confirm ticket bookings
        • Send booking confirmations and event reminders
        • Enable communication between users and organisers
        • Improve our services and user experience
        • Send important service updates
        • Provide customer support
        • Prevent fraud and ensure platform security
        • Analyze app usage and optimize features
        
        3. INFORMATION SHARING
        
        We share your information only when necessary:
        
        With Event Organisers:
        • Name, email, phone for booked events
        • Number of tickets purchased
        • Booking references
        
        With Service Providers:
        • Payment processors (for secure transactions)
        • Cloud hosting services
        • Analytics providers
        
        We DO NOT:
        • Sell your personal data to third parties
        • Share data for marketing without consent
        • Disclose data except as required by law
        
        4. DATA SECURITY
        
        We implement industry-standard security measures:
        • SSL/TLS encryption for data transmission
        • Secure, encrypted databases
        • PCI-DSS compliant payment processing
        • Regular security audits and updates
        • Access controls and authentication
        
        However, no method of transmission over the internet is 100% secure. We cannot guarantee absolute security.
        
        5. YOUR RIGHTS & CHOICES
        
        You have the right to:
        • Access your personal data
        • Update or correct your information
        • Delete your account and data
        • Opt-out of marketing communications
        • Withdraw consent for data processing
        • Request a copy of your data
        
        To exercise these rights, contact us at happnin.connect@gmail.com
        
        6. DATA RETENTION
        
        We retain your data as long as:
        • Your account is active
        • Required for legal or business purposes
        • Needed to resolve disputes
        
        After account deletion, some data may be retained for legal compliance (e.g., transaction records for 7 years).
        
        7. COOKIES & TRACKING
        
        We use cookies and similar technologies to:
        • Remember your preferences
        • Analyze app usage patterns
        • Improve user experience
        • Track performance metrics
        
        You can control cookie preferences in your device settings.
        
        8. THIRD-PARTY SERVICES
        
        Our app integrates with:
        • Payment gateways (for secure transactions)
        • Map services (for event locations)
        • Email services (for notifications)
        
        These services have their own privacy policies. We are not responsible for their practices.
        
        9. CHILDREN'S PRIVACY
        
        HappnIn is not intended for users under 18 years of age. We do not knowingly collect data from children. If you believe we have inadvertently collected data from a minor, contact us immediately.
        
        10. CHANGES TO THIS POLICY
        
        We may update this policy periodically to reflect:
        • Changes in our practices
        • New features or services
        • Legal requirements
        
        We will notify you of significant changes via:
        • Email notification
        • In-app announcement
        • Updated "Last Modified" date
        
        Continued use after changes constitutes acceptance.
        
        11. INTERNATIONAL DATA TRANSFERS
        
        Your data may be processed in countries where our servers are located. We ensure appropriate safeguards are in place for international transfers.
        
        12. CONTACT US
        
        For privacy-related questions or concerns:
        
        Email: happnin.connect@gmail.com
        Subject: Privacy Inquiry
        
        We will respond within 48 hours.
        
        ---
        
        By using HappnIn, you acknowledge that you have read and understood this Privacy Policy and consent to the collection, use, and sharing of your information as described.
        """
        scrollView.addSubview(textView)
        
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            textView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Add close button
        let closeButton = UIBarButtonItem(title: "Close", style: .done, target: self, action: #selector(dismissModal))
        closeButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        privacyVC.navigationItem.rightBarButtonItem = closeButton
        
        // Wrap in navigation controller and present modally
        let navController = UINavigationController(rootViewController: privacyVC)
        navController.navigationBar.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.view.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }
    
    private func showAboutApp() {
        let aboutVC = UIViewController()
        aboutVC.view.backgroundColor = .white
        aboutVC.title = "About HappnIn"
        
        let scrollView = UIScrollView(frame: aboutVC.view.bounds)
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        aboutVC.view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let textView = UITextView()
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textAlignment = .left
        textView.text = """
        HappnIn - Your Event Companion
        
        Version 1.0.0
        
        HappnIn is your premier platform for discovering, booking, and managing amazing events happening around you. Whether you're looking for concerts, workshops, comedy shows, art exhibitions, or community gatherings, we connect you with experiences that matter.
        
        FOR EVENT-GOERS:
        
        • Discover Events
          Browse trending and upcoming events with smart filters (Today, Weekend, All)
        
        • Easy Booking
          Book tickets in just a few taps with secure payment options
        
        • Manage Bookings
          Access all your tickets in one place with QR codes for easy entry
        
        • Save Favorites
          Heart events you love and access them instantly
        
        • Stay Updated
          Receive notifications about bookings, reminders, and event updates
        
        • Event Details
          View comprehensive event information including location maps, guest artists, and pricing
        
        FOR EVENT ORGANISERS:
        
        • Create Events
          Publish events with detailed information, images, and ticketing options
        
        • Manage Events
          Edit event details, pricing, and availability in real-time
        
        • Track Performance
          Monitor ticket sales, revenue, and event analytics
        
        • Revenue Dashboard
          View total earnings, tickets sold, and per-event performance
        
        • Flexible Pricing
          Set Regular and VIP ticket prices
        
        • Professional Tools
          Comprehensive event management at your fingertips
        
        WHY CHOOSE HAPPNIN?
        
        • Dual-Role System
          Seamlessly switch between attending and organizing events
        
        • Secure Payments
          PCI-DSS compliant payment processing with multiple payment methods
        
        • Real-Time Updates
          Instant notifications and live event information
        
        • User-Friendly Interface
          Beautifully designed with intuitive navigation
        
        • Complete Privacy
          Your data is protected with industry-standard encryption
        
        • 24/7 Support
          Dedicated customer support team ready to help
        
        OUR MISSION
        
        To connect people with experiences that enrich their lives, making event discovery and booking seamless, secure, and enjoyable for everyone.
        
        CONTACT US
        
        Email: happnin.connect@gmail.com
        Website: www.happnin.com
        
        We'd love to hear from you!
        Follow us on social media for the latest updates and featured events.
        
        DEVELOPED WITH CARE
        
        Built by the HappnIn Team
        
        © 2026 HappnIn. All rights reserved.
        
        Thank you for choosing HappnIn as your trusted event companion. We're committed to making every event experience unforgettable!
        """
        contentView.addSubview(textView)
        
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            textView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            textView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            textView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            textView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
        
        // Add close button
        let closeButton = UIBarButtonItem(title: "Close", style: .done, target: self, action: #selector(dismissModal))
        closeButton.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        aboutVC.navigationItem.rightBarButtonItem = closeButton
        
        // Wrap in navigation controller and present modally
        let navController = UINavigationController(rootViewController: aboutVC)
        navController.navigationBar.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.view.tintColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension HelpCenterViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return isSearching ? 1 : filteredSections.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isSearching {
            return filteredSections.first?.items.count ?? 0
        }
        return filteredSections[section].items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let items = isSearching ? filteredSections.first?.items ?? [] : filteredSections[indexPath.section].items
        let item = items[indexPath.row]
        
        if item.type == .separator {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SeparatorCell", for: indexPath)
            cell.selectionStyle = .none
            cell.backgroundColor = .clear
            
            let separator = UIView()
            separator.backgroundColor = UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)
            separator.translatesAutoresizingMaskIntoConstraints = false
            cell.contentView.addSubview(separator)
            
            NSLayoutConstraint.activate([
                separator.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 20),
                separator.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -20),
                separator.heightAnchor.constraint(equalToConstant: 1),
                separator.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
            ])
            
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "HelpCell", for: indexPath)
        cell.textLabel?.text = item.title
        cell.textLabel?.font = UIFont.systemFont(ofSize: 16)
        cell.textLabel?.numberOfLines = 0
        cell.selectionStyle = .none
        
        switch item.type {
        case .faq:
            cell.backgroundColor = UIColor(red: 0.969, green: 0.969, blue: 0.969, alpha: 1)
            cell.layer.cornerRadius = 0
            cell.layer.masksToBounds = false
            cell.textLabel?.textColor = .black
            cell.contentView.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 40)
            cell.accessoryType = .none
            cell.imageView?.image = nil
            
        case .contact:
            cell.backgroundColor = UIColor(red: 0.969, green: 0.969, blue: 0.969, alpha: 1)
            cell.layer.cornerRadius = 0
            cell.layer.masksToBounds = false
            cell.textLabel?.textColor = .black
            cell.imageView?.image = nil
            cell.accessoryType = .none
            
        case .info:
            cell.backgroundColor = .white
            cell.layer.cornerRadius = 0
            cell.textLabel?.textColor = .black
            cell.accessoryType = .disclosureIndicator
            cell.imageView?.image = nil
            
        case .separator:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let items = isSearching ? filteredSections.first?.items ?? [] : filteredSections[indexPath.section].items
        let item = items[indexPath.row]
        
        if item.type == .separator {
            return 10
        }
        
        return item.type == .faq ? 60 : (item.type == .contact ? 60 : 50)
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if isSearching {
            return nil
        }
        
        let header = filteredSections[section].header
        guard let headerText = header else { return nil }
        
        let headerView = UIView()
        headerView.backgroundColor = .white
        
        let label = UILabel()
        label.text = headerText
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            label.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -10)
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if isSearching {
            return 0
        }
        return filteredSections[section].header != nil ? 44 : 0
    }
}

// MARK: - UITableViewDelegate
extension HelpCenterViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let items = isSearching ? filteredSections.first?.items ?? [] : filteredSections[indexPath.section].items
        let item = items[indexPath.row]
        item.action?()
    }
}

// MARK: - UITextFieldDelegate
extension HelpCenterViewController: UITextFieldDelegate {
    
    @objc private func searchFieldDidChange() {
        let searchText = searchField.text ?? ""
        self.searchText = searchText
        
        if searchText.isEmpty {
            isSearching = false
            filteredSections = helpSections
        } else {
            isSearching = true
            var allItems: [HelpItem] = []
            
            for section in helpSections {
                let filtered = section.items.filter { item in
                    item.title.lowercased().contains(searchText.lowercased())
                }
                allItems.append(contentsOf: filtered)
            }
            
            filteredSections = [(header: nil, items: allItems)]
        }
        
        tableView.reloadData()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - MFMailComposeViewControllerDelegate
extension HelpCenterViewController: MFMailComposeViewControllerDelegate {
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true) {
            switch result {
            case .sent:
                self.displayAlert(title: "Email Sent", message: "Thank you for reaching out! We will get back to you as soon as possible.")
            case .failed:
                self.displayAlert(title: "Email Failed", message: "Your email could not be sent. Please check your internet connection and try again, or email us directly at happnin.connect@gmail.com")
            case .cancelled:
                break
            case .saved:
                self.displayAlert(title: "Draft Saved", message: "Your email has been saved as a draft. You can send it later from your Mail app.")
            @unknown default:
                break
            }
        }
    }
}



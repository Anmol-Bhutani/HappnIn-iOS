import UIKit
import Supabase
import Auth
import UserNotifications
import CashfreePG
import CashfreePGCoreSDK

/// Cashfree checkout environment — must match Supabase `CASHFREE_ENV` secret.
/// `CASHFREE_ENV=production`  →  `.PRODUCTION`
/// `CASHFREE_ENV=sandbox`     →  `.SANDBOX`
let kCashfreeEnvironment: CFENVIRONMENT = .PRODUCTION

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - TicketBookingViewController
// ─────────────────────────────────────────────────────────────────────────────

class TicketBookingViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var eventImageView: UIImageView!
    @IBOutlet weak var eventTitleLabel: UILabel!
    @IBOutlet weak var eventDateLabel: UILabel!
    @IBOutlet weak var eventLocationLabel: UILabel!
    @IBOutlet weak var numberOfTicketsTextField: UITextField!
    @IBOutlet weak var ticketTypeTextField: UITextField!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var confirmBookingButton: UIButton!
    
    // MARK: - Public Properties
    var eventData: SupaEvent?
    
    // MARK: - Private Properties
    private var numberOfTickets: Int = 1
    private var ticketTypeIndex: Int = 0
    private var ticketTypes: [String] = ["Regular"]
    private var basePrice: Int = 1000
    
    private let scrollView      = UIScrollView()
    private let cardContainer   = UIView()
    private let gradientView    = UIView()
    private let gradientLayer   = CAGradientLayer()
    private var dateContainer:     UIView!
    private var locationContainer: UIView!
    private var totalContainer:    UIView!
    private var numTicketsLabel:   UILabel!
    private var ticketTypeLabel:   UILabel!

    /// Bottom constraint kept to adjust for keyboard (unused after scroll-inset approach, retained for safety).
    private var confirmButtonBottomConstraint: NSLayoutConstraint?

    /// Picker view for ticket type selection only.
    private let ticketTypePicker = UIPickerView()

    // ─── Cashfree ───────────────────────────────────────────────────────────
    private let cashfreePGService = CFPaymentGatewayService.getInstance()

    /// Booking details stored while the Cashfree checkout sheet is open.
    private var pendingPayload: PendingBookingPayload?
    // ────────────────────────────────────────────────────────────────────────

    /// Available tickets for the currently selected ticket type.
    private var currentAvailableTickets: Int {
        guard let event = eventData else { return Int.max }
        if ticketTypes[ticketTypeIndex] == "VIP" {
            return event.vipAvailableTickets ?? Int.max
        }
        return event.availableTickets ?? Int.max
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        populateEventData()
        moveStoryboardElementsToScrollView()
        setupPickers()
        updateTotal()

        // Register Cashfree payment callbacks (handles checkout success / failure).
        cashfreePGService.setCallback(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let info = notification.userInfo,
              let keyboardFrame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = info[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }

        let scrollViewBottomInScreen = scrollView.convert(scrollView.bounds, to: nil).maxY
        let overlap = max(0, scrollViewBottomInScreen - keyboardFrame.minY)
        guard overlap > 0 else { return }

        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = overlap
            self.scrollView.verticalScrollIndicatorInsets.bottom = overlap
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            let targetRect = self.numberOfTicketsTextField.convert(
                self.numberOfTicketsTextField.bounds, to: self.scrollView)
            self.scrollView.scrollRectToVisible(targetRect.insetBy(dx: 0, dy: -16), animated: true)
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let info = notification.userInfo,
              let duration = info[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = 0
            self.scrollView.verticalScrollIndicatorInsets.bottom = 0
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if gradientView.superview != nil {
            gradientLayer.frame = gradientView.bounds
        }
    }
    
    // MARK: - Storyboard → ScrollView Migration
    
    private func moveStoryboardElementsToScrollView() {
        for subview in view.subviews {
            if subview.subviews.contains(where: { ($0 as? UILabel)?.text == "Total" }) {
                totalContainer = subview
            } else if subview.subviews.contains(where: {
                $0 is UIImageView && ($0 as? UIImageView)?.image?.description.contains("calendar") == true
            }) {
                dateContainer = subview
            } else if subview.subviews.contains(where: {
                $0 is UIImageView && ($0 as? UIImageView)?.image?.description.contains("location") == true
            }) {
                locationContainer = subview
            } else if let label = subview as? UILabel {
                if label.text?.contains("Number of Tickets") == true {
                    numTicketsLabel = label
                } else if label.text?.contains("Select Ticket Type") == true {
                    ticketTypeLabel = label
                }
            }
        }
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        scrollView.backgroundColor = .clear
        view.insertSubview(scrollView, belowSubview: confirmBookingButton)
        
        cardContainer.translatesAutoresizingMaskIntoConstraints = false
        cardContainer.backgroundColor = .white
        cardContainer.layer.cornerRadius = 20
        cardContainer.layer.shadowColor = UIColor.black.cgColor
        cardContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardContainer.layer.shadowRadius = 15
        cardContainer.layer.shadowOpacity = 0.1
        cardContainer.layer.borderWidth = 1
        cardContainer.layer.borderColor = UIColor(white: 0.9, alpha: 1).cgColor
        scrollView.addSubview(cardContainer)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: -80),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: confirmBookingButton.topAnchor, constant: -10)
        ])
        
        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 100),
            cardContainer.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            cardContainer.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            cardContainer.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            cardContainer.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
        
        setupCardContent()
        addImageGradientOverlay()
        
        view.bringSubviewToFront(scrollView)
        view.bringSubviewToFront(confirmBookingButton)
        
        if let backButton = view.subviews.first(where: {
            ($0 as? UIButton)?.currentImage?.description.contains("chevron.left") == true
        }) {
            view.bringSubviewToFront(backButton)
        }
    }
    
    private func addImageGradientOverlay() {
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor(white: 0.98, alpha: 0.2).cgColor,
            UIColor(white: 0.98, alpha: 0.6).cgColor,
            UIColor(white: 0.98, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 0.4, 0.7, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint   = CGPoint(x: 0.5, y: 1.0)
        
        view.insertSubview(gradientView, aboveSubview: eventImageView)
        
        NSLayoutConstraint.activate([
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.bottomAnchor.constraint(equalTo: eventImageView.bottomAnchor),
            gradientView.heightAnchor.constraint(equalToConstant: 120)
        ])
        
        gradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupCardContent() {
        eventTitleLabel.removeFromSuperview()
        dateContainer?.removeFromSuperview()
        locationContainer?.removeFromSuperview()
        numTicketsLabel?.removeFromSuperview()
        numberOfTicketsTextField.removeFromSuperview()
        ticketTypeLabel?.removeFromSuperview()
        ticketTypeTextField.removeFromSuperview()
        totalContainer?.removeFromSuperview()
        
        cardContainer.addSubview(eventTitleLabel)
        if let dateContainer     = dateContainer     { cardContainer.addSubview(dateContainer) }
        if let locationContainer = locationContainer { cardContainer.addSubview(locationContainer) }
        if let numTicketsLabel   = numTicketsLabel   { cardContainer.addSubview(numTicketsLabel) }
        cardContainer.addSubview(numberOfTicketsTextField)
        if let ticketTypeLabel = ticketTypeLabel { cardContainer.addSubview(ticketTypeLabel) }
        cardContainer.addSubview(ticketTypeTextField)
        if let totalContainer = totalContainer { cardContainer.addSubview(totalContainer) }
        
        eventTitleLabel.translatesAutoresizingMaskIntoConstraints        = false
        dateContainer?.translatesAutoresizingMaskIntoConstraints         = false
        locationContainer?.translatesAutoresizingMaskIntoConstraints     = false
        numTicketsLabel?.translatesAutoresizingMaskIntoConstraints       = false
        numberOfTicketsTextField.translatesAutoresizingMaskIntoConstraints = false
        ticketTypeLabel?.translatesAutoresizingMaskIntoConstraints       = false
        ticketTypeTextField.translatesAutoresizingMaskIntoConstraints    = false
        totalContainer?.translatesAutoresizingMaskIntoConstraints        = false
        
        var constraints: [NSLayoutConstraint] = [
            eventTitleLabel.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 16),
            eventTitleLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            eventTitleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16)
        ]
        
        if let dateContainer = dateContainer {
            constraints += [
                dateContainer.topAnchor.constraint(equalTo: eventTitleLabel.bottomAnchor, constant: 12),
                dateContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                dateContainer.heightAnchor.constraint(equalToConstant: 20)
            ]
        }
        
        if let locationContainer = locationContainer, let dateContainer = dateContainer {
            constraints += [
                locationContainer.topAnchor.constraint(equalTo: dateContainer.bottomAnchor, constant: 8),
                locationContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                locationContainer.heightAnchor.constraint(equalToConstant: 20)
            ]
        }
        
        if let numTicketsLabel = numTicketsLabel, let locationContainer = locationContainer {
            constraints += [
                numTicketsLabel.topAnchor.constraint(equalTo: locationContainer.bottomAnchor, constant: 20),
                numTicketsLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                numTicketsLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16)
            ]
        }
        
        if let numTicketsLabel = numTicketsLabel {
            constraints += [
                numberOfTicketsTextField.topAnchor.constraint(equalTo: numTicketsLabel.bottomAnchor, constant: 6),
                numberOfTicketsTextField.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                numberOfTicketsTextField.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
                numberOfTicketsTextField.heightAnchor.constraint(equalToConstant: 50)
            ]
        }
        
        if let ticketTypeLabel = ticketTypeLabel {
            constraints += [
                ticketTypeLabel.topAnchor.constraint(equalTo: numberOfTicketsTextField.bottomAnchor, constant: 15),
                ticketTypeLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                ticketTypeLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16)
            ]
        }
        
        if let ticketTypeLabel = ticketTypeLabel {
            constraints += [
                ticketTypeTextField.topAnchor.constraint(equalTo: ticketTypeLabel.bottomAnchor, constant: 6),
                ticketTypeTextField.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                ticketTypeTextField.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
                ticketTypeTextField.heightAnchor.constraint(equalToConstant: 50)
            ]
        }
        
        if let totalContainer = totalContainer {
            constraints += [
                totalContainer.topAnchor.constraint(equalTo: ticketTypeTextField.bottomAnchor, constant: 20),
                totalContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
                totalContainer.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
                totalContainer.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -16),
                totalContainer.heightAnchor.constraint(equalToConstant: 28)
            ]
        }
        
        NSLayoutConstraint.activate(constraints)
    }
    
    // MARK: - Setup Methods
    
    private func setupPickers() {
        ticketTypePicker.delegate   = self
        ticketTypePicker.dataSource = self
        ticketTypeTextField.inputView = ticketTypePicker

        numberOfTicketsTextField.inputAccessoryView = nil

        let pickerToolbar = UIToolbar()
        pickerToolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(dismissKeyboard))
        let flexSpace  = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        pickerToolbar.setItems([flexSpace, doneButton], animated: false)
        ticketTypeTextField.inputAccessoryView = pickerToolbar
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
        updateTotal()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(white: 0.98, alpha: 1)

        scrollView.keyboardDismissMode = .onDrag
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        swipeUp.direction = .up
        view.addGestureRecognizer(swipeUp)
        
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.clipsToBounds = true
        eventImageView.layer.cornerRadius = 0
        
        if let backButton = view.subviews.first(where: { ($0 as? UIButton)?.currentImage != nil }) {
            view.bringSubviewToFront(backButton)
        }
        
        // Labels
        eventTitleLabel.font    = UIFont.boldSystemFont(ofSize: 26)
        eventDateLabel.font     = UIFont.systemFont(ofSize: 16)
        eventLocationLabel.font = UIFont.systemFont(ofSize: 16)
        totalLabel.font         = UIFont.boldSystemFont(ofSize: 20)
        totalLabel.textAlignment = .right
        
        // Number of tickets text field
        numberOfTicketsTextField.layer.cornerRadius = 12
        numberOfTicketsTextField.layer.borderWidth  = 1
        numberOfTicketsTextField.layer.borderColor  = UIColor(white: 0.85, alpha: 1).cgColor
        numberOfTicketsTextField.text               = "\(numberOfTickets)"
        numberOfTicketsTextField.isUserInteractionEnabled = true
        numberOfTicketsTextField.keyboardType       = .numberPad
        numberOfTicketsTextField.delegate           = self
        
        let leftPaddingView1 = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        let ticketIcon = UIImageView(frame: CGRect(x: 15, y: 15, width: 20, height: 20))
        ticketIcon.image        = UIImage(systemName: "ticket")
        ticketIcon.tintColor    = .gray
        ticketIcon.contentMode  = .scaleAspectFit
        leftPaddingView1.addSubview(ticketIcon)
        numberOfTicketsTextField.leftView     = leftPaddingView1
        numberOfTicketsTextField.leftViewMode = .always
        
        // Ticket type text field
        ticketTypeTextField.layer.cornerRadius = 12
        ticketTypeTextField.layer.borderWidth  = 1
        ticketTypeTextField.layer.borderColor  = UIColor(white: 0.85, alpha: 1).cgColor
        ticketTypeTextField.text               = ticketTypes[ticketTypeIndex]
        ticketTypeTextField.isUserInteractionEnabled = true
        ticketTypeTextField.delegate           = self
        ticketTypeTextField.tintColor          = .clear
        
        let leftPaddingView2 = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
        ticketTypeTextField.leftView     = leftPaddingView2
        ticketTypeTextField.leftViewMode = .always

        // Style the payment button (purple gradient appearance)
        let purple = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        confirmBookingButton.backgroundColor = purple
        confirmBookingButton.setTitleColor(.white, for: .normal)
        confirmBookingButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        confirmBookingButton.layer.cornerRadius = 25
        confirmBookingButton.layer.shadowColor   = purple.cgColor
        confirmBookingButton.layer.shadowOffset  = CGSize(width: 0, height: 4)
        confirmBookingButton.layer.shadowRadius  = 12
        confirmBookingButton.layer.shadowOpacity = 0.4
    }
    
    private func populateEventData() {
        guard let event = eventData else { return }
        
        eventTitleLabel.text    = event.title
        eventLocationLabel.text = (event.location ?? "TBD").capitalized
        
        if let date = event.date {
            let formatter       = DateFormatter()
            formatter.dateFormat = "MMM dd, yyyy • HH:mm"
            eventDateLabel.text = formatter.string(from: date)
        } else {
            eventDateLabel.text = "TBD"
        }

        basePrice    = event.price
        ticketTypes  = (event.hasVip == true) ? ["Regular", "VIP"] : ["Regular"]

        // Auto-select VIP when regular tickets are sold out
        let regularAvailable = event.availableTickets ?? 0
        let vipAvailable     = event.vipAvailableTickets ?? 0
        let regularSoldOut   = regularAvailable <= 0

        if regularSoldOut, event.hasVip == true, vipAvailable > 0 {
            ticketTypeIndex = 1
        } else {
            ticketTypeIndex = 0
        }

        ticketTypeTextField.text = ticketTypes[ticketTypeIndex]
        ticketTypePicker.selectRow(ticketTypeIndex, inComponent: 0, animated: false)

        let chosenType = ticketTypes[ticketTypeIndex]
        if chosenType == "VIP" {
            numTicketsLabel?.text = vipAvailable > 0
                ? "Number of Tickets (\(vipAvailable) VIP available)"
                : "Number of Tickets (VIP Sold Out)"
        } else if let n = event.availableTickets {
            numTicketsLabel?.text = n > 0
                ? "Number of Tickets (\(n) Regular available)"
                : "Number of Tickets (Regular Sold Out)"
        }

        if let imageURLString = event.imageURL, let url = URL(string: imageURLString) {
            Task {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    await MainActor.run { self.eventImageView.image = image }
                }
            }
        } else {
            eventImageView.image = UIImage(named: "party")
        }
    }
    
    // MARK: - Total Calculation
    
    private func updateTotal() {
        let unitPrice: Int
        if ticketTypes[ticketTypeIndex] == "VIP" {
            unitPrice = eventData?.vipPrice ?? basePrice
        } else {
            unitPrice = basePrice
        }
        let total = unitPrice * numberOfTickets
        totalLabel.text = "₹ \(total)"

        // Update payment button title to show the actual amount
        if total == 0 {
            confirmBookingButton.setTitle("Get Free Ticket", for: .normal)
        } else {
            confirmBookingButton.setTitle("Pay ₹\(total)", for: .normal)
        }
    }
    
    // MARK: - Actions
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Confirm / Pay Action
    // ─────────────────────────────────────────────────────────────────────────

    @IBAction func confirmBookingTapped(_ sender: UIButton) {
        guard let event = eventData, let eventId = event.id else { return }

        // 1. Read and clamp numberOfTickets from text field
        if let text = numberOfTicketsTextField.text, let number = Int(text), number >= 1 {
            let maxAllowed = currentAvailableTickets
            numberOfTickets = maxAllowed < Int.max ? min(number, maxAllowed) : number
        }
        numberOfTicketsTextField.resignFirstResponder()

        // 2. Calculate total
        let selectedTicketType = ticketTypes[ticketTypeIndex]
        let unitPrice: Int     = selectedTicketType == "VIP" ? (eventData?.vipPrice ?? basePrice) : basePrice
        let total              = unitPrice * numberOfTickets

        // 3. Free ticket — bypass Cashfree, create booking directly as "paid"
        if total == 0 {
            confirmFreeBooking(event: event, eventId: eventId,
                               ticketType: selectedTicketType, total: total)
            return
        }

        // 4. Paid ticket — create Cashfree order on backend, then open checkout
        showLoading("Initiating payment...")

        Task {
            do {
                let orderResponse = try await PaymentService.shared.createOrder(
                    amountInRupees: total,
                    eventId:        eventId,
                    numberOfTickets: numberOfTickets,
                    ticketType:     selectedTicketType
                )

                await MainActor.run {
                    hideLoading()

                    self.pendingPayload = PendingBookingPayload(
                        eventId:          eventId,
                        eventTitle:       event.title,
                        ticketType:       selectedTicketType,
                        numberOfTickets:  self.numberOfTickets,
                        totalPrice:       total,
                        cashfreeOrderId:  orderResponse.orderId,
                        paymentSessionId: orderResponse.paymentSessionId
                    )

                    self.openCashfreeCheckout(
                        orderId:          orderResponse.orderId,
                        paymentSessionId: orderResponse.paymentSessionId
                    )
                }

            } catch {
                await MainActor.run {
                    hideLoading()
                    let alert = UIAlertController(
                        title:   "Payment Error",
                        message: error.localizedDescription,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }

    /// Opens the Cashfree Web Checkout sheet using the server-created order session.
    private func openCashfreeCheckout(orderId: String, paymentSessionId: String) {
        do {
            let session = try CFSession.CFSessionBuilder()
                .setOrderID(orderId)
                .setPaymentSessionId(paymentSessionId)
                .setEnvironment(kCashfreeEnvironment)
                .build()

            let webCheckoutPayment = try CFWebCheckoutPayment.CFWebCheckoutPaymentBuilder()
                .setSession(session)
                .build()

            try cashfreePGService.doPayment(webCheckoutPayment, viewController: self)
        } catch {
            pendingPayload = nil
            showAlert(
                title: "Payment Error",
                message: error.localizedDescription
            )
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Free Booking (price = 0)
    // ─────────────────────────────────────────────────────────────────────────

    /// For free events (ticket price = ₹0) we skip Cashfree entirely
    /// and insert the booking directly with payment_status = "paid".
    private func confirmFreeBooking(
        event: SupaEvent, eventId: UUID, ticketType: String, total: Int
    ) {
        showLoading("Confirming booking...")

        Task {
            do {
                guard let user = SupabaseManager.shared.client.auth.currentUser else {
                    throw NSError(domain: "TicketBooking", code: 401,
                                  userInfo: [NSLocalizedDescriptionKey: "No user logged in"])
                }

                let booking = SupaBooking(
                    id:                  nil,
                    userId:              user.id,
                    eventId:             eventId,
                    ticketType:          ticketType,
                    numberOfTickets:     numberOfTickets,
                    totalPrice:          total,
                    bookingDate:         nil,
                    event:               nil,
                    paymentStatus:       "paid",
                    paymentOrderId:      nil,
                    paymentId:           "FREE",
                    paymentSignature:    nil
                )

                _ = try await SupabaseManager.shared.createBooking(booking: booking)

                try await SupabaseManager.shared.decrementAvailableTickets(
                    eventId:    eventId,
                    ticketType: ticketType,
                    count:      numberOfTickets
                )

                // Insert in-app notification
                try? await SupabaseManager.shared.createNotification(
                    title:   "Booking Confirmed 🎉",
                    message: "Your free \(ticketType) ticket for \(event.title) is confirmed!",
                    type:    "booking",
                    eventId: eventId
                )

                await MainActor.run {
                    hideLoading()
                    showTicketBookedNotification(eventName: event.title, ticketCount: numberOfTickets)
                    showBookingSuccessAlert(ticketType: ticketType, total: total, paymentId: "Free Ticket")
                }

            } catch {
                await MainActor.run {
                    hideLoading()
                    showAlert(title: "Error", message: error.localizedDescription)
                }
            }
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MARK: - Shared Success Alert
    // ─────────────────────────────────────────────────────────────────────────

    private func showBookingSuccessAlert(ticketType: String, total: Int, paymentId: String) {
        let priceText = total == 0 ? "Free" : "₹\(total)"
        let message   = "\(pendingPayload?.numberOfTickets ?? numberOfTickets) \(ticketType) ticket(s) • \(priceText)\nPayment ID: \(paymentId)"

        let alert = UIAlertController(
            title:          "Booking Confirmed! 🎉",
            message:        message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "View Bookings", style: .default) { [weak self] _ in
            if let bookedVC = self?.storyboard?.instantiateViewController(withIdentifier: "BookedEvents-01-ID") {
                self?.navigationController?.pushViewController(bookedVC, animated: true)
            }
        })
        alert.addAction(UIAlertAction(title: "OK", style: .cancel) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    // MARK: - Push Notification (local)

    private func showTicketBookedNotification(eventName: String, ticketCount: Int) {
        guard UserDefaults.standard.bool(forKey: "pushNotificationsEnabled") else { return }

        let content       = UNMutableNotificationContent()
        content.title     = "🎉 Booking Confirmed!"
        content.body      = "Your \(ticketCount) ticket(s) for \(eventName) have been confirmed."
        content.sound     = .default
        content.badge     = 1

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request  = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - CFResponseDelegate (Cashfree)
// ─────────────────────────────────────────────────────────────────────────────

extension TicketBookingViewController: CFResponseDelegate {

    /// Called by the Cashfree SDK after checkout — verify payment server-side
    /// before creating any booking record.
    func verifyPayment(order_id: String) {
        guard let payload = pendingPayload else { return }

        showLoading("Confirming booking...")

        Task {
            do {
                let verified = try await PaymentService.shared.verifyPayment(
                    orderId:         order_id,
                    eventId:         payload.eventId,
                    ticketType:      payload.ticketType,
                    numberOfTickets: payload.numberOfTickets,
                    totalPrice:      payload.totalPrice
                )

                await MainActor.run {
                    hideLoading()
                    let savedPayload = self.pendingPayload
                    self.pendingPayload = nil

                    self.showTicketBookedNotification(
                        eventName:   savedPayload?.eventTitle ?? payload.eventTitle,
                        ticketCount: payload.numberOfTickets
                    )

                    self.showBookingSuccessAlert(
                        ticketType: payload.ticketType,
                        total:      payload.totalPrice,
                        paymentId:  verified.paymentId
                    )
                }

            } catch {
                await MainActor.run {
                    hideLoading()
                    let alert = UIAlertController(
                        title:          "Verification Issue",
                        message:        "Your payment for order \(order_id) could not be confirmed automatically. If money was deducted, contact HappnIn support with this Order ID and we will resolve it immediately.",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }

    /// Called when Cashfree checkout fails or the user cancels.
    func onError(_ error: CFErrorResponse, order_id: String) {
        pendingPayload = nil
        hideLoading()

        let message = error.message ?? "Payment could not be processed."
        let lowerMessage = message.lowercased()

        // Don't alert on user-initiated cancellation
        if lowerMessage.contains("cancel") || lowerMessage.contains("dismiss") ||
           lowerMessage.contains("back") || lowerMessage.contains("closed") {
            return
        }

        let alert = UIAlertController(
            title:          error.status ?? "Payment Failed",
            message:        message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Try Again", style: .default))
        present(alert, animated: true)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - UIPickerViewDelegate & DataSource
// ─────────────────────────────────────────────────────────────────────────────

extension TicketBookingViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        ticketTypes.count
    }
    
    func pickerView(_ pickerView: UIPickerView,
                    attributedTitleForRow row: Int,
                    forComponent component: Int) -> NSAttributedString? {
        let typeStr = ticketTypes[row]
        let available: Int = typeStr == "VIP"
            ? (eventData?.vipAvailableTickets ?? 0)
            : (eventData?.availableTickets ?? 0)

        let text: String
        let attributes: [NSAttributedString.Key: Any]

        if available <= 0 {
            text       = "\(typeStr) (Sold Out)"
            attributes = [.foregroundColor: UIColor.lightGray]
        } else {
            text       = typeStr
            attributes = [.foregroundColor: UIColor.black]
        }
        return NSAttributedString(string: text, attributes: attributes)
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let typeStr = ticketTypes[row]
        let available: Int = typeStr == "VIP"
            ? (eventData?.vipAvailableTickets ?? 0)
            : (eventData?.availableTickets ?? 0)
        
        if available <= 0 {
            pickerView.selectRow(ticketTypeIndex, inComponent: 0, animated: true)
            return
        }
        
        ticketTypeIndex         = row
        ticketTypeTextField.text = ticketTypes[ticketTypeIndex]
        updateTotal()

        let availableToBuy = currentAvailableTickets
        let updatedTypeStr  = ticketTypes[ticketTypeIndex]
        if availableToBuy < Int.max {
            numTicketsLabel?.text = availableToBuy > 0
                ? "Number of Tickets (\(availableToBuy) \(updatedTypeStr) available)"
                : "Number of Tickets (\(updatedTypeStr) Sold Out)"
            if numberOfTickets > availableToBuy {
                numberOfTickets = max(1, availableToBuy)
                numberOfTicketsTextField.text = "\(numberOfTickets)"
                updateTotal()
            }
        } else {
            numTicketsLabel?.text = "Number of Tickets"
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - UITextFieldDelegate
// ─────────────────────────────────────────────────────────────────────────────

extension TicketBookingViewController: UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField === ticketTypeTextField {
            ticketTypePicker.selectRow(ticketTypeIndex, inComponent: 0, animated: false)
        }
        return true
    }
    
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {

        if textField === ticketTypeTextField { return false }

        if textField === numberOfTicketsTextField {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet      = CharacterSet(charactersIn: string)

            let currentText          = textField.text ?? ""
            guard let stringRange    = Range(range, in: currentText) else { return false }
            let updatedText          = currentText.replacingCharacters(in: stringRange, with: string)

            let maxAllowed = currentAvailableTickets
            if maxAllowed < Int.max, let number = Int(updatedText), number > maxAllowed {
                return false
            }

            if string.isEmpty { return true }
            return allowedCharacters.isSuperset(of: characterSet)
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField === numberOfTicketsTextField {
            let maxAllowed = currentAvailableTickets
            let cap        = maxAllowed < Int.max ? maxAllowed : Int.max
            if let text = textField.text, let number = Int(text), number >= 1, number <= cap {
                numberOfTickets = number
            } else if textField.text?.isEmpty == true {
                numberOfTickets = 1
                textField.text  = "1"
            } else {
                textField.text = "\(numberOfTickets)"
            }
            updateTotal()
        }
    }
}

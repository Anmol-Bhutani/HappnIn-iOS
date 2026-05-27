import UIKit
import Supabase

protocol EditEventDelegate: AnyObject {
    func didUpdateEvent(_ event: SupaEvent)
}

class EditEventViewController: UIViewController {

    private let purple  = UIColor(red: 0.69, green: 0.22, blue: 0.95, alpha: 1)
    private let bgColor = UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1)

    weak var delegate: EditEventDelegate?
    var eventData: SupaEvent?
    private var selectedImage: UIImage?
    private var isFoodIncluded = false
    private var hasVip = false
    private let datePicker     = UIDatePicker()
    private let categoryPicker = UIPickerView()
    private let categories = ["Music","Sports","Art & Craft","Food & Drink",
                               "Tech","Comedy","Theatre","Fitness","Business","Other"]

    // Fixed header
    private let headerView = UIView()
    private let backButton  = UIButton(type: .system)
    private let titleLabel  = UILabel()
    // Scrollable body
    private let scrollView  = UIScrollView()
    private let contentStack: UIStackView = {
        let s = UIStackView(); s.axis = .vertical; s.spacing = 20
        s.translatesAutoresizingMaskIntoConstraints = false; return s
    }()
    // Fields
    private let eventTitleField   = UITextField()
    private let dateTimeField     = UITextField()
    private let locationField     = UITextField()
    private let categoryField     = UITextField()
    private let guestNameField    = UITextField()
    private let durationField     = UITextField()
    private let instructionsField = UITextField()
    private let regularPriceField   = UITextField()
    private let vipPriceField       = UITextField()
    private let regularTicketsField = UITextField()
    private let vipTicketsField     = UITextField()
    private let descriptionView: UITextView = {
        let tv = UITextView()
        tv.font = .systemFont(ofSize: 16); tv.textColor = .black
        tv.text = ""
        tv.layer.cornerRadius = 12; tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor(white: 0.87, alpha: 1).cgColor
        tv.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        tv.isScrollEnabled = false; tv.backgroundColor = .white
        tv.translatesAutoresizingMaskIntoConstraints = false; return tv
    }()
    private let descriptionPlaceholder: UILabel = {
        let l = UILabel()
        l.text = "Enter event description"
        l.font = .systemFont(ofSize: 16)
        l.textColor = UIColor(white: 0.75, alpha: 1)
        l.numberOfLines = 0
        l.isUserInteractionEnabled = false
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    // Ticket / food toggles
    private let vipSwitch         = UISwitch()
    private let vipPriceContainer = UIView()
    private let vipDivider        = UIView()
    private let foodSwitch        = UISwitch()
    // Poster
    private let posterImageView   = UIImageView()
    private let uploadButton      = UIButton(type: .custom)
    // Fixed footer
    private let footerView  = UIView()
    private let saveButton  = UIButton(type: .custom)

    // MARK: – Lifecycle
    override func loadView() {
        super.loadView()
        view.backgroundColor = bgColor
        buildHeader()
        buildFooter()
        buildScroll()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        populateFields()
        setupKeyboardObservers()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: – Header
    private func buildHeader() {
        headerView.backgroundColor = bgColor
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        let cfg = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        backButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: cfg), for: .normal)
        backButton.tintColor = .black; backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        headerView.addSubview(backButton)
        titleLabel.text = "Edit Event"; titleLabel.font = .boldSystemFont(ofSize: 30)
        titleLabel.textColor = .black; titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backButton.topAnchor.constraint(equalTo: headerView.topAnchor),
            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -10),
        ])
    }

    // MARK: – Footer
    private func buildFooter() {
        footerView.backgroundColor = bgColor
        footerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(footerView)
        let sep = UIView(); sep.backgroundColor = .clear
        sep.translatesAutoresizingMaskIntoConstraints = false; footerView.addSubview(sep)
        saveButton.setTitle("Save Event", for: .normal)
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.layer.cornerRadius = 25; saveButton.clipsToBounds = true
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveEventTapped), for: .touchUpInside)
        saveButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1)
        footerView.addSubview(saveButton)
        NSLayoutConstraint.activate([
            footerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            footerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sep.topAnchor.constraint(equalTo: footerView.topAnchor),
            sep.leadingAnchor.constraint(equalTo: footerView.leadingAnchor),
            sep.trailingAnchor.constraint(equalTo: footerView.trailingAnchor),
            sep.heightAnchor.constraint(equalToConstant: 0.5),
            saveButton.topAnchor.constraint(equalTo: footerView.topAnchor, constant: 12),
            saveButton.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 40),
            saveButton.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -40),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: footerView.bottomAnchor, constant: -12),
        ])
    }

    // MARK: – Scroll body
    private func buildScroll() {
        scrollView.alwaysBounceVertical = true; scrollView.showsVerticalScrollIndicator = false
        scrollView.backgroundColor = .clear; scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView); scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerView.topAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),
        ])
        buildPosterSection()
        styleFields()
        wirePickers()
        contentStack.addArrangedSubview(buildDetailsCard())
        contentStack.addArrangedSubview(buildTicketCard())
        contentStack.addArrangedSubview(buildFoodCard())
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKB))
        tap.cancelsTouchesInView = false; view.addGestureRecognizer(tap)
        descriptionView.delegate = self
        vipSwitch.addTarget(self, action: #selector(vipSwitchChanged(_:)), for: .valueChanged)
        foodSwitch.addTarget(self, action: #selector(foodSwitchChanged(_:)), for: .valueChanged)
        uploadButton.addTarget(self, action: #selector(uploadTapped), for: .touchUpInside)
    }

    // MARK: – Poster upload section
    private func buildPosterSection() {
        let wrapper = UIView(); wrapper.translatesAutoresizingMaskIntoConstraints = false
        let secLbl = makeSectionLabel("EVENT POSTER")
        uploadButton.backgroundColor = .white; uploadButton.layer.cornerRadius = 16
        uploadButton.layer.borderWidth = 1.5
        uploadButton.layer.borderColor = UIColor(white: 0.88, alpha: 1).cgColor
        uploadButton.translatesAutoresizingMaskIntoConstraints = false
        let cfg = UIImage.SymbolConfiguration(pointSize: 28, weight: .light)
        let camIV = UIImageView(image: UIImage(systemName: "camera.fill", withConfiguration: cfg))
        camIV.tintColor = UIColor(white: 0.70, alpha: 1); camIV.contentMode = .scaleAspectFit
        camIV.isUserInteractionEnabled = false; camIV.translatesAutoresizingMaskIntoConstraints = false
        let upLbl = makeLabel("Tap to change event poster", 14, .regular, UIColor(white: 0.55, alpha: 1))
        upLbl.textAlignment = .center; upLbl.isUserInteractionEnabled = false
        let subLbl = makeLabel("JPG or PNG", 12, .regular, UIColor(white: 0.70, alpha: 1))
        subLbl.textAlignment = .center; subLbl.isUserInteractionEnabled = false
        posterImageView.contentMode = .scaleAspectFill; posterImageView.clipsToBounds = true
        posterImageView.layer.cornerRadius = 16; posterImageView.isHidden = true
        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        uploadButton.addSubview(camIV); uploadButton.addSubview(upLbl)
        uploadButton.addSubview(subLbl); uploadButton.addSubview(posterImageView)
        wrapper.addSubview(secLbl); wrapper.addSubview(uploadButton)
        NSLayoutConstraint.activate([
            secLbl.topAnchor.constraint(equalTo: wrapper.topAnchor),
            secLbl.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            uploadButton.topAnchor.constraint(equalTo: secLbl.bottomAnchor, constant: 8),
            uploadButton.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            uploadButton.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            uploadButton.heightAnchor.constraint(equalToConstant: 155),
            uploadButton.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),
            posterImageView.topAnchor.constraint(equalTo: uploadButton.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: uploadButton.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: uploadButton.trailingAnchor),
            posterImageView.bottomAnchor.constraint(equalTo: uploadButton.bottomAnchor),
            camIV.centerXAnchor.constraint(equalTo: uploadButton.centerXAnchor),
            camIV.centerYAnchor.constraint(equalTo: uploadButton.centerYAnchor, constant: -22),
            camIV.widthAnchor.constraint(equalToConstant: 36),
            camIV.heightAnchor.constraint(equalToConstant: 36),
            upLbl.topAnchor.constraint(equalTo: camIV.bottomAnchor, constant: 8),
            upLbl.centerXAnchor.constraint(equalTo: uploadButton.centerXAnchor),
            subLbl.topAnchor.constraint(equalTo: upLbl.bottomAnchor, constant: 4),
            subLbl.centerXAnchor.constraint(equalTo: uploadButton.centerXAnchor),
        ])
        contentStack.addArrangedSubview(wrapper)
    }

    // MARK: – Event Details card
    private func buildDetailsCard() -> UIView {
        let card = makeCard()
        let hdr  = makeSectionLabel("EVENT DETAILS")
        let div  = makeDivider()
        card.addSubview(hdr); card.addSubview(div)
        NSLayoutConstraint.activate([
            hdr.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            hdr.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            div.topAnchor.constraint(equalTo: hdr.bottomAnchor, constant: 12),
            div.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            div.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            div.heightAnchor.constraint(equalToConstant: 1),
        ])
        let rows: [(String, UITextField, String)] = [
            ("Event Title",         eventTitleField,   "e.g. Summer Music Festival"),
            ("Date and Time",       dateTimeField,     "Select date & time"),
            ("Location",            locationField,     "e.g. New Delhi"),
            ("Category",            categoryField,     "Select category"),
            ("Guest / Artist Name", guestNameField,    "e.g. DJ Snake"),
            ("Duration",            durationField,     "e.g. 3 Hours"),
            ("Special Instructions",instructionsField, "e.g. No outside food"),
        ]
        var prevBot = div.bottomAnchor
        for (i, (lt, f, ph)) in rows.enumerated() {
            let row = makeFieldRow(lt, f, ph)
            card.addSubview(row)
            NSLayoutConstraint.activate([
                row.topAnchor.constraint(equalTo: prevBot, constant: i == 0 ? 16 : 14),
                row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
                row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            ])
            prevBot = row.bottomAnchor
        }
        let descRow = makeDescRow()
        card.addSubview(descRow)
        NSLayoutConstraint.activate([
            descRow.topAnchor.constraint(equalTo: prevBot, constant: 14),
            descRow.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            descRow.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            descRow.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
        ])
        return card
    }

    // MARK: – Ticket Options card
    private func buildTicketCard() -> UIView {
        let card = makeCard()
        let hdr  = makeSectionLabel("TICKET OPTIONS")
        let d1   = makeDivider()
        // Regular price
        let regLbl = makeLabel("Regular Ticket Price (₹)", 15, .medium, UIColor(white: 0.2, alpha: 1))
        regularPriceField.placeholder = "e.g. 500"; regularPriceField.keyboardType = .numberPad
        regularPriceField.translatesAutoresizingMaskIntoConstraints = false
        // Regular tickets count
        let regTicketsLbl = makeLabel("Total Regular Tickets Available", 15, .medium, UIColor(white: 0.2, alpha: 1))
        regularTicketsField.placeholder = "e.g. 500"; regularTicketsField.keyboardType = .numberPad
        regularTicketsField.translatesAutoresizingMaskIntoConstraints = false
        let d2 = makeDivider()
        // VIP toggle row
        let vipTitleLbl = makeLabel("Include VIP Tickets", 15, .medium, UIColor(white: 0.2, alpha: 1))
        let vipSubLbl   = makeLabel("Offer a VIP tier with a separate price", 12, .regular, UIColor(white: 0.55, alpha: 1))
        vipSwitch.onTintColor = purple; vipSwitch.translatesAutoresizingMaskIntoConstraints = false
        let toggleRow = UIView(); toggleRow.translatesAutoresizingMaskIntoConstraints = false
        for v in [vipTitleLbl, vipSubLbl, vipSwitch] as [UIView] { toggleRow.addSubview(v) }
        NSLayoutConstraint.activate([
            vipTitleLbl.topAnchor.constraint(equalTo: toggleRow.topAnchor, constant: 4),
            vipTitleLbl.leadingAnchor.constraint(equalTo: toggleRow.leadingAnchor),
            vipTitleLbl.trailingAnchor.constraint(lessThanOrEqualTo: vipSwitch.leadingAnchor, constant: -8),
            vipSubLbl.topAnchor.constraint(equalTo: vipTitleLbl.bottomAnchor, constant: 2),
            vipSubLbl.leadingAnchor.constraint(equalTo: toggleRow.leadingAnchor),
            vipSubLbl.trailingAnchor.constraint(lessThanOrEqualTo: vipSwitch.leadingAnchor, constant: -8),
            vipSubLbl.bottomAnchor.constraint(equalTo: toggleRow.bottomAnchor, constant: -4),
            vipSwitch.centerYAnchor.constraint(equalTo: toggleRow.centerYAnchor),
            vipSwitch.trailingAnchor.constraint(equalTo: toggleRow.trailingAnchor),
        ])
        vipDivider.backgroundColor = UIColor(white: 0.92, alpha: 1)
        vipDivider.translatesAutoresizingMaskIntoConstraints = false
        vipDivider.isHidden = true
        let d3 = vipDivider
        // VIP price + count container (hidden by default)
        vipPriceContainer.isHidden = true; vipPriceContainer.alpha = 0
        vipPriceContainer.translatesAutoresizingMaskIntoConstraints = false
        let vpLbl = makeLabel("VIP Ticket Price (₹)", 15, .medium, purple)
        vipPriceField.placeholder = "e.g. 1500"; vipPriceField.keyboardType = .numberPad
        vipPriceField.translatesAutoresizingMaskIntoConstraints = false
        let vipTicketsSep = makeDivider()
        let vipTicketsLbl = makeLabel("Total VIP Tickets Available", 15, .medium, purple)
        vipTicketsField.placeholder = "e.g. 100"; vipTicketsField.keyboardType = .numberPad
        vipTicketsField.translatesAutoresizingMaskIntoConstraints = false
        for v in [vpLbl, vipPriceField, vipTicketsSep, vipTicketsLbl, vipTicketsField] as [UIView] {
            v.translatesAutoresizingMaskIntoConstraints = false
            vipPriceContainer.addSubview(v)
        }
        NSLayoutConstraint.activate([
            vpLbl.topAnchor.constraint(equalTo: vipPriceContainer.topAnchor),
            vpLbl.leadingAnchor.constraint(equalTo: vipPriceContainer.leadingAnchor),
            vpLbl.trailingAnchor.constraint(equalTo: vipPriceContainer.trailingAnchor),
            vipPriceField.topAnchor.constraint(equalTo: vpLbl.bottomAnchor, constant: 8),
            vipPriceField.leadingAnchor.constraint(equalTo: vipPriceContainer.leadingAnchor),
            vipPriceField.trailingAnchor.constraint(equalTo: vipPriceContainer.trailingAnchor),
            vipPriceField.heightAnchor.constraint(equalToConstant: 50),
            vipTicketsSep.topAnchor.constraint(equalTo: vipPriceField.bottomAnchor, constant: 14),
            vipTicketsSep.leadingAnchor.constraint(equalTo: vipPriceContainer.leadingAnchor),
            vipTicketsSep.trailingAnchor.constraint(equalTo: vipPriceContainer.trailingAnchor),
            vipTicketsSep.heightAnchor.constraint(equalToConstant: 1),
            vipTicketsLbl.topAnchor.constraint(equalTo: vipTicketsSep.bottomAnchor, constant: 14),
            vipTicketsLbl.leadingAnchor.constraint(equalTo: vipPriceContainer.leadingAnchor),
            vipTicketsLbl.trailingAnchor.constraint(equalTo: vipPriceContainer.trailingAnchor),
            vipTicketsField.topAnchor.constraint(equalTo: vipTicketsLbl.bottomAnchor, constant: 8),
            vipTicketsField.leadingAnchor.constraint(equalTo: vipPriceContainer.leadingAnchor),
            vipTicketsField.trailingAnchor.constraint(equalTo: vipPriceContainer.trailingAnchor),
            vipTicketsField.heightAnchor.constraint(equalToConstant: 50),
            vipTicketsField.bottomAnchor.constraint(equalTo: vipPriceContainer.bottomAnchor),
        ])
        for v in [hdr, d1, regLbl, regularPriceField, regTicketsLbl, regularTicketsField,
                  d2, toggleRow, d3, vipPriceContainer] as [UIView] {
            v.translatesAutoresizingMaskIntoConstraints = false; card.addSubview(v)
        }
        NSLayoutConstraint.activate([
            hdr.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            hdr.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            d1.topAnchor.constraint(equalTo: hdr.bottomAnchor, constant: 12),
            d1.leadingAnchor.constraint(equalTo: card.leadingAnchor), d1.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            d1.heightAnchor.constraint(equalToConstant: 1),
            regLbl.topAnchor.constraint(equalTo: d1.bottomAnchor, constant: 14),
            regLbl.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            regLbl.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            regularPriceField.topAnchor.constraint(equalTo: regLbl.bottomAnchor, constant: 8),
            regularPriceField.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            regularPriceField.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            regularPriceField.heightAnchor.constraint(equalToConstant: 50),
            regTicketsLbl.topAnchor.constraint(equalTo: regularPriceField.bottomAnchor, constant: 14),
            regTicketsLbl.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            regTicketsLbl.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            regularTicketsField.topAnchor.constraint(equalTo: regTicketsLbl.bottomAnchor, constant: 8),
            regularTicketsField.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            regularTicketsField.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            regularTicketsField.heightAnchor.constraint(equalToConstant: 50),
            d2.topAnchor.constraint(equalTo: regularTicketsField.bottomAnchor, constant: 16),
            d2.leadingAnchor.constraint(equalTo: card.leadingAnchor), d2.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            d2.heightAnchor.constraint(equalToConstant: 1),
            toggleRow.topAnchor.constraint(equalTo: d2.bottomAnchor, constant: 12),
            toggleRow.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            toggleRow.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            d3.topAnchor.constraint(equalTo: toggleRow.bottomAnchor, constant: 12),
            d3.leadingAnchor.constraint(equalTo: card.leadingAnchor), d3.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            d3.heightAnchor.constraint(equalToConstant: 1),
            vipPriceContainer.topAnchor.constraint(equalTo: d3.bottomAnchor, constant: 12),
            vipPriceContainer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            vipPriceContainer.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            vipPriceContainer.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
        ])
        return card
    }

    // MARK: – Food Options card
    private func buildFoodCard() -> UIView {
        let card = makeCard()
        let hdr  = makeSectionLabel("FOOD OPTIONS")
        let div  = makeDivider()
        let fLbl = makeLabel("Food Included", 15, .medium, UIColor(white: 0.2, alpha: 1))
        let fSub = makeLabel("Will food be provided at the event?", 12, .regular, UIColor(white: 0.55, alpha: 1))
        foodSwitch.onTintColor = purple; foodSwitch.translatesAutoresizingMaskIntoConstraints = false
        for v in [hdr, div, fLbl, fSub, foodSwitch] as [UIView] {
            v.translatesAutoresizingMaskIntoConstraints = false; card.addSubview(v)
        }
        NSLayoutConstraint.activate([
            hdr.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            hdr.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            div.topAnchor.constraint(equalTo: hdr.bottomAnchor, constant: 12),
            div.leadingAnchor.constraint(equalTo: card.leadingAnchor), div.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            div.heightAnchor.constraint(equalToConstant: 1),
            fLbl.topAnchor.constraint(equalTo: div.bottomAnchor, constant: 14),
            fLbl.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            fLbl.trailingAnchor.constraint(lessThanOrEqualTo: foodSwitch.leadingAnchor, constant: -8),
            fSub.topAnchor.constraint(equalTo: fLbl.bottomAnchor, constant: 3),
            fSub.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            fSub.trailingAnchor.constraint(lessThanOrEqualTo: foodSwitch.leadingAnchor, constant: -8),
            fSub.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            foodSwitch.centerYAnchor.constraint(equalTo: fLbl.bottomAnchor, constant: -6),
            foodSwitch.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
        ])
        return card
    }

    // MARK: – Factory helpers
    private func makeCard() -> UIView {
        let v = UIView(); v.backgroundColor = .white; v.layer.cornerRadius = 16
        v.layer.shadowColor = UIColor.black.withAlphaComponent(0.07).cgColor
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 8; v.layer.shadowOpacity = 1.0
        v.translatesAutoresizingMaskIntoConstraints = false; return v
    }
    private func makeDivider() -> UIView {
        let v = UIView(); v.backgroundColor = UIColor(white: 0.92, alpha: 1)
        v.translatesAutoresizingMaskIntoConstraints = false; return v
    }
    private func makeLabel(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight,
                            _ color: UIColor = UIColor(white: 0.2, alpha: 1)) -> UILabel {
        let l = UILabel(); l.text = text
        l.font = UIFont.systemFont(ofSize: size, weight: weight)
        l.textColor = color; l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false; return l
    }
    private func makeSectionLabel(_ text: String) -> UILabel {
        makeLabel(text, 11, .bold, purple)
    }
    private func makeFieldRow(_ labelText: String, _ field: UITextField, _ placeholder: String) -> UIView {
        let c = UIView(); c.translatesAutoresizingMaskIntoConstraints = false
        let l = makeLabel(labelText, 14, .medium, UIColor(white: 0.25, alpha: 1))
        field.placeholder = placeholder; field.translatesAutoresizingMaskIntoConstraints = false
        c.addSubview(l); c.addSubview(field)
        NSLayoutConstraint.activate([
            l.topAnchor.constraint(equalTo: c.topAnchor),
            l.leadingAnchor.constraint(equalTo: c.leadingAnchor),
            l.trailingAnchor.constraint(equalTo: c.trailingAnchor),
            field.topAnchor.constraint(equalTo: l.bottomAnchor, constant: 6),
            field.leadingAnchor.constraint(equalTo: c.leadingAnchor),
            field.trailingAnchor.constraint(equalTo: c.trailingAnchor),
            field.heightAnchor.constraint(equalToConstant: 50),
            field.bottomAnchor.constraint(equalTo: c.bottomAnchor),
        ]); return c
    }
    private func makeDescRow() -> UIView {
        let c = UIView(); c.translatesAutoresizingMaskIntoConstraints = false
        let l = makeLabel("Description", 14, .medium, UIColor(white: 0.25, alpha: 1))
        c.addSubview(l); c.addSubview(descriptionView); descriptionView.addSubview(descriptionPlaceholder)
        NSLayoutConstraint.activate([
            l.topAnchor.constraint(equalTo: c.topAnchor),
            l.leadingAnchor.constraint(equalTo: c.leadingAnchor),
            l.trailingAnchor.constraint(equalTo: c.trailingAnchor),
            descriptionView.topAnchor.constraint(equalTo: l.bottomAnchor, constant: 6),
            descriptionView.leadingAnchor.constraint(equalTo: c.leadingAnchor),
            descriptionView.trailingAnchor.constraint(equalTo: c.trailingAnchor),
            descriptionView.heightAnchor.constraint(greaterThanOrEqualToConstant: 100),
            descriptionView.bottomAnchor.constraint(equalTo: c.bottomAnchor),
            descriptionPlaceholder.topAnchor.constraint(equalTo: descriptionView.topAnchor, constant: 14),
            descriptionPlaceholder.leadingAnchor.constraint(equalTo: descriptionView.leadingAnchor, constant: 16),
            descriptionPlaceholder.trailingAnchor.constraint(equalTo: descriptionView.trailingAnchor, constant: -16),
        ]); return c
    }

    // MARK: – Field styling
    private func styleFields() {
        let all = [eventTitleField, dateTimeField, locationField, categoryField,
                   guestNameField, durationField, instructionsField,
                   regularPriceField, regularTicketsField, vipPriceField, vipTicketsField]
        for f in all {
            f.backgroundColor = .white; f.layer.cornerRadius = 12; f.layer.borderWidth = 1
            f.layer.borderColor = UIColor(white: 0.87, alpha: 1).cgColor
            f.font = .systemFont(ofSize: 16); f.delegate = self
            let lp = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
            let rp = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 50))
            f.leftView = lp; f.leftViewMode = .always
            f.rightView = rp; f.rightViewMode = .always
        }
        dateTimeField.tintColor = .clear; categoryField.tintColor = .clear
        eventTitleField.returnKeyType  = .next;  locationField.returnKeyType = .next
        guestNameField.returnKeyType   = .next;  durationField.returnKeyType = .next
        instructionsField.returnKeyType = .done
    }

    // MARK: – Pickers / toolbars
    private func wirePickers() {
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .wheels
        dateTimeField.inputView = datePicker
        dateTimeField.inputAccessoryView = makeDoneToolbar(#selector(dateDone))
        categoryPicker.delegate = self; categoryPicker.dataSource = self
        categoryField.inputView = categoryPicker
        categoryField.inputAccessoryView = makeDoneToolbar(#selector(categoryDone))
        regularPriceField.keyboardType   = .numberPad
        regularTicketsField.keyboardType = .numberPad
        vipPriceField.keyboardType       = .numberPad
        vipTicketsField.keyboardType     = .numberPad
    }
    private func makeDoneToolbar(_ action: Selector) -> UIToolbar {
        let tb = UIToolbar(); tb.sizeToFit()
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Done", style: .done, target: self, action: action)
        done.tintColor = purple; tb.setItems([flex, done], animated: false); return tb
    }

    // MARK: – Pre-populate with existing event data
    private func populateFields() {
        guard let event = eventData else { return }
        eventTitleField.text   = event.title
        locationField.text     = event.location
        guestNameField.text    = event.guestName
        durationField.text     = event.duration
        instructionsField.text = event.instructions
        categoryField.text     = event.category
        let fmt = DateFormatter(); fmt.dateFormat = "MMM dd, yyyy • HH:mm"
        if let d = event.date { datePicker.date = d; dateTimeField.text = fmt.string(from: d) }
        regularPriceField.text = "\(event.price)"
        if let total = event.totalTickets { regularTicketsField.text = "\(total)" }
        let vip = event.hasVip ?? false
        hasVip = vip; vipSwitch.isOn = vip
        if vip, let vp = event.vipPrice {
            vipPriceField.text = "\(vp)"
            if let vipTotal = event.vipTotalTickets { vipTicketsField.text = "\(vipTotal)" }
            vipPriceContainer.isHidden = false; vipPriceContainer.alpha = 1
            vipDivider.isHidden = false
        }
        let food = event.foodIncluded ?? false
        isFoodIncluded = food; foodSwitch.isOn = food
        let desc = event.description ?? ""
        descriptionView.text = desc
        descriptionPlaceholder.isHidden = !desc.isEmpty
        if let urlStr = event.imageURL, let url = URL(string: urlStr) {
            Task {
                if let data = try? Data(contentsOf: url), let img = UIImage(data: data) {
                    await MainActor.run {
                        self.posterImageView.image = img
                        self.posterImageView.isHidden = false
                        self.uploadButton.subviews.filter { !($0 is UIImageView) }.forEach { $0.isHidden = true }
                    }
                }
            }
        }
        if let cat = event.category, let idx = categories.firstIndex(of: cat) {
            categoryPicker.selectRow(idx, inComponent: 0, animated: false)
        }
    }

    // MARK: – Keyboard handling
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(kbShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(kbHide(_:)),
            name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    @objc private func kbShow(_ n: Notification) {
        guard let r = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scrollView.contentInset.bottom = r.height
        scrollView.verticalScrollIndicatorInsets.bottom = r.height
    }
    @objc private func kbHide(_ n: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    // MARK: – Actions
    @objc private func backTapped()    { navigationController?.popViewController(animated: true) }
    @objc private func dateDone() {
        let fmt = DateFormatter(); fmt.dateFormat = "MMM dd, yyyy • HH:mm"
        dateTimeField.text = fmt.string(from: datePicker.date)
        dateTimeField.resignFirstResponder()
    }
    @objc private func categoryDone() {
        categoryField.text = categories[categoryPicker.selectedRow(inComponent: 0)]
        categoryField.resignFirstResponder()
    }
    @objc private func dismissKB() { view.endEditing(true) }
    @objc private func vipSwitchChanged(_ s: UISwitch) {
        hasVip = s.isOn
        if s.isOn {
            vipPriceContainer.isHidden = false
            vipDivider.isHidden = false
        }
        UIView.animate(withDuration: 0.3, animations: {
            self.vipPriceContainer.alpha = s.isOn ? 1 : 0
        }, completion: { _ in
            if !s.isOn {
                self.vipPriceContainer.isHidden = true
                self.vipDivider.isHidden = true
            }
        })
    }
    @objc private func foodSwitchChanged(_ s: UISwitch) { isFoodIncluded = s.isOn }
    @objc private func uploadTapped() {
        let a = UIAlertController(title: "Change Event Poster", message: nil, preferredStyle: .actionSheet)
        a.addAction(UIAlertAction(title: "Camera",        style: .default) { [weak self] _ in self?.pickImage(.camera)       })
        a.addAction(UIAlertAction(title: "Photo Library", style: .default) { [weak self] _ in self?.pickImage(.photoLibrary) })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = a.popoverPresentationController { pop.sourceView = uploadButton; pop.sourceRect = uploadButton.bounds }
        present(a, animated: true)
    }
    private func pickImage(_ src: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(src) else { return }
        let p = UIImagePickerController()
        p.sourceType = src; p.delegate = self; p.allowsEditing = true; present(p, animated: true)
    }

    // MARK: – Save event
    @objc private func saveEventTapped() {
        view.endEditing(true)
        guard
            let title    = eventTitleField.text?.trimmingCharacters(in: .whitespaces), !title.isEmpty,
            let dateText = dateTimeField.text, !dateText.isEmpty,
            let loc      = locationField.text?.trimmingCharacters(in: .whitespaces), !loc.isEmpty,
            let cat      = categoryField.text?.trimmingCharacters(in: .whitespaces), !cat.isEmpty,
            let guest    = guestNameField.text?.trimmingCharacters(in: .whitespaces), !guest.isEmpty,
            let dur      = durationField.text?.trimmingCharacters(in: .whitespaces), !dur.isEmpty,
            let regTxt   = regularPriceField.text, !regTxt.isEmpty,
            let instruc  = instructionsField.text?.trimmingCharacters(in: .whitespaces), !instruc.isEmpty
        else { showAlert("Missing Fields", "Please fill in all required fields."); return }

        let descTxt = descriptionView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !descTxt.isEmpty else {
            showAlert("Missing Fields", "Please enter an event description."); return
        }
        let regPrice = Int(regTxt) ?? 0
        var vipPrice: Int? = nil
        if hasVip {
            guard let vt = vipPriceField.text, let vp = Int(vt), vp > 0 else {
                showAlert("VIP Price Required", "Please enter a valid VIP ticket price."); return
            }
            vipPrice = vp
        }
        // Validate and compute ticket counts
        guard let regTktTxt = regularTicketsField.text, let newRegTotal = Int(regTktTxt), newRegTotal > 0 else {
            showAlert("Ticket Count Required", "Please enter the total number of Regular tickets available.")
            return
        }
        let existingRegTotal = eventData?.totalTickets ?? newRegTotal
        let existingRegAvail = eventData?.availableTickets ?? newRegTotal
        let regSold = existingRegTotal - existingRegAvail
        guard newRegTotal >= regSold else {
            showAlert("Invalid Ticket Count", "Cannot set total Regular tickets below tickets already sold (\(regSold) sold)."); return
        }
        let newRegAvail = newRegTotal - regSold
        var newVipTotal: Int? = nil
        var newVipAvail: Int? = nil
        if hasVip {
            guard let vttxt = vipTicketsField.text, let nvt = Int(vttxt), nvt > 0 else {
                showAlert("VIP Ticket Count Required", "Please enter the total number of VIP tickets available.")
                return
            }
            let existingVipTotal = eventData?.vipTotalTickets ?? nvt
            let existingVipAvail = eventData?.vipAvailableTickets ?? nvt
            let vipSold = existingVipTotal - existingVipAvail
            guard nvt >= vipSold else {
                showAlert("Invalid VIP Ticket Count", "Cannot set total VIP tickets below tickets already sold (\(vipSold) sold)."); return
            }
            newVipTotal = nvt
            newVipAvail = nvt - vipSold
        }
        let loading = UIAlertController(title: nil, message: "Saving event…", preferredStyle: .alert)
        let ind = UIActivityIndicatorView(frame: CGRect(x: 10, y: 5, width: 50, height: 50))
        ind.hidesWhenStopped = true; ind.style = .medium; ind.startAnimating()
        loading.view.addSubview(ind); present(loading, animated: true)
        Task {
            do {
                guard let existing = eventData,
                      let user = SupabaseManager.shared.client.auth.currentUser else {
                    throw NSError(domain: "Auth", code: 401,
                                  userInfo: [NSLocalizedDescriptionKey: "Not logged in"])
                }
                var imageURL = existing.imageURL
                if let img = selectedImage, let data = img.jpegData(compressionQuality: 0.8) {
                    imageURL = try await SupabaseManager.shared.uploadImage(data: data,
                                                                            fileName: "\(UUID().uuidString).jpg")
                }
                let updated = SupaEvent(
                    id: existing.id, organiserId: user.id, title: title,
                    description: descTxt, date: datePicker.date, location: loc,
                    price: regPrice, imageURL: imageURL, category: cat,
                    duration: dur, instructions: instruc, foodIncluded: isFoodIncluded,
                    ticketType: hasVip ? "Regular,VIP" : "Regular",
                    guestName: guest, vipPrice: vipPrice, hasVip: hasVip,
                    totalTickets: newRegTotal, availableTickets: newRegAvail,
                    vipTotalTickets: newVipTotal, vipAvailableTickets: newVipAvail)
                let saved = try await SupabaseManager.shared.updateEvent(event: updated)
                await MainActor.run {
                    loading.dismiss(animated: true) {
                        self.delegate?.didUpdateEvent(saved)
                        let ok = UIAlertController(title: "Event Updated! ✅",
                                                   message: "\"\(title)\" has been saved.",
                                                   preferredStyle: .alert)
                        ok.addAction(UIAlertAction(title: "Done", style: .default) { [weak self] _ in
                            self?.navigationController?.popViewController(animated: true)
                        })
                        self.present(ok, animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    loading.dismiss(animated: true) { self.showAlert("Error", error.localizedDescription) }
                }
            }
        }
    }

    private func showAlert(_ title: String, _ message: String) {
        let a = UIAlertController(title: title, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default)); present(a, animated: true)
    }
}

// MARK: – UIPickerViewDelegate / DataSource
extension EditEventViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { categories.count }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? { categories[row] }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) { categoryField.text = categories[row] }
}

// MARK: – UITextFieldDelegate
extension EditEventViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case eventTitleField:   locationField.becomeFirstResponder()
        case locationField:     guestNameField.becomeFirstResponder()
        case guestNameField:    durationField.becomeFirstResponder()
        case durationField:     instructionsField.becomeFirstResponder()
        case instructionsField: descriptionView.becomeFirstResponder()
        default:                textField.resignFirstResponder()
        }
        return true
    }
}

// MARK: – UITextViewDelegate
extension EditEventViewController: UITextViewDelegate {
    func textViewDidChange(_ tv: UITextView) {
        descriptionPlaceholder.isHidden = !tv.text.isEmpty
    }
    func textViewDidEndEditing(_ tv: UITextView) {
        descriptionPlaceholder.isHidden = !tv.text.isEmpty
    }
}

// MARK: – UIImagePickerControllerDelegate
extension EditEventViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        selectedImage = (info[.editedImage] ?? info[.originalImage]) as? UIImage
        picker.dismiss(animated: true) {
            if let img = self.selectedImage {
                self.posterImageView.image = img
                self.posterImageView.isHidden = false
                self.uploadButton.subviews.filter { !($0 is UIImageView) }.forEach { $0.isHidden = true }
            }
        }
    }
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { picker.dismiss(animated: true) }
}

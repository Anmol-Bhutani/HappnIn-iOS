import UIKit

protocol FilterEventsDelegate: AnyObject {
    func didApplyFilters(dateRange: (start: Date?, end: Date?), priceRange: (min: Int, max: Int), categories: [String])
}

class FilterEventsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var previousMonthButton: UIButton!
    @IBOutlet weak var nextMonthButton: UIButton!
    @IBOutlet weak var monthYearLabel: UILabel!
    @IBOutlet weak var calendarCollectionView: UICollectionView!
    @IBOutlet weak var minPriceLabel: UILabel!
    @IBOutlet weak var maxPriceLabel: UILabel!
    @IBOutlet weak var priceSlider: UIView!
    @IBOutlet weak var musicButton: UIButton!
    @IBOutlet weak var artButton: UIButton!
    @IBOutlet weak var foodButton: UIButton!
    @IBOutlet weak var sportsButton: UIButton!
    @IBOutlet weak var resetButton: UIButton!
    @IBOutlet weak var applyFiltersButton: UIButton!
    
    // MARK: - Properties
    weak var delegate: FilterEventsDelegate?
    private var calendar = Calendar.current
    private var currentMonth = Date()
    private var daysInMonth: [Date?] = []
    private var selectedStartDate: Date?
    private var selectedEndDate: Date?
    private var minPrice: Int = 0
    private var maxPrice: Int = 10000
    private var selectedCategories: Set<String> = []
    private let categories = ["Music", "Sports", "Art & Craft", "Food & Drink",
                               "Tech", "Comedy", "Theatre", "Fitness", "Business", "Other"]
    private var categoryButtonViews: [UIButton] = []
    
    // Price slider components
    private var minPriceThumb: UIView!
    private var maxPriceThumb: UIView!
    private var sliderTrack: UIView!
    private var activeTrack: UIView!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        pinButtonsToBottom()
        setupUI()
        setupCalendar()
        setupPriceSlider()
        setupCategoryButtons()
        loadDaysForCurrentMonth()
    }
    
    /// Lifts the Reset / Apply Filters row out of the scroll view so it stays
    /// pinned to the bottom of the screen while all other content scrolls.
    private func pinButtonsToBottom() {
        guard let buttonsRow = resetButton.superview,
              let contentView = buttonsRow.superview,
              let scrollView = contentView.superview as? UIScrollView else { return }
        
        // Move the buttons row to the root view
        buttonsRow.removeFromSuperview()
        view.addSubview(buttonsRow)
        buttonsRow.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            buttonsRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonsRow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            buttonsRow.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        // Deactivate the storyboard constraint that pinned the scroll view to view.bottom
        for constraint in view.constraints {
            if constraint.secondItem === scrollView && constraint.secondAttribute == .bottom {
                constraint.isActive = false
                break
            }
        }
        
        // Pin the scroll view's bottom above the fixed buttons row
        scrollView.bottomAnchor.constraint(equalTo: buttonsRow.topAnchor, constant: -12).isActive = true
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        // Setup close button
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .black
        
        // Setup navigation buttons
        previousMonthButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        nextMonthButton.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        previousMonthButton.tintColor = .black
        nextMonthButton.tintColor = .black
        
        // Setup buttons
        resetButton.layer.cornerRadius = 25
        applyFiltersButton.layer.cornerRadius = 25
        applyFiltersButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        resetButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        
        // Storyboard category buttons are replaced by setupCategoryButtons()
        
        // Update price labels
        updatePriceLabels()
    }
    
    private func setupCalendar() {
        calendarCollectionView.delegate = self
        calendarCollectionView.dataSource = self
        calendarCollectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "CalendarCell")
        calendarCollectionView.register(UICollectionViewCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "HeaderCell")
        
        if let layout = calendarCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            let totalWidth = view.bounds.width - 80
            let cellWidth = totalWidth / 7
            layout.itemSize = CGSize(width: cellWidth, height: cellWidth)
            layout.minimumInteritemSpacing = 0
            layout.minimumLineSpacing = 8
            layout.headerReferenceSize = CGSize(width: totalWidth, height: 40)
        }
        
        updateMonthYearLabel()
    }
    
    private func setupPriceSlider() {
        // Create slider track
        sliderTrack = UIView()
        sliderTrack.backgroundColor = UIColor(white: 0.9, alpha: 1)
        sliderTrack.layer.cornerRadius = 2
        priceSlider.addSubview(sliderTrack)
        
        // Create active track
        activeTrack = UIView()
        activeTrack.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        activeTrack.layer.cornerRadius = 2
        priceSlider.addSubview(activeTrack)
        
        // Create min thumb
        minPriceThumb = UIView()
        minPriceThumb.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        minPriceThumb.layer.cornerRadius = 12
        minPriceThumb.layer.borderWidth = 3
        minPriceThumb.layer.borderColor = UIColor.white.cgColor
        priceSlider.addSubview(minPriceThumb)
        
        // Create max thumb
        maxPriceThumb = UIView()
        maxPriceThumb.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        maxPriceThumb.layer.cornerRadius = 12
        maxPriceThumb.layer.borderWidth = 3
        maxPriceThumb.layer.borderColor = UIColor.white.cgColor
        priceSlider.addSubview(maxPriceThumb)
        
        // Layout slider components
        DispatchQueue.main.async { [weak self] in
            self?.layoutSliderComponents()
        }
        
        // Add pan gestures
        let minPan = UIPanGestureRecognizer(target: self, action: #selector(handleMinThumbPan(_:)))
        minPriceThumb.addGestureRecognizer(minPan)
        
        let maxPan = UIPanGestureRecognizer(target: self, action: #selector(handleMaxThumbPan(_:)))
        maxPriceThumb.addGestureRecognizer(maxPan)
    }
    
    private func layoutSliderComponents() {
        let sliderWidth = priceSlider.bounds.width
        let sliderHeight = priceSlider.bounds.height
        
        // Layout track
        sliderTrack.frame = CGRect(x: 12, y: sliderHeight / 2 - 2, width: sliderWidth - 24, height: 4)
        
        // Calculate thumb positions
        let trackWidth = sliderTrack.bounds.width
        let minPosition = CGFloat(minPrice) / 10000.0 * trackWidth
        let maxPosition = CGFloat(maxPrice) / 10000.0 * trackWidth
        
        // Layout thumbs
        minPriceThumb.frame = CGRect(x: 12 + minPosition - 12, y: sliderHeight / 2 - 12, width: 24, height: 24)
        maxPriceThumb.frame = CGRect(x: 12 + maxPosition - 12, y: sliderHeight / 2 - 12, width: 24, height: 24)
        
        // Layout active track
        let activeX = minPriceThumb.center.x
        let activeWidth = maxPriceThumb.center.x - minPriceThumb.center.x
        activeTrack.frame = CGRect(x: activeX, y: sliderHeight / 2 - 2, width: activeWidth, height: 4)
    }
    
    /// Hides the 4 storyboard category buttons and builds a full 10-category
    /// 2-column grid programmatically, matching the Create Event screen.
    private func setupCategoryButtons() {
        guard let oldRow1 = musicButton.superview,
              let contentView = oldRow1.superview else { return }

        // Hide the original 2-row storyboard groups
        oldRow1.isHidden = true
        foodButton.superview?.isHidden = true

        // Find the "Category" section label to anchor below it
        guard let categoryLabel = contentView.subviews.first(where: {
            ($0 as? UILabel)?.text == "Category"
        }) as? UILabel else { return }

        // Container that holds all new category rows
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(container)
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            container.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 10)
        ])

        let cols = 2
        var prevRowView: UIView?
        var lastRowView: UIView?

        var idx = 0
        while idx < categories.count {
            let rowView = UIView()
            rowView.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(rowView)
            NSLayoutConstraint.activate([
                rowView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                rowView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                rowView.heightAnchor.constraint(equalToConstant: 50)
            ])
            if let prev = prevRowView {
                rowView.topAnchor.constraint(equalTo: prev.bottomAnchor, constant: 12).isActive = true
            } else {
                rowView.topAnchor.constraint(equalTo: container.topAnchor).isActive = true
            }
            prevRowView = rowView
            lastRowView = rowView

            var colButtons: [UIButton] = []
            for col in 0..<cols {
                guard idx < categories.count else { break }

                let btn = UIButton(type: .system)
                btn.translatesAutoresizingMaskIntoConstraints = false
                btn.setTitle(categories[idx], for: .normal)
                btn.tag = idx
                btn.layer.cornerRadius = 8
                btn.titleLabel?.font = .systemFont(ofSize: 16)
                btn.addTarget(self, action: #selector(categoryButtonTapped(_:)), for: .touchUpInside)
                updateCategoryButton(btn, selected: false)
                rowView.addSubview(btn)
                categoryButtonViews.append(btn)

                btn.topAnchor.constraint(equalTo: rowView.topAnchor).isActive = true
                btn.bottomAnchor.constraint(equalTo: rowView.bottomAnchor).isActive = true

                if let prev = colButtons.last {
                    btn.leadingAnchor.constraint(equalTo: prev.trailingAnchor, constant: 12).isActive = true
                    btn.widthAnchor.constraint(equalTo: prev.widthAnchor).isActive = true
                } else {
                    btn.leadingAnchor.constraint(equalTo: rowView.leadingAnchor).isActive = true
                }
                // Last column OR last category: pin to trailing
                if col == cols - 1 || idx == categories.count - 1 {
                    btn.trailingAnchor.constraint(equalTo: rowView.trailingAnchor).isActive = true
                }

                colButtons.append(btn)
                idx += 1
            }
        }

        if let last = lastRowView {
            last.bottomAnchor.constraint(equalTo: container.bottomAnchor).isActive = true
        }

        // Pin container's bottom to the content view's bottom (20pt padding).
        // This lets auto-layout derive the exact content view height — no hard-coded value needed.
        container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20).isActive = true

        // Remove the storyboard's fixed height constraint so it doesn't fight the above.
        for constraint in contentView.constraints
            where constraint.firstAttribute == .height && constraint.secondItem == nil {
            constraint.isActive = false
            break
        }
    }

    private func loadDaysForCurrentMonth() {
        daysInMonth.removeAll()
        
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else { return }
        guard let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else { return }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d"
        
        // Get the first day to display (start of the week containing the first day of month)
        var currentDate = monthFirstWeek.start
        
        // Calculate the last day to display
        let monthLastDay = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthInterval.start)!
        guard let monthLastWeek = calendar.dateInterval(of: .weekOfMonth, for: monthLastDay) else { return }
        let lastDate = monthLastWeek.end
        
        // Generate all days
        while currentDate < lastDate {
            let components = calendar.dateComponents([.month], from: currentDate)
            let currentMonthComponents = calendar.dateComponents([.month], from: currentMonth)
            
            if components.month == currentMonthComponents.month {
                daysInMonth.append(currentDate)
            } else {
                daysInMonth.append(nil)
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        calendarCollectionView.reloadData()
    }
    
    private func updateMonthYearLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        monthYearLabel.text = formatter.string(from: currentMonth)
    }
    
    private func updatePriceLabels() {
        minPriceLabel.text = "₹\(minPrice)"
        maxPriceLabel.text = "₹\(maxPrice)"
    }
    
    private func updateCategoryButton(_ button: UIButton, selected: Bool) {
        if selected {
            button.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = UIColor(white: 0.95, alpha: 1)
            button.setTitleColor(.black, for: .normal)
        }
    }
    
    // MARK: - Actions
    @IBAction func closeButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func previousMonthTapped(_ sender: UIButton) {
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        updateMonthYearLabel()
        loadDaysForCurrentMonth()
    }
    
    @IBAction func nextMonthTapped(_ sender: UIButton) {
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        updateMonthYearLabel()
        loadDaysForCurrentMonth()
    }
    
    @IBAction func categoryButtonTapped(_ sender: UIButton) {
        let category = categories[sender.tag]
        
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
            updateCategoryButton(sender, selected: false)
        } else {
            selectedCategories.insert(category)
            updateCategoryButton(sender, selected: true)
        }
    }
    
    @IBAction func resetButtonTapped(_ sender: UIButton) {
        // Reset all filters
        selectedStartDate = nil
        selectedEndDate = nil
        minPrice = 0
        maxPrice = 10000
        selectedCategories.removeAll()
        
        // Reset UI
        calendarCollectionView.reloadData()
        updatePriceLabels()
        layoutSliderComponents()
        
        for btn in categoryButtonViews {
            updateCategoryButton(btn, selected: false)
        }
    }
    
    @IBAction func applyFiltersButtonTapped(_ sender: UIButton) {
        delegate?.didApplyFilters(
            dateRange: (selectedStartDate, selectedEndDate),
            priceRange: (minPrice, maxPrice),
            categories: Array(selectedCategories)
        )
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func handleMinThumbPan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: priceSlider)
        let trackWidth = sliderTrack.bounds.width
        
        var newX = minPriceThumb.center.x + translation.x
        newX = max(sliderTrack.frame.minX, min(newX, maxPriceThumb.center.x - 24))
        
        let percentage = (newX - sliderTrack.frame.minX) / trackWidth
        minPrice = Int(percentage * 10000)
        
        minPriceThumb.center.x = newX
        updatePriceLabels()
        
        // Update active track
        activeTrack.frame.origin.x = minPriceThumb.center.x
        activeTrack.frame.size.width = maxPriceThumb.center.x - minPriceThumb.center.x
        
        gesture.setTranslation(.zero, in: priceSlider)
    }
    
    @objc private func handleMaxThumbPan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: priceSlider)
        let trackWidth = sliderTrack.bounds.width
        
        var newX = maxPriceThumb.center.x + translation.x
        newX = max(minPriceThumb.center.x + 24, min(newX, sliderTrack.frame.maxX))
        
        let percentage = (newX - sliderTrack.frame.minX) / trackWidth
        maxPrice = Int(percentage * 10000)
        
        maxPriceThumb.center.x = newX
        updatePriceLabels()
        
        // Update active track
        activeTrack.frame.size.width = maxPriceThumb.center.x - minPriceThumb.center.x
        
        gesture.setTranslation(.zero, in: priceSlider)
    }
}

// MARK: - UICollectionViewDataSource
extension FilterEventsViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return daysInMonth.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CalendarCell", for: indexPath)
        
        // Remove existing views
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.backgroundColor = .clear
        cell.layer.cornerRadius = 0
        
        guard let date = daysInMonth[indexPath.item] else {
            return cell
        }
        
        // Create day label
        let label = UILabel()
        label.frame = cell.contentView.bounds
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 16)
        
        let day = calendar.component(.day, from: date)
        label.text = "\(day)"
        
        // Check if date is selected
        let isStartDate = selectedStartDate != nil && calendar.isDate(date, inSameDayAs: selectedStartDate!)
        let isEndDate = selectedEndDate != nil && calendar.isDate(date, inSameDayAs: selectedEndDate!)
        let isInRange = isDateInSelectedRange(date)
        
        if isStartDate || isEndDate {
            cell.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
            label.textColor = .white
            cell.layer.cornerRadius = cell.bounds.width / 2
        } else if isInRange {
            cell.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 0.3)
            label.textColor = .black
        } else {
            label.textColor = .black
        }
        
        cell.contentView.addSubview(label)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "HeaderCell", for: indexPath)
        
        // Remove existing views
        header.subviews.forEach { $0.removeFromSuperview() }
        
        // Create weekday labels
        let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
        let cellWidth = (collectionView.bounds.width) / 7
        
        for (index, weekday) in weekdays.enumerated() {
            let label = UILabel()
            label.frame = CGRect(x: CGFloat(index) * cellWidth, y: 0, width: cellWidth, height: 40)
            label.text = weekday
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 14)
            label.textColor = .black
            header.addSubview(label)
        }
        
        return header
    }
    
    private func isDateInSelectedRange(_ date: Date) -> Bool {
        guard let start = selectedStartDate, let end = selectedEndDate else {
            return false
        }
        return date > start && date < end
    }
}

// MARK: - UICollectionViewDelegate
extension FilterEventsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let date = daysInMonth[indexPath.item] else { return }
        
        if selectedStartDate == nil {
            selectedStartDate = date
            selectedEndDate = nil
        } else if selectedEndDate == nil {
            if date < selectedStartDate! {
                selectedEndDate = selectedStartDate
                selectedStartDate = date
            } else {
                selectedEndDate = date
            }
        } else {
            selectedStartDate = date
            selectedEndDate = nil
        }
        
        collectionView.reloadData()
    }
}

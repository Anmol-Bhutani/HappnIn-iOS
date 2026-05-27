//
//  RequestPayoutViewController.swift
//  HappnIn
//

import UIKit

final class RequestPayoutViewController: UIViewController {

    private let appPurple = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)

    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = .black
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Request Payout"
        lbl.font = UIFont.boldSystemFont(ofSize: 30)
        lbl.textColor = .black
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let summaryCard = UIView()
    private let eventsStack = UIStackView()
    private let netAmountLabel = UILabel()
    private let statusLabel = UILabel()
    private let submitButton = UIButton(type: .system)
    private let bankButton = UIButton(type: .system)
    private let historyTitle = UILabel()
    private let historyStack = UIStackView()

    private var preview: PayoutPreview?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1)
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        reloadData()
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        summaryCard.backgroundColor = .white
        summaryCard.layer.cornerRadius = 16
        summaryCard.layer.shadowColor = appPurple.withAlphaComponent(0.12).cgColor
        summaryCard.layer.shadowOffset = CGSize(width: 0, height: 4)
        summaryCard.layer.shadowRadius = 12
        summaryCard.layer.shadowOpacity = 1
        summaryCard.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(summaryCard)

        let intro = UILabel()
        intro.text = "Amounts are calculated from your paid ticket sales. You cannot edit these numbers."
        intro.font = .systemFont(ofSize: 14)
        intro.textColor = .secondaryLabel
        intro.numberOfLines = 0
        intro.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(intro)

        eventsStack.axis = .vertical
        eventsStack.spacing = 8
        eventsStack.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(eventsStack)

        netAmountLabel.font = .boldSystemFont(ofSize: 28)
        netAmountLabel.textColor = appPurple
        netAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(netAmountLabel)

        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(statusLabel)

        bankButton.setTitle("Edit Bank Details", for: .normal)
        bankButton.setTitleColor(appPurple, for: .normal)
        bankButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        bankButton.translatesAutoresizingMaskIntoConstraints = false
        bankButton.addTarget(self, action: #selector(bankTapped), for: .touchUpInside)
        summaryCard.addSubview(bankButton)

        submitButton.setTitle("Submit Payout Request", for: .normal)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        submitButton.backgroundColor = appPurple
        submitButton.layer.cornerRadius = 25
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)
        contentView.addSubview(submitButton)

        historyTitle.text = "Payout History"
        historyTitle.font = .boldSystemFont(ofSize: 20)
        historyTitle.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(historyTitle)

        historyStack.axis = .vertical
        historyStack.spacing = 12
        historyStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(historyStack)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
            backButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            titleLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 20),

            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            summaryCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            summaryCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            summaryCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            intro.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 16),
            intro.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            intro.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -16),

            eventsStack.topAnchor.constraint(equalTo: intro.bottomAnchor, constant: 16),
            eventsStack.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            eventsStack.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -16),

            netAmountLabel.topAnchor.constraint(equalTo: eventsStack.bottomAnchor, constant: 20),
            netAmountLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),

            statusLabel.topAnchor.constraint(equalTo: netAmountLabel.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -16),

            bankButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            bankButton.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            bankButton.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16),

            submitButton.topAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: 20),
            submitButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
            submitButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            submitButton.heightAnchor.constraint(equalToConstant: 50),

            historyTitle.topAnchor.constraint(equalTo: submitButton.bottomAnchor, constant: 28),
            historyTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),

            historyStack.topAnchor.constraint(equalTo: historyTitle.bottomAnchor, constant: 12),
            historyStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            historyStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            historyStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
        ])
    }

    private func reloadData() {
        LoadingOverlay.shared.show(on: view)
        Task {
            defer { Task { @MainActor in LoadingOverlay.shared.hide() } }
            do {
                async let previewTask = SupabaseManager.shared.getPayoutPreview()
                async let historyTask = SupabaseManager.shared.fetchPayoutRequests()
                let (p, history) = try await (previewTask, historyTask)
                await MainActor.run {
                    self.preview = p
                    self.renderPreview(p)
                    self.renderHistory(history)
                }
            } catch {
                await MainActor.run {
                    showAlert("Error", error.localizedDescription)
                }
            }
        }
    }

    private func renderPreview(_ p: PayoutPreview) {
        eventsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if p.eventBreakdown.isEmpty {
            eventsStack.addArrangedSubview(makeLineLabel("No paid ticket sales yet."))
        } else {
            for item in p.eventBreakdown {
                eventsStack.addArrangedSubview(makeLineLabel(
                    "\(item.eventTitle)\n  \(item.ticketsSold) ticket(s) · ₹\(item.revenue)"
                ))
            }
        }

        netAmountLabel.text = "You receive: ₹\(p.netAmount)"

        var lines: [String] = []
        lines.append("Gross available: ₹\(p.availableGross)")
        lines.append("Platform fee (\(Int(p.commissionPercent))%): −₹\(p.commissionAmount)")
        if p.alreadyRequestedGross > 0 {
            lines.append("Already requested/paid: ₹\(p.alreadyRequestedGross) gross")
        }
        if !p.hasBankDetails {
            lines.append("⚠️ Add bank details before submitting.")
        }
        if p.hasPendingRequest {
            lines.append("⏳ You have a pending request under review.")
        }
        statusLabel.text = lines.joined(separator: "\n")

        submitButton.isEnabled = p.canSubmit
        submitButton.alpha = p.canSubmit ? 1 : 0.45
    }

    private func renderHistory(_ items: [SupaPayoutRequest]) {
        historyStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if items.isEmpty {
            historyStack.addArrangedSubview(makeLineLabel("No payout requests yet."))
            return
        }

        for item in items {
            let card = UIView()
            card.backgroundColor = .white
            card.layer.cornerRadius = 12
            card.translatesAutoresizingMaskIntoConstraints = false

            let ref = UILabel()
            ref.text = item.requestRef
            ref.font = .systemFont(ofSize: 13, weight: .semibold)
            ref.textColor = .secondaryLabel

            let amount = UILabel()
            amount.text = "₹\(item.netAmount)"
            amount.font = .boldSystemFont(ofSize: 20)
            amount.textColor = appPurple

            let status = UILabel()
            status.text = statusText(item)
            status.font = .systemFont(ofSize: 14)
            status.numberOfLines = 0

            let stack = UIStackView(arrangedSubviews: [ref, amount, status])
            stack.axis = .vertical
            stack.spacing = 4
            stack.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(stack)

            NSLayoutConstraint.activate([
                stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
                stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
                stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
                stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            ])
            historyStack.addArrangedSubview(card)
        }
    }

    private func statusText(_ item: SupaPayoutRequest) -> String {
        switch item.status {
        case "pending":  return "Status: Pending review"
        case "approved": return "Status: Approved — payment coming soon"
        case "paid":
            if let utr = item.utrReference, !utr.isEmpty {
                return "Status: Paid ✓  UTR: \(utr)"
            }
            return "Status: Paid ✓"
        case "rejected":
            if let note = item.adminNote, !note.isEmpty {
                return "Status: Declined — \(note)"
            }
            return "Status: Declined"
        default: return "Status: \(item.status)"
        }
    }

    private func makeLineLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 15)
        l.textColor = .label
        l.numberOfLines = 0
        return l
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func bankTapped() {
        navigationController?.pushViewController(OrganiserBankDetailsViewController(), animated: true)
    }

    @objc private func submitTapped() {
        guard preview?.canSubmit == true else { return }

        let alert = UIAlertController(
            title: "Submit payout request?",
            message: "Request ₹\(preview?.netAmount ?? 0)? HappnIn will review and transfer to your saved bank account.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Submit", style: .default) { [weak self] _ in
            self?.performSubmit()
        })
        present(alert, animated: true)
    }

    private func performSubmit() {
        LoadingOverlay.shared.show(message: "Submitting...", on: view)
        Task {
            defer { Task { @MainActor in LoadingOverlay.shared.hide() } }
            do {
                let result = try await SupabaseManager.shared.submitPayoutRequest()
                await MainActor.run {
                    showAlert(
                        "Request Submitted",
                        "Reference: \(result.requestRef)\nAmount: ₹\(result.netAmount)\n\nHappnIn will review your request. Check Payout History for updates."
                    ) { [weak self] in
                        self?.reloadData()
                    }
                }
            } catch {
                await MainActor.run {
                    showAlert("Could not submit", error.localizedDescription)
                }
            }
        }
    }

    private func showAlert(_ title: String, _ message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion?() })
        present(alert, animated: true)
    }
}

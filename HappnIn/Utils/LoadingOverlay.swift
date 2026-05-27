//
//  LoadingOverlay.swift
//  HappnIn
//
//  A reusable, professional loading overlay shown whenever data is fetched from Supabase.
//

import UIKit

final class LoadingOverlay {

    // MARK: - Singleton
    static let shared = LoadingOverlay()
    private init() {}

    // MARK: - Private Properties
    private var overlayView: UIView?

    // MARK: - Public API

    /// Show loading overlay on the given view (defaults to the key window).
    func show(message: String = "Loading...", on view: UIView? = nil) {
        guard overlayView == nil else { return } // already visible

        let targetView: UIView
        if let v = view {
            targetView = v
        } else if let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) {
            targetView = window
        } else {
            return
        }

        let overlay = UIView(frame: targetView.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        overlay.alpha = 0

        // Blur background
        let blur = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.frame = overlay.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.addSubview(blurView)

        // Card container
        let card = UIView()
        card.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.9)
        card.layer.cornerRadius = 20
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.15
        card.layer.shadowRadius = 16
        card.layer.shadowOffset = CGSize(width: 0, height: 4)
        card.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(card)

        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 140),
            card.heightAnchor.constraint(equalToConstant: 140)
        ])

        // Spinner
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0) // Brand purple
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        card.addSubview(spinner)

        // Label
        let label = UILabel()
        label.text = message
        label.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0 // Allow text to wrap if it's long
        label.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(label)

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: card.centerYAnchor, constant: -12),
            label.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 8),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -8),
            label.centerXAnchor.constraint(equalTo: card.centerXAnchor)
        ])

        targetView.addSubview(overlay)
        self.overlayView = overlay

        UIView.animate(withDuration: 0.25) {
            overlay.alpha = 1
        }
    }

    /// Hide and remove the loading overlay.
    func hide() {
        guard let overlay = overlayView else { return }
        UIView.animate(withDuration: 0.2, animations: {
            overlay.alpha = 0
        }) { _ in
            overlay.removeFromSuperview()
            self.overlayView = nil
        }
    }
}

// MARK: - UIViewController convenience extension
extension UIViewController {
    func showLoading(_ message: String = "Loading...") {
        LoadingOverlay.shared.show(message: message, on: view)
    }
    func hideLoading() { LoadingOverlay.shared.hide() }
}

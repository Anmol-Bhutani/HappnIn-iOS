//
//  OnboardingViewController.swift
//  HappnIn
//
//  Created by Anmol Bhutani on 21/11/25.
//

import UIKit

class OnboardingViewController: UIViewController {

    private var eventImageView: UIImageView!
    private var titleLabel1: UILabel!
    private var titleLabel2: UILabel!
    private var subtitleLabel: UILabel!
    private var nextButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        setupUI()
    }
    
    private func setupUI() {
        // Event Image
        eventImageView = UIImageView()
        eventImageView.contentMode = .scaleAspectFill
        eventImageView.layer.cornerRadius = 12
        eventImageView.clipsToBounds = true
        eventImageView.translatesAutoresizingMaskIntoConstraints = false
        
        if let onboardingImage = UIImage(named: "Concert") {
            eventImageView.image = onboardingImage
        } else {
            eventImageView.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 0.3)
        }
        view.addSubview(eventImageView)
        
        // Title Label 1 - "Discover Amazing"
        titleLabel1 = UILabel()
        titleLabel1.text = "Discover Amazing"
        titleLabel1.font = .boldSystemFont(ofSize: 36)
        titleLabel1.textColor = .black
        titleLabel1.textAlignment = .center
        titleLabel1.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel1)
        
        // Title Label 2 - "Events In Your City"
        titleLabel2 = UILabel()
        titleLabel2.text = "Events In Your City"
        titleLabel2.font = .boldSystemFont(ofSize: 36)
        titleLabel2.textColor = .black
        titleLabel2.textAlignment = .center
        titleLabel2.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel2)
        
        // Subtitle - ONE LINE ONLY
        subtitleLabel = UILabel()
        subtitleLabel.text = "The best events are being prepared for you"
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 1
        subtitleLabel.minimumScaleFactor = 0.5
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)
        
        // Next Button
        nextButton = UIButton(type: .system)
        nextButton.setTitle("Next", for: .normal)
        nextButton.setTitleColor(.white, for: .normal)
        nextButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        nextButton.backgroundColor = UIColor(red: 0.698, green: 0.224, blue: 0.949, alpha: 1.0)
        nextButton.layer.cornerRadius = 25
        nextButton.layer.masksToBounds = true
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
        view.addSubview(nextButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            // Event Image
            eventImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            eventImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            eventImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            eventImageView.heightAnchor.constraint(equalTo: eventImageView.widthAnchor, multiplier: 1.15),
            
            // Title 1
            titleLabel1.topAnchor.constraint(equalTo: eventImageView.bottomAnchor, constant: 30),
            titleLabel1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            titleLabel1.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            // Title 2
            titleLabel2.topAnchor.constraint(equalTo: titleLabel1.bottomAnchor, constant: 5),
            titleLabel2.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            titleLabel2.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            // Subtitle - ONE LINE
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel2.bottomAnchor, constant: 20),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Next Button
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -26),
            nextButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func nextButtonTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let roleSelectionVC = storyboard.instantiateViewController(withIdentifier: "RoleSelection")
        navigationController?.pushViewController(roleSelectionVC, animated: true)
    }
}


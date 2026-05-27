import UIKit

class PasswordResetSuccessViewController: UIViewController {
    
    @IBOutlet weak var continueButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func continueButtonTapped(_ sender: UIButton) {
        // Navigate back to Sign In screen
        // Find the SignIn view controller in the navigation stack and pop to it
        
        if let navigationController = self.navigationController {
            // Find the SignIn view controller in the navigation stack
            for viewController in navigationController.viewControllers {
                if viewController is SignInViewController {
                    navigationController.popToViewController(viewController, animated: true)
                    return
                }
            }
            
            // If SignIn is not found in stack, pop all to root
            navigationController.popToRootViewController(animated: true)
        } else {
            // If no navigation controller, dismiss modally
            dismiss(animated: true, completion: nil)
        }
    }
}

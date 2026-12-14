import UIKit

extension UIViewController {
    func dismissKeyboardWhenTappingOutsideInput() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboardFromTap))
        tapGesture.cancelsTouchesInView = false
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func dismissKeyboardFromTap() {
        view.endEditing(true)
    }
}

extension UIViewController: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        !(touch.view is UIControl)
    }
}

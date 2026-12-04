import UIKit
import SnapKit

final class PhotoViewerViewController: UIViewController {
    private let image: UIImage
    private let imageView = UIImageView()
    let closeButton : ButtonView = ButtonView(text: "X")

    init(image: UIImage) {
        self.image = image
        super.init(nibName: nil, bundle: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        imageView.image = image
        imageView.contentMode = .scaleAspectFit
        closeButton.buttonTapped = {
            self.dismiss(animated: true)
        }
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    private func setupLayout() {
        view.addSubview(imageView)
        view.addSubview(closeButton)
        
        imageView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        closeButton.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            $0.trailing.equalToSuperview().inset(16)
            $0.size.equalTo(40)
        }
    }
}

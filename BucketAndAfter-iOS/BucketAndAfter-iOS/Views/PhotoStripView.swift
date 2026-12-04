import UIKit
import SnapKit
import Then

final class PhotoStripView: UIView {
    var onSelectPhoto: ((Int) -> Void)?
    var onRemovePhoto: ((Int) -> Void)?

    private let scrollView = UIScrollView()
    private let stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = 8
        $0.alignment = .center
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayout()
    }
    private func setupLayout() {
        addSubview(scrollView)
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.addSubview(stackView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        stackView.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide)
            $0.height.equalTo(scrollView.frameLayoutGuide)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setImages(_ images: [UIImage], allowsRemoval: Bool) {
        stackView.arrangedSubviews.forEach {
            stackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for (index, image) in images.enumerated() {
            let tile = UIView()
            let thumbnail = UIImageView(image: image)
            thumbnail.contentMode = .scaleAspectFill
            thumbnail.clipsToBounds = true
            thumbnail.layer.cornerRadius = 8
            tile.addSubview(thumbnail)
            thumbnail.snp.makeConstraints { $0.edges.equalToSuperview() }

            let previewButton = UIButton(type: .custom)
            previewButton.addAction(UIAction { [weak self] _ in self?.onSelectPhoto?(index) }, for: .touchUpInside)
            tile.addSubview(previewButton)
            previewButton.snp.makeConstraints { $0.edges.equalToSuperview() }

            if allowsRemoval {
                let removeButton = UIButton(type: .system).then {
                    $0.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
                    $0.tintColor = UIColor(named:"main300")
                    $0.layer.cornerRadius = 12
                    
                    $0.addAction(UIAction { [weak self] _ in self?.onRemovePhoto?(index) }, for: .touchUpInside)
                }
                let xmark = UIImageView(image: UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 8, weight: .bold)))
                xmark.tintColor = UIColor(named: "main800")
                xmark.isUserInteractionEnabled = false
                
                removeButton.addSubview(xmark)
                xmark.snp.makeConstraints {
                    $0.center.equalToSuperview()
                    $0.size.equalTo(8)
                }
                tile.addSubview(removeButton)
                removeButton.snp.makeConstraints {
                    $0.top.trailing.equalToSuperview().inset(3)
                    $0.size.equalTo(24)
                }
            }
            stackView.addArrangedSubview(tile)
            tile.snp.makeConstraints { $0.size.equalTo(80) }
        }
    }
}

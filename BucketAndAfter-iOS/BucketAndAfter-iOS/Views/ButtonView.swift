//
//  ButtonView.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 11/4/26.
//

import UIKit
import SnapKit
import Then
final class ButtonView : UIView {
    let button = UIButton(type: .system).then {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor(named: "main800")
        config.baseForegroundColor = .white
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updated = attributes
            updated.font = .systemFont(ofSize: 15, weight: .semibold)
            return updated
        }
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 13, leading: 20, bottom: 13, trailing: 20)
        $0.configuration = config
    }
    var buttonTapped : (()->())?
    init(text : String) {
        super.init(frame: .zero)
        button.setTitle(text, for: .normal)
        setupLayout()
        button.addTarget(self, action: #selector(tapped), for: .touchUpInside)
    }
    private func setupLayout() {
        self.addSubview(button)
        
        button.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    @objc private func tapped() {
        buttonTapped?()
    }
}

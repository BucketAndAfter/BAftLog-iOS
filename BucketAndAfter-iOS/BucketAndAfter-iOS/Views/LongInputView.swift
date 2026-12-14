//
//  LongInputView.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 10/26/26.
//

import UIKit
import SnapKit
import Then

final class LongInputView : UIView {
    var textDidChange: ((String) -> Void)?
    let textField = UITextView().then {
        $0.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.textColor = UIColor(named: "gray600")
        $0.backgroundColor = UIColor(named: "gray100")
        $0.layer.borderWidth = 1
        $0.layer.borderColor = UIColor(named: "gray300")?.cgColor
        $0.layer.cornerRadius = 12
    }
    let placeholerLabel = UILabel().then {
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.textColor = UIColor(named: "gray300")
    }
    init(placeholderT : String) {
        super.init(frame: .zero)
        placeholerLabel.text = placeholderT
        setupLayout()
        textField.delegate = self
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    private func setupLayout() {
        self.addSubview(textField)
        textField.addSubview(placeholerLabel)
        
        textField.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(263)
            $0.top.bottom.equalToSuperview()
        }
        placeholerLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(21)
            $0.top.equalTo(16)
        }
    }
    func setText(text : String) {
        textField.text = text
        placeholerLabel.isHidden = !text.isEmpty
    }
}
extension LongInputView : UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        textView.layer.borderColor = UIColor(named: "main600")?.cgColor
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        textView.layer.borderColor = UIColor(named: "gray300")?.cgColor
    }

    func textViewDidChange(_ textView: UITextView) {
        placeholerLabel.isHidden = !textView.text.isEmpty
        textDidChange?(textView.text)
    }
}

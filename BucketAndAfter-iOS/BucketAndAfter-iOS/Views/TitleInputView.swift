//
//  TextFieldView.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 10/26/26.
//

import UIKit
import SnapKit
import Then
final class TitleInputView : UIView {
    let textField = UITextField().then {
        $0.leftView = UIView(frame: .init(x: 0, y: 0, width: 24, height: 0))
        $0.leftViewMode = .always
        $0.rightView = UIView(frame: .init(x: 0, y: 0, width: 24, height: 0))
        $0.rightViewMode = .always
        
        $0.placeholder = "여기에 버킷리스트 제목을 입력하세요."
        $0.textColor = UIColor(named: "gray600")
        $0.attributedPlaceholder = NSAttributedString(
            string: "여기에 버킷리스트 제목을 입력하세요.",
            attributes: [.foregroundColor: UIColor(named: "gray300")!]
        )
        $0.layer.cornerRadius = 12
        $0.layer.borderWidth = 1
        $0.layer.borderColor = UIColor(named: "gray300")?.cgColor
        $0.backgroundColor = UIColor(named: "gray100")
        $0.font = .systemFont(ofSize: 16, weight: .regular)
    }
    init() {
        super.init(frame: .zero)
        setupLayout()
        textField.delegate = self
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    private func setupLayout() {
        self.addSubview(textField)
        
        textField.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.height.equalTo(57)
            $0.leading.trailing.equalToSuperview().inset(16)
        }
    }
    func setText(text : String) {
        textField.text = text
    }
}

extension TitleInputView: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor(named: "main600")?.cgColor
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor(named: "gray300")?.cgColor
    }
}

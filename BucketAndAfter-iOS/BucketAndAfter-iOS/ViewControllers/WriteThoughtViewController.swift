//
//  WriteThoughtViewController.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 10/26/26.
//

import UIKit
import SnapKit
import Then
import SwiftData

final class WriteThoughtViewController : UIViewController {
    var bucketInfo : [BucketInfo] = []
    var context = Container.mainContext
    var i : Int = 0
    
    let scrollView = UIScrollView()
    
    let addPhotoButton : Photos = Photos()
    
    let nameT = UILabel().then {
        $0.font = .systemFont(ofSize: 24, weight: .bold)
        $0.textColor = .black
        $0.numberOfLines = 0
    }
    let moreT = UILabel().then {
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.textColor = .black
        $0.numberOfLines = 0
    }
    let thoughtTextField = LongInputView(placeholderT: "여기에 달성 이후의 소감을 작성하세요")
    let submitButton : ButtonView = ButtonView(text: "확인")
    private let validationLabel = UILabel().then {
        $0.text = "소감을 입력해 주세요."
        $0.textColor = .systemRed
        $0.font = .systemFont(ofSize: 13, weight: .medium)
        $0.isHidden = true
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NavigationAppearance.applyTitle(to: self)
        view.backgroundColor = .white
        setupLayout()
        thoughtTextField.textDidChange = { [weak self] text in
            guard let self, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            self.validationLabel.isHidden = true
            self.thoughtTextField.textField.layer.borderColor = UIColor(named: "main600")?.cgColor
        }
        
        submitButton.buttonTapped = {
            let thought = self.thoughtTextField.textField.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !thought.isEmpty else {
                self.validationLabel.isHidden = false
                self.validationLabel.textColor = .systemRed
                self.thoughtTextField.textField.becomeFirstResponder()
                self.thoughtTextField.textField.layer.borderColor = UIColor.systemRed.cgColor
                return
            }
            self.validationLabel.isHidden = true
            self.thoughtTextField.textField.layer.borderColor = UIColor(named: "gray300")?.cgColor
            let item = self.bucketInfo[self.i]
            let wasDone = item.isDone
            item.isDone = true
            item.thoughts = thought
            if !wasDone {
                let now = Date()
                let today = Calendar.current.dateComponents([.year, .month, .day], from: now)
                if let year = today.year, let month = today.month, let day = today.day {
                    item.date = String(format: "%4d.%2d.%2d", year, month, day)
                    print(item.date)
                }
            }
            do {
                try self.context.save()
                self.navigationController?.popViewController(animated: true)
            } catch {
                print("소감 작성 저장 실패")
            }
            
        }
    }
    private func setupLayout() {
        view.addSubview(scrollView)
        
        [nameT, moreT, thoughtTextField, validationLabel, addPhotoButton, submitButton].forEach {
            scrollView.addSubview($0)
        }
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        nameT.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(16)
        }
        moreT.snp.makeConstraints {
            $0.leading.trailing.equalTo(nameT)
            $0.top.equalTo(nameT.snp.bottom).offset(16)
        }
        thoughtTextField.snp.makeConstraints {
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide)
            $0.top.equalTo(moreT.snp.bottom).offset(16)
        }
        validationLabel.snp.makeConstraints {
            $0.top.equalTo(thoughtTextField.snp.bottom).offset(6)
            $0.leading.trailing.equalTo(nameT)
        }
        submitButton.snp.makeConstraints {
            $0.top.equalTo(validationLabel.snp.bottom).offset(12)
            $0.trailing.equalTo(scrollView.frameLayoutGuide).inset(16)
        }
        addPhotoButton.snp.makeConstraints {
            $0.centerY.equalTo(submitButton)
            $0.trailing.equalTo(submitButton.snp.leading).offset(-16)
            $0.width.equalTo(60)
            $0.height.equalTo(48)
        }
    }
    func setupTexts(i : Int) {
        self.i = i
        do {
            let descriptor = FetchDescriptor<BucketInfo>()
            bucketInfo = try context.fetch(descriptor)
            let data = bucketInfo[i]
            nameT.text = data.name
            moreT.text = data.moreInfo
            thoughtTextField.textField.text = data.thoughts
        } catch {
            print("소감작성페이지 텍스트 설정 실패 \nerror: \(error)")
        }
    }
}

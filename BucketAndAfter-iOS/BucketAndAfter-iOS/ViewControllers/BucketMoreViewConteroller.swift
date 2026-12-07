//
//  BucketMoreViewConteroller.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 10/26/26.
//

import UIKit
import SnapKit
import Then
import SwiftData

final class BucketMoreViewConteroller : UIViewController {
    var bucketInfo : [BucketInfo] = []
    var context = Container.mainContext
    var i = 0
    
    let scrollView = UIScrollView()
    let stackView = UIStackView().then {
        $0.spacing = 16
        $0.axis = .vertical
    }
    let buttonStack = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = 16
        $0.alignment = .fill
        $0.distribution = .fill
        $0.semanticContentAttribute = .forceLeftToRight
    }
    
    let nameT = UILabel().then {
        $0.textColor = .black
        $0.font = .systemFont(ofSize: 24, weight: .bold)
        $0.numberOfLines = 0
    }
    let moreT = UILabel().then {
        $0.numberOfLines = 0
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.textColor = .black
    }
    let thoughtL = UILabel().then {
        $0.text = "소감"
        $0.font = .systemFont(ofSize: 20, weight: .bold)
        $0.textColor = .black
    }
    let thoughtT = UILabel().then {
        $0.numberOfLines = 0
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.textColor = .black
    }
    let photoStrip = PhotoStripView()
    let dateT = UILabel().then {
        $0.textColor = UIColor(named: "gray600")
        $0.font = .systemFont(ofSize: 16)
    }
    
    let writeButton:ButtonView = ButtonView(text: "소감 작성")
    let editButton:ButtonView = ButtonView(text: "수정")
    let deleteButton:ButtonView = ButtonView(text: "삭제")
    let space = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NavigationAppearance.applyTitle(to: self)
        view.backgroundColor = .white
        
        setButtonAction()
    }
    override func viewWillAppear(_ animated: Bool) {
        setupLayout()
        setText(i: self.i)
    }
    private func setupLayout() {
        view.addSubview(scrollView)
        
        scrollView.addSubview(stackView)
        
        setStack(top: nameT, bottom: moreT)
        setStack(top: thoughtL, bottom: thoughtT)
        stackView.addArrangedSubview(photoStrip)
        photoStrip.snp.makeConstraints { $0.height.equalTo(100) }
        photoStrip.onSelectPhoto = { [weak self] index in self?.openPhoto(at: index) }
        stackView.addArrangedSubview(dateT)
        stackView.addArrangedSubview(buttonStack)
        
        [space, writeButton, editButton, deleteButton].forEach {
            buttonStack.addArrangedSubview($0)
        }
        
        scrollView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
            $0.top.equalTo(view.safeAreaLayoutGuide)
        }
        stackView.snp.makeConstraints {
            $0.top.bottom.equalTo(scrollView.contentLayoutGuide)
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(16)
        }
    }
    private func setStack(top : UILabel, bottom : UILabel) {
        let smallStack = UIStackView().then {
            $0.spacing = 4
            $0.axis = .vertical
        }
        [top, bottom].forEach {
            smallStack.addArrangedSubview($0)
        }
        stackView.addArrangedSubview(smallStack)
    }
    private func setButtonAction() {
        writeButton.buttonTapped = {
            let writeVC = WriteThoughtViewController()
            self.navigationController?.pushViewController(writeVC, animated: true)
            writeVC.setupTexts(i: self.i)
        }
        editButton.buttonTapped = {
            let editVC = BucketEditViewController()
            self.navigationController?.pushViewController(editVC, animated: true)
            editVC.setupText(title: self.nameT.text!, more: self.moreT.text!, i: self.i)
        }
        deleteButton.buttonTapped = {
            let alert = UIAlertController(
                title: "버킷리스트 삭제",
                message: "이 버킷리스트를 삭제할까요? 삭제한 버킷리스트는 복구할 수 없습니다.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "취소", style: .cancel))
            alert.addAction(UIAlertAction(title: "삭제", style: .destructive) { _ in
                guard self.bucketInfo.indices.contains(self.i) else { return }
                let item = self.bucketInfo[self.i]
                self.context.delete(item)

                do {
                    try self.context.save()
                    self.navigationController?.popViewController(animated: true)
                } catch {
                    print("삭제 실패")
                }
            })
            self.present(alert, animated: true)
        }
    }
    func setText(i : Int) {
        self.i = i
        do {
            bucketInfo = try BucketInfo.fetchInOrder(from: context)
            guard bucketInfo.indices.contains(i) else { return }
            
            let data = bucketInfo[i]
            nameT.text = data.name
            moreT.text = data.moreInfo
            
            thoughtL.isHidden = !data.isDone
            thoughtT.isHidden = !data.isDone
            thoughtT.text = data.thoughts
            photoStrip.setImages(data.photos.compactMap(UIImage.init(data:)), allowsRemoval: false)
            photoStrip.isHidden = !data.isDone || data.photos.isEmpty
            dateT.isHidden = !data.isDone
            dateT.text = data.isDone ? "달성일 \(data.date)" : ""
        } catch {
            print("버킷 목록 불러오기 실패..ㅜㅜ: \(error)")
        }
    }

    private func openPhoto(at index: Int) {
        guard bucketInfo.indices.contains(i), bucketInfo[i].photos.indices.contains(index),
              let image = UIImage(data: bucketInfo[i].photos[index]) else { return }
        let viewer = PhotoViewerViewController(image: image)
        viewer.modalPresentationStyle = .fullScreen
        present(viewer, animated: true)
    }
}

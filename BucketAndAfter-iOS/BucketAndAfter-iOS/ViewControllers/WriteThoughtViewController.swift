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
import PhotosUI

final class WriteThoughtViewController : UIViewController, PHPickerViewControllerDelegate {
    var bucketInfo : [BucketInfo] = []
    var context = Container.mainContext
    var i : Int = 0
    var selectedPhotos: [Data] = []
    let scrollView = UIScrollView()
    
    let addPhotoButton = UIButton().then {
        $0.backgroundColor = UIColor(named: "main100")
        $0.tintColor = UIColor(named: "main800")
        $0.layer.cornerRadius = 24
        $0.setImage(UIImage(systemName: "camera.fill"), for: .normal)
    }
    private let photoStrip = PhotoStripView()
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
    let errorLabel = UILabel().then {
        $0.text = "소감을 입력해 주세요."
        $0.textColor = .systemRed
        $0.font = .systemFont(ofSize: 13, weight: .medium)
        $0.isHidden = true
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        dismissKeyboardWhenTappingOutsideInput()
        NavigationAppearance.applyTitle(to: self)
        view.backgroundColor = .white
        setupLayout()
        addPhotoButton.addTarget(self, action: #selector(selectPhotos), for: .touchUpInside)
        photoStrip.onSelectPhoto = { [weak self] index in self?.openPhoto(at: index) }
        photoStrip.onRemovePhoto = { [weak self] index in self?.removePhoto(at: index) }
        thoughtTextField.textDidChange = { [weak self] text in
            guard let self, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            self.errorLabel.isHidden = true
            self.thoughtTextField.textField.layer.borderColor = UIColor(named: "main600")?.cgColor
        }
        
        submitButton.buttonTapped = {
            let thought = self.thoughtTextField.textField.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !thought.isEmpty else {
                self.errorLabel.isHidden = false
                self.errorLabel.textColor = .systemRed
                self.thoughtTextField.textField.becomeFirstResponder()
                self.thoughtTextField.textField.layer.borderColor = UIColor.systemRed.cgColor
                return
            }
            self.errorLabel.isHidden = true
            self.thoughtTextField.textField.layer.borderColor = UIColor(named: "gray300")?.cgColor
            let item = self.bucketInfo[self.i]
            let wasDone = item.isDone
            item.isDone = true
            item.thoughts = thought
            item.photos = self.selectedPhotos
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
        
        [nameT, moreT, thoughtTextField, photoStrip, errorLabel, addPhotoButton, submitButton].forEach {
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
        errorLabel.snp.makeConstraints {
            $0.top.equalTo(photoStrip.snp.bottom).offset(12)
            $0.leading.trailing.equalTo(nameT)
        }
        submitButton.snp.makeConstraints {
            $0.top.equalTo(errorLabel.snp.bottom).offset(12)
            $0.trailing.equalTo(scrollView.frameLayoutGuide).inset(16)
        }
        addPhotoButton.snp.makeConstraints {
            $0.centerY.equalTo(submitButton)
            $0.trailing.equalTo(submitButton.snp.leading).offset(-16)
            $0.width.equalTo(60)
            $0.height.equalTo(48)
        }
        photoStrip.snp.makeConstraints {
            $0.top.equalTo(thoughtTextField.snp.bottom).offset(12)
            $0.leading.equalTo(scrollView.frameLayoutGuide).inset(16)
            $0.trailing.equalTo(scrollView.frameLayoutGuide).inset(16)
            $0.height.equalTo(84)
        }
        renderPhotos()
    }
    func setupTexts(i : Int) {
        self.i = i
        do {
            bucketInfo = try BucketInfo.fetchInOrder(from: context)
            guard bucketInfo.indices.contains(i) else { return }
            let data = bucketInfo[i]
            nameT.text = data.name
            moreT.text = data.moreInfo
            thoughtTextField.setText(text: data.thoughts)
            selectedPhotos = data.photos
            renderPhotos()
        } catch {
            print("소감작성페이지 텍스트 설정 실패 \nerror: \(error)")
        }
    }

    @objc private func selectPhotos() {
        let remaining = 5 - selectedPhotos.count
        guard remaining > 0 else { return }
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = remaining
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        let group = DispatchGroup()
        let lock = NSLock()
        var loaded: [(Int, Data)] = []
        for (index, result) in results.enumerated() where result.itemProvider.canLoadObject(ofClass: UIImage.self) {
            group.enter()
            result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                if let image = object as? UIImage, let data = image.jpegData(compressionQuality: 0.85) {
                    lock.lock(); loaded.append((index, data)); lock.unlock()
                }
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.selectedPhotos.append(contentsOf: loaded.sorted { $0.0 < $1.0 }.map(\.1).prefix(5 - self.selectedPhotos.count))
            self.renderPhotos()
        }
    }

    private func renderPhotos() {
        photoStrip.setImages(selectedPhotos.compactMap(UIImage.init(data:)), allowsRemoval: true)
        let hasPhotos = !selectedPhotos.isEmpty
        photoStrip.isHidden = !hasPhotos
        
        guard photoStrip.superview != nil,
              thoughtTextField.superview === photoStrip.superview else { return }
        photoStrip.snp.updateConstraints {
            $0.top.equalTo(thoughtTextField.snp.bottom).offset(hasPhotos ? 12 : 0)
            $0.height.equalTo(hasPhotos ? 84 : 0)
        }
        errorLabel.snp.updateConstraints {
            $0.top.equalTo(photoStrip.snp.bottom).offset(hasPhotos ? 12 : 0)
        }
        submitButton.snp.updateConstraints {
            $0.top.equalTo(errorLabel.snp.bottom).offset(hasPhotos ? 12 : 16)
        }
    }

    private func removePhoto(at index: Int) {
        guard selectedPhotos.indices.contains(index) else { return }
        selectedPhotos.remove(at: index)
        renderPhotos()
    }

    private func openPhoto(at index: Int) {
        guard selectedPhotos.indices.contains(index), let image = UIImage(data: selectedPhotos[index]) else { return }
        let viewer = PhotoViewerViewController(image: image)
        viewer.modalPresentationStyle = .fullScreen
        present(viewer, animated: true)
    }
}

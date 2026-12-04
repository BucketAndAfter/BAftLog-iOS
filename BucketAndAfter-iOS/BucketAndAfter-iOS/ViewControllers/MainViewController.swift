//
//  ViewController.swift
//  BucketAndAfter-iOS
//
//  Created by Seoyun Jin on 10/21/26.
//

import UIKit
import SnapKit
import Then
import SwiftData

class MainViewController: UIViewController {
    var bucketInfo : [BucketInfo] = []
    var context = Container.mainContext
    
    let scrollView = UIScrollView()
    let stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 16
    }
    let plusButton : ButtonView = ButtonView(text: "+")

    private let headingLabel = UILabel().then {
        $0.text = "나의 버킷리스트"
        $0.font = .systemFont(ofSize: 30, weight: .bold)
        $0.textColor = UIColor(named: "main800")
    }
    private let subtitleLabel = UILabel().then {
        $0.text = "버킷리스트를 작성하고 달성 이후의 후기를 남겨보세요"
        $0.font = .systemFont(ofSize: 14)
        $0.textColor = UIColor(named: "gray600")
        $0.numberOfLines = 0
    }
    private let emptyState = UIView().then {
        $0.backgroundColor = UIColor(named: "main100")?.withAlphaComponent(0.3)
        $0.layer.cornerRadius = 22
        $0.layer.borderWidth = 1
        $0.layer.borderColor = UIColor(named: "main300")?.withAlphaComponent(0.65).cgColor
    }
    private let emptyLabel = UILabel().then {
        $0.text = "아직 버킷리스트가 없어요\n작은 꿈부터 하나씩 기록해보세요"
        $0.font = .systemFont(ofSize: 16, weight: .semibold)
        $0.textColor = UIColor(named: "main800")
        $0.textAlignment = .center
        $0.numberOfLines = 0
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NavigationAppearance.applyTitle(to: self)
        view.backgroundColor = .white
        
        setupLayout()
        plusButton.buttonTapped = {
            self.navigationController?.pushViewController(AddBucketViewController(), animated: true)
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        makeListCard()
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stackView.arrangedSubviews.forEach {
            stackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }//stackView에 원래 추가 해 놨던 리스트카드 삭제
    }
    private func setupLayout() {
        view.addSubview(scrollView)
        view.addSubview(plusButton)
        
        scrollView.addSubview(stackView)
        scrollView.addSubview(headingLabel)
        scrollView.addSubview(subtitleLabel)
        scrollView.addSubview(emptyState)
        emptyState.addSubview(emptyLabel)
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        stackView.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(22)
            $0.bottom.equalToSuperview().inset(24)
            $0.trailing.leading.equalTo(scrollView.frameLayoutGuide).inset(16)
        }
        headingLabel.snp.makeConstraints {
            $0.top.equalTo(scrollView.contentLayoutGuide).offset(28)
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(20)
        }
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(headingLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(20)
        }
        emptyState.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(22)
            $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(20)
            $0.height.equalTo(230)
        }
        emptyLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        plusButton.snp.makeConstraints {
            $0.height.equalTo(52)
            $0.width.greaterThanOrEqualTo(52)
            $0.trailing.equalTo(view.safeAreaLayoutGuide).inset(22)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(22)
        }
    }
    private func makeListCard() {
        do {
            let descriptor = FetchDescriptor<BucketInfo>()
            bucketInfo = try context.fetch(descriptor)
            emptyState.isHidden = !bucketInfo.isEmpty
            
            for (i, data) in bucketInfo.enumerated(){
                let listCard = ListView(numberI: i + 1, titleT: data.name, isDone: data.isDone, date : data.date)
                stackView.addArrangedSubview(listCard)
                listCard.changeView = { [weak self] _ in
                    let moreVC = BucketMoreViewConteroller()
                    self?.navigationController?.pushViewController(moreVC, animated: true)
                    moreVC.setText(i: i)
                }
            }
        } catch {
            print("버킷 목록 불러오기 실패..ㅜㅜ: \(error)")
        }
    }
}

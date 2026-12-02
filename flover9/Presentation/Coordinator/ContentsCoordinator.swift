//
//  ContentsCoordinator.swift
//  flover9
//
//  Created by 박선린 on 11/16/26.
//

import UIKit
import SwiftUI
import SafariServices

@MainActor
final class ContentsCoordinator: BaseCoordinator {

    var navigationController: UINavigationController
    var onWallpaper: (() -> Void)?
    var onRequestAppReset: (() -> Void)?               // 앱 전체 재시작 요청
    var onReadyForShowHome: (() -> Void)?              // 초기 데이터 fetch 완료

    private let container: AppDIContainer              // 테스트 화면 의존성 생성 객체


    // 커스텀 트렌지션 델리게이트
    private let customTransitioningDelegate = CustomTransitioningDelegate()

    init(
        navigationController: UINavigationController,
        container: AppDIContainer
    ) {
        self.navigationController = navigationController
        self.container = container
    }

    override func start() {
        let viewModel = container.makeContentsViewModel()
        viewModel.onRoute = { [weak self] route in
            guard let self else { return }
            switch route {
            case .watchURL(let url):
                self.presentWatchUrl(url: url)
                
            }
        }

        let viewController = ContentsViewController(viewModel: viewModel)
        
        navigationController.setViewControllers(
            [viewController],
            animated: false
        )
    }

    // MARK: - Alert 표시
    private func showAlert(
        title: String,
        message: String
    ) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(
            UIAlertAction(
                title: "확인",
                style: .default
            )
        )

        navigationController.present(alert, animated: true)
    }
    
    // MARK: - moveWatchUrl
    func presentWatchUrl(url: URL) {

        let safari = SFSafariViewController(url: url)
        
        safari.modalPresentationStyle = .pageSheet

        if let sheet = safari.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }

        navigationController.present(safari, animated: true)
    }
}

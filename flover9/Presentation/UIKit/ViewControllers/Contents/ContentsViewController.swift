//
//  ContentsViewController.swift
//  flover9
//
//  Created by 박선린 on 11/16/26.
//

import UIKit
import SnapKit

class ContentsViewController: UIViewController {
    
    let viewModel: ContentsViewModel
    
    private let collectionView: UICollectionView = {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .estimated(100)
        )
        
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .estimated(100)
        )
        
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )
        
        let section = NSCollectionLayoutSection(group: group)
        let layout = UICollectionViewCompositionalLayout(section: section)
    
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }()
    
    private var dataSource: UICollectionViewDiffableDataSource<Int, UUID>?
    private var videosByID: [UUID: VideoEntity] = [:]
    
    
    init(viewModel: ContentsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureLayout()
        configureCollectionView()
        configureDataSource()
        bindViewModel()
        viewModel.action(.load)
    }
    
    func configureLayout() {
        self.view.backgroundColor = .systemBackground
        self.view.addSubview(collectionView)
        
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func configureCollectionView() {
        collectionView.delegate = self
    }
    
    private func configureDataSource() {
        let registration = UICollectionView.CellRegistration<
            ContentsCollectionViewCell, VideoEntity
        > { cell, _, video in
            cell.configure(with: video)
        }

        dataSource = UICollectionViewDiffableDataSource(
            collectionView: collectionView
        ) { [weak self] collectionView, indexPath, videoID in
            guard let video = self?.videosByID[videoID] else { return nil }

            return collectionView.dequeueConfiguredReusableCell(
                using: registration,
                for: indexPath,
                item: video
            )
        }
    }
    
    private func bindViewModel() {
        viewModel.onState = { [weak self] state in
            guard let self else { return }
            guard !state.isLoading else { return }  // 로딩 중이면 무시
            
            videosByID = Dictionary(
                uniqueKeysWithValues: state.videos.map { ($0.id, $0) }
            )

            let videoIDs = state.videos.map(\.id)

            // 영상 ID와 순서가 같으면 스냅샷을 다시 적용하지 않음
            guard dataSource?.snapshot().itemIdentifiers != videoIDs else {
                return
            }

            var snapshot = NSDiffableDataSourceSnapshot<Int, UUID>()
            snapshot.appendSections([0])
            snapshot.appendItems(videoIDs, toSection: 0)
            dataSource?.apply(snapshot, animatingDifferences: false)
        }
    }
}

extension ContentsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let itemCount = dataSource?.snapshot().numberOfItems ?? 0
        
        guard itemCount > 0,
              indexPath.item >= itemCount - 3 else {
            return
        }
        
        viewModel.action(.loadNextPage)
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let selectedId = dataSource?.itemIdentifier(for: indexPath), let item = videosByID[selectedId] else {
            return
        }
        
        viewModel.action(.openWatchURL(item.watchURL))
    }
}

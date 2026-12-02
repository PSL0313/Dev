//
//  ContentsCollectionViewCell.swift
//  flover9
//
//  Created by 박선린 on 11/17/26.
//

import UIKit
import Kingfisher
import SnapKit

final class ContentsCollectionViewCell: UICollectionViewCell {
    private let videoThumbnailView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .secondarySystemBackground
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        return imageView
    }()

    private let platformLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .label
        label.numberOfLines = 2
        label.textAlignment = .left
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let programLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption2)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.textAlignment = .left
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let textStackView = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        videoThumbnailView.kf.cancelDownloadTask()
        videoThumbnailView.image = nil
        titleLabel.text = nil
        platformLabel.text = nil
        accessibilityLabel = nil
    }

    func configure(with video: VideoEntity) {
        titleLabel.text = video.title
        platformLabel.text = video.platform == "youtube" ? "YouTube" : video.platform
        programLabel.text = video.makeSourceText()
        accessibilityLabel = [platformLabel.text, video.title].compactMap { $0 }.joined(separator: ", ")

        videoThumbnailView.kf.cancelDownloadTask()
        videoThumbnailView.kf.setImage(with: video.thumbnailURL)
    }

    private func configureLayout() {
        textStackView.axis = .vertical
        textStackView.spacing = 4
        textStackView.distribution = .fill

        platformLabel.setContentHuggingPriority(.required, for: .vertical)
        titleLabel.setContentHuggingPriority(.required, for: .vertical)
        programLabel.setContentHuggingPriority(.required, for: .vertical)
        
        textStackView.addArrangedSubview(platformLabel)
        textStackView.addArrangedSubview(titleLabel)
        textStackView.addArrangedSubview(programLabel)
        textStackView.addArrangedSubview(UIView())

        contentView.addSubview(videoThumbnailView)
        contentView.addSubview(textStackView)

        videoThumbnailView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(20)
            make.centerY.equalToSuperview()
            make.width.equalTo(128)
            make.height.equalTo(72)
            make.top.greaterThanOrEqualToSuperview().inset(12)
            make.bottom.lessThanOrEqualToSuperview().inset(12)
        }

        textStackView.snp.makeConstraints { make in
            make.leading.equalTo(videoThumbnailView.snp.trailing).offset(14)
            make.trailing.equalToSuperview().inset(20)
            make.top.equalTo(videoThumbnailView.snp.top)
            make.bottom.equalTo(videoThumbnailView.snp.bottom)
            
            make.top.greaterThanOrEqualToSuperview().inset(12)
            make.bottom.lessThanOrEqualToSuperview().inset(12)
        }
    }
}

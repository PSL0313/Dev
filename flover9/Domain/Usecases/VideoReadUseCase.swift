//
//  VideoReadUseCase.swift
//  flover9
//
//  Created by 박선린 on 12/02/26.
//

final class VideoReadUseCase: VideoReadUseCaseProtocol {
    private let repository: VideoRepositoryProtocol

    init(videoRepository: VideoRepositoryProtocol) {
        repository = videoRepository
    }

    func fetchVideos(
        category: VideoCategory?,
        platform: VideoPlatformFilter?,
        offset: Int,
        limit: Int
    ) async throws -> VideoPageEntity {
        try await repository.fetchVideos(
            category: category, platform: platform, offset: offset, limit: limit
        )
    }
}

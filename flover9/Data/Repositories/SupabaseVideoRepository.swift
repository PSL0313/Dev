//
//  SupabaseVideoRepository.swift
//  flover9
//
//  Created by 박선린 on 12/02/26.
//
final class SupabaseVideoRepository: VideoRepositoryProtocol {
    private let dataSource: VideoRemoteDataSourceProtocol

    init(dataSource: VideoRemoteDataSourceProtocol) {
        self.dataSource = dataSource
    }

    func fetchVideos(
        category: VideoCategory?,
        platform: VideoPlatformFilter?,
        offset: Int,
        limit: Int
    ) async throws -> VideoPageEntity {
        guard (1...999).contains(limit), offset >= 0, offset <= Int.max - limit else {
            throw VideoError.invalidPage
        }

        do {
            // 한 행을 더 조회해 페이지가 정확히 채워졌을 때도 다음 페이지 유무를 확인한다.
            let rows = try await dataSource.fetchVideos(
                category: category, platform: platform, offset: offset, limit: limit + 1
            )
            return VideoPageEntity(
                videos: try rows.prefix(limit).map { try $0.toEntity() },
                nextOffset: rows.count > limit ? offset + limit : nil
            )
        } catch let error as SupabaseDataError {
            switch error {
            case .network: throw VideoError.networkUnavailable
            case .unauthorized: throw VideoError.permissionDenied
            case .decoding: throw VideoError.invalidVideoData
            case .database, .notFound: throw VideoError.serverUnavailable
            case .unknown: throw VideoError.unknown
            }
        }
    }
}

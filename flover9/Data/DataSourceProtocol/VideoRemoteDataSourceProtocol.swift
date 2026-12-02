//
//  VideoRemoteDataSourceProtocol.swift
//  flover9
//
//  Created by 박선린 on 12/02/26.
//
protocol VideoRemoteDataSourceProtocol {
    func fetchVideos(
        category: VideoCategory?,
        platform: VideoPlatformFilter?,
        offset: Int,
        limit: Int
    ) async throws -> [VideoResponseDTO]
}

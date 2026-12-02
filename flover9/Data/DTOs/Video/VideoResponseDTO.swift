//
//  VideoResponseDTO.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

import Foundation

nonisolated struct VideoResponseDTO: Decodable, Sendable {
    struct Member: Decodable, Sendable {
        let memberCode: String

        enum CodingKeys: String, CodingKey {
            case memberCode = "member_code"
        }
    }

    let id: UUID
    let title: String
    let platform: String
    let category: String
    let watchURL: String
    let thumbnailURL: String?
    let releasedAt: Date?
    let durationSeconds: Int?
    let youTubeVideoID: String?
    let youTubeChannelID: String?
    let programTitle: String?
    let seasonNumber: Int?
    let episodeNumber: Int?
    let members: [Member]
    let isFeatured: Bool
    let channel: VideoChannelResponseDTO?
    let program: VideoProgramResponseDTO?

    enum CodingKeys: String, CodingKey {
        case id, title, platform, category, channel, program
        case watchURL = "watch_url"
        case thumbnailURL = "thumbnail_url"
        case releasedAt = "released_at"
        case durationSeconds = "duration_seconds"
        case youTubeVideoID = "youtube_video_id"
        case youTubeChannelID = "youtube_channel_id"
        case programTitle = "program_title"
        case seasonNumber = "season_number"
        case episodeNumber = "episode_number"
        case members = "video_members"
        case isFeatured = "is_featured"
    }

    func toEntity() throws -> VideoEntity {
        guard let category = VideoCategory(rawValue: category),
              let watchURL = Self.webURL(watchURL) else {
            throw VideoError.invalidVideoData
        }

        let resolvedThumbnailURL: URL?
        if platform == "youtube", let youTubeVideoID,
           youTubeVideoID.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil {
            resolvedThumbnailURL = URL(string: "https://i.ytimg.com/vi/\(youTubeVideoID)/mqdefault.jpg")
        } else {
            resolvedThumbnailURL = thumbnailURL.flatMap(Self.webURL)
        }

        return VideoEntity(
            id: id, title: title, platform: platform, category: category,
            watchURL: watchURL, thumbnailURL: resolvedThumbnailURL, releasedAt: releasedAt,
            durationSeconds: durationSeconds, youTubeVideoID: youTubeVideoID,
            youTubeChannelID: youTubeChannelID, programTitle: program?.nameKo ?? program?.name ?? programTitle,
            seasonNumber: seasonNumber, episodeNumber: episodeNumber,
            memberCodes: members.map(\.memberCode).sorted(), isFeatured: isFeatured,
            channel: channel?.toEntity(), program: program?.toEntity()
        )
    }

    private static func webURL(_ value: String) -> URL? {
        guard let url = URL(string: value), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http", url.host?.isEmpty == false else {
            return nil
        }
        return url
    }
}

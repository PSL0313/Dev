//
//  VideoEntity.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

import Foundation

nonisolated enum VideoCategory: String, Sendable {
    case official
    case stage
    case variety
}

nonisolated enum VideoPlatformFilter: Sendable {
    case youtube
    case ott
}

nonisolated struct VideoEntity: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let platform: String
    let category: VideoCategory
    let watchURL: URL
    let thumbnailURL: URL?
    let releasedAt: Date?
    let durationSeconds: Int?
    let youTubeVideoID: String?
    let youTubeChannelID: String?
    let programTitle: String?
    let seasonNumber: Int?
    let episodeNumber: Int?
    let memberCodes: [String]
    let isFeatured: Bool
    let channel: VideoChannelEntity?
    let program: VideoProgramEntity?
}


extension VideoEntity {
    nonisolated func makeSourceText() -> String? {
        var text: [String] = []
        if let channel {
            text.append(channel.displayName)
        }
        
        if let program {
            text.append(program.displayName)
        }
        
        if text.count == 2 {
            text.insert("·", at: 1)
        }
        
        return text.joined(separator: " ")
    }
}

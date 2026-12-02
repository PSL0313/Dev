//
//  VideoChannelResponseDTO.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

import Foundation

nonisolated struct VideoChannelResponseDTO: Decodable, Sendable {
    let id: UUID
    let name: String
    let nameKo: String?
    let nameEn: String?
    let youTubeChannelID: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case nameKo = "name_ko"
        case nameEn = "name_en"
        case youTubeChannelID = "youtube_channel_id"
    }

    func toEntity() -> VideoChannelEntity {
        VideoChannelEntity(
            id: id, name: name, nameKo: nameKo, nameEn: nameEn, youTubeChannelID: youTubeChannelID
        )
    }
}

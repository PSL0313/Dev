//
//  VideoChannelEntity.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

import Foundation

nonisolated struct VideoChannelEntity: Identifiable, Equatable, Sendable {
    let id: UUID
    let name: String
    let nameKo: String?
    let nameEn: String?
    let youTubeChannelID: String?

    var displayName: String {
        nameKo ?? name
    }
}

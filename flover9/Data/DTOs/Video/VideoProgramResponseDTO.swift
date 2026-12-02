//
//  VideoProgramResponseDTO.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

import Foundation

nonisolated struct VideoProgramResponseDTO: Decodable, Sendable {
    let id: UUID
    let name: String
    let nameKo: String?
    let nameEn: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case nameKo = "name_ko"
        case nameEn = "name_en"
    }

    func toEntity() -> VideoProgramEntity {
        VideoProgramEntity(
            id: id, name: name, nameKo: nameKo, nameEn: nameEn
        )
    }
}

//
//  VideoPageEntity.swift
//  Flover9
//
//  Created by 박선린 on 12/2/26.
//

nonisolated struct VideoPageEntity: Sendable {
    let videos: [VideoEntity]
    let nextOffset: Int?
}

//
//  VideoError.swift
//  flover9
//
//  Created by 박선린 on 12/02/26.
//

nonisolated enum VideoError: Error, Sendable, Equatable {
    case invalidPage
    case invalidVideoData
    case networkUnavailable
    case permissionDenied
    case serverUnavailable
    case unknown
}

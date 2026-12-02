//
//  SupabaseVideoRemoteDataSource.swift
//  flover9
//
//  Created by 박선린 on 12/02/26.
//
import Supabase

final class SupabaseVideoRemoteDataSource: VideoRemoteDataSourceProtocol {
    private let supabase: SupabaseClient

    init(supabase: SupabaseClient) {
        self.supabase = supabase
    }

    func fetchVideos(
        category: VideoCategory?,
        platform: VideoPlatformFilter?,
        offset: Int,
        limit: Int
    ) async throws -> [VideoResponseDTO] {
        do {
            var query = supabase
                .from("videos")
                .select("""
                id,title,platform,category,watch_url,thumbnail_url,released_at,
                duration_seconds,youtube_video_id,youtube_channel_id,program_title,
                season_number,episode_number,is_featured,video_members(member_code),
                channel:video_channels!videos_channel_id_fkey(
                    id,name,name_ko,name_en,youtube_channel_id
                ),
                program:video_programs!videos_program_id_fkey(
                    id,name,name_ko,name_en
                )
                """)
                .eq("status", value: "published")

            if let category {
                query = query.eq("category", value: category.rawValue)
            }

            switch platform {
            case .youtube:
                query = query.eq("platform", value: "youtube")
            case .ott:
                query = query.neq("platform", value: "youtube")
            case nil:
                break
            }

            return try await query
                .order("released_at", ascending: false, nullsFirst: false)
                .order("id", ascending: false)
                .range(from: offset, to: offset + (limit - 1))
                .execute()
                .value
        } catch {
            try Task.checkCancellation()
            throw SupabaseDataError.map(error)
        }
    }
}

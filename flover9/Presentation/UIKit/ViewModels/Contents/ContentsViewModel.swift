//
//  ContentsViewModel.swift
//  flover9
//
//  Created by 박선린 on 11/16/26.
//
import Foundation

@MainActor
final class ContentsViewModel {
    var onRoute: ((Route) -> Void)?
    var onState: ((State) -> Void)?

    private let videoReadUseCase: VideoReadUseCaseProtocol
    private let pageSize = 9
    private var loadTask: Task<Void, Never>?
    private(set) var state = State()
    
    /// category, platfrom 필터를 적용한 결과를 보관하는
    private var videoDataSnapShot: Dictionary<VideoCategory,Dictionary<VideoPlatformFilter,[VideoEntity]>> = [:]

    init(videoReadUseCase: VideoReadUseCaseProtocol) {
        self.videoReadUseCase = videoReadUseCase
    }

    deinit {
        loadTask?.cancel()
    }

    enum Route {
        case watchURL(URL)
        
    }

    struct State {
        var category: VideoCategory? = .variety
        var platform: VideoPlatformFilter?
        var videos: [VideoEntity] = []
        var nextOffset: Int? = 0
        var isLoading = false
        var error: VideoError?
    }

    enum Input {
        case load
        case selectCategory(VideoCategory?)
        case selectPlatform(VideoPlatformFilter?)
        case loadNextPage
        case openWatchURL(URL)
    }

    func action(_ input: Input) {
        switch input {
        case .load:
            reload()
        case .selectCategory(let category):
            state.category = category
            reload()
        case .selectPlatform(let platform):
            state.platform = platform
            reload()
        case .loadNextPage:
            loadNextPage()
        case .openWatchURL(let url):
            onRoute?(.watchURL(url))
        }
    }

    private func reload() {
        loadTask?.cancel()
        state.videos.removeAll()
        state.nextOffset = 0
        state.isLoading = false
        loadNextPage()
    }

    private func loadNextPage() {
        guard !state.isLoading, let offset = state.nextOffset else { return }

        let category = state.category
        let platform = state.platform
        let useCase = videoReadUseCase
        let limit = pageSize

        state.isLoading = true
        state.error = nil
        loadTask = Task { [weak self] in
            do {
                let page = try await useCase.fetchVideos(
                    category: category,
                    platform: platform,
                    offset: offset,
                    limit: limit
                )
                guard !Task.isCancelled, let self else { return }

                state.videos.append(contentsOf: page.videos)
                state.nextOffset = page.nextOffset
                state.isLoading = false
                onState?(state)
            } catch {
                guard !Task.isCancelled, let self else { return }
                state.error = (error as? VideoError) ?? .unknown
                state.isLoading = false
                onState?(state)
            }
        }
        onState?(state)
    }
}

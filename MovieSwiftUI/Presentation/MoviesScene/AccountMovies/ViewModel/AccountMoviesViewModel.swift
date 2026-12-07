//
//  AccountMoviesViewModel.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation
import Combine

// MARK: - Account Movies ViewModel

@MainActor
final class AccountMoviesViewModel: ObservableObject {

    // MARK: - Types

    enum Phase: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    struct Content: Equatable {
        var movies: [MovieSummary] = []
        var page = 0
        var totalPages = 1
        var phase: Phase = .idle
        var isLoadingMore = false

        var hasMore: Bool { page < totalPages }
    }

    // MARK: - Published Properties

    @Published private(set) var contents: [MediaType: Content] = [
        .movie: Content(),
        .tv: Content()
    ]

    @Published private(set) var selectedType: MediaType = .movie

    @Published private(set) var isEditing = false
    @Published private(set) var pendingRemovals: [MediaType: Set<Int>] = [:]
    @Published private(set) var isSaving = false

    @Published var errorMessage: String?

    // MARK: - Properties

    let action: MovieAccountAction

    // MARK: - Dependencies

    private let fetchAccountMovies: any FetchAccountMoviesUseCase
    private let updateMovieAccount: any UpdateMovieAccountUseCase
    private let sessionIDProvider: () -> String?

    // MARK: - Initialization

    init(
        action: MovieAccountAction,
        fetchAccountMovies: any FetchAccountMoviesUseCase,
        updateMovieAccount: any UpdateMovieAccountUseCase,
        sessionIDProvider: @escaping () -> String? = {
            KeychainManager.shared.read(for: .sessionId)
        }
    ) {
        self.action = action
        self.fetchAccountMovies = fetchAccountMovies
        self.updateMovieAccount = updateMovieAccount
        self.sessionIDProvider = sessionIDProvider
    }

    // MARK: - Derived

    var title: String {
        action == .favorite ? "Favorites" : "Watchlist"
    }

    var currentContent: Content {
        contents[selectedType] ?? Content()
    }

    var visibleMovies: [MovieSummary] {
        let removed = pendingRemovals[selectedType] ?? []
        return currentContent.movies.filter { !removed.contains($0.id) }
    }

    var hasPendingChanges: Bool {
        pendingRemovals.values.contains { !$0.isEmpty }
    }

    var canEdit: Bool {
        !isEditing && !currentContent.movies.isEmpty
    }

    // MARK: - Loading

    func loadIfNeeded() async {
        guard currentContent.phase == .idle else { return }
        await loadFirstPage(of: selectedType)
    }

    func select(_ type: MediaType) async {
        guard type != selectedType else { return }
        selectedType = type
        await loadIfNeeded()
    }

    func reload() async {
        await loadFirstPage(of: selectedType)
    }

    private func loadFirstPage(of type: MediaType) async {
        guard let sessionID = validSessionID() else {
            update(type) {
                $0.phase = .failed("Please sign in to your TMDB account.")
            }
            return
        }

        update(type) {
            if $0.movies.isEmpty { $0.phase = .loading }
        }

        do {
            let result = try await fetchAccountMovies.execute(
                action: action,
                mediaType: type,
                page: 1,
                sessionID: sessionID
            )

            update(type) {
                $0.movies = result.movies
                $0.page = result.page
                $0.totalPages = result.totalPages
                $0.phase = .loaded
                $0.isLoadingMore = false
            }

        } catch is CancellationError {
            update(type) {
                if $0.phase == .loading { $0.phase = .idle }
            }

        } catch let error as URLError where error.code == .cancelled {
            update(type) {
                if $0.phase == .loading { $0.phase = .idle }
            }

        } catch {
            let hasMovies = !(contents[type]?.movies.isEmpty ?? true)

            if hasMovies {
                errorMessage = error.localizedDescription
            } else {
                update(type) {
                    $0.phase = .failed(error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Pagination

    func loadMoreIfNeeded(after movie: MovieSummary) async {
        let visible = visibleMovies

        guard let index = visible.firstIndex(of: movie),
              index >= visible.count - 4 else { return }

        await loadNextPage(of: selectedType)
    }

    private func loadNextPage(of type: MediaType) async {
        let content = contents[type] ?? Content()

        guard content.phase == .loaded,
              content.hasMore,
              !content.isLoadingMore,
              let sessionID = validSessionID() else { return }

        update(type) { $0.isLoadingMore = true }

        defer {
            update(type) { $0.isLoadingMore = false }
        }

        do {
            let result = try await fetchAccountMovies.execute(
                action: action,
                mediaType: type,
                page: content.page + 1,
                sessionID: sessionID
            )

            update(type) {
                let existing = Set($0.movies.map(\.id))
                $0.movies += result.movies.filter { !existing.contains($0.id) }
                $0.page = result.page
                $0.totalPages = result.totalPages
            }

        } catch {
            return
        }
    }

    // MARK: - Editing

    func startEditing() {
        guard canEdit else { return }
        isEditing = true
    }

    func stageRemoval(of movie: MovieSummary) {
        guard isEditing, !isSaving else { return }
        pendingRemovals[selectedType, default: []].insert(movie.id)
    }

    func save() async {
        guard isEditing, !isSaving else { return }

        guard hasPendingChanges else {
            isEditing = false
            return
        }

        guard let sessionID = validSessionID() else {
            errorMessage = "Please sign in to your TMDB account."
            return
        }

        isSaving = true
        defer { isSaving = false }

        let snapshot = pendingRemovals
        var failedCount = 0

        for (type, ids) in snapshot {
            for id in ids {
                do {
                    try await updateMovieAccount.execute(
                        movieID: id,
                        action: action,
                        isAdded: false,
                        mediaType: type,
                        sessionID: sessionID
                    )

                    update(type) { $0.movies.removeAll { $0.id == id } }

                } catch {
                    failedCount += 1
                }
            }
        }

        pendingRemovals = [:]

        if failedCount == 0 {
            isEditing = false
        } else {
            errorMessage = failedCount == 1
                ? "Couldn't remove 1 item. Please try again."
                : "Couldn't remove \(failedCount) items. Please try again."
        }
    }

    // MARK: - Helpers

    private func validSessionID() -> String? {
        guard let sessionID = sessionIDProvider(),
              !sessionID.isEmpty else { return nil }
        return sessionID
    }

    private func update(
        _ type: MediaType,
        _ change: (inout Content) -> Void
    ) {
        var content = contents[type] ?? Content()
        change(&content)
        contents[type] = content
    }
}

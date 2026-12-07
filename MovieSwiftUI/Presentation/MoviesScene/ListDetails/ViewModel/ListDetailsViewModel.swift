//
//  ListDetailsViewModel.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 04/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//
import Foundation
import Combine

// MARK: - List Details ViewModel

@MainActor
final class ListDetailsViewModel: ObservableObject {

    // MARK: - State

    enum State: Equatable {
        case loading
        case loaded(UserListDetails)
        case failed(String)
    }

    @Published private(set) var state: State = .loading

    // MARK: - Editing State

    @Published private(set) var isEditing = false
    @Published private(set) var selectedMovieIDs: Set<Int> = []
    @Published private(set) var isDeleting = false

    @Published private(set) var toastMessage: String?
    @Published var errorMessage: String?

    // MARK: - Properties

    let list: UserList

    private var toastTask: Task<Void, Never>?

    // MARK: - Dependencies

    private let fetchListDetailsUseCase: any FetchListDetailsUseCase
    private let removeMovieFromListUseCase: any RemoveMovieFromListUseCase
    private let sessionIDProvider: () -> String?

    // MARK: - Initialization

    init(
        list: UserList,
        fetchListDetailsUseCase: any FetchListDetailsUseCase,
        removeMovieFromListUseCase: any RemoveMovieFromListUseCase,
        sessionIDProvider: @escaping () -> String? = {
            KeychainManager.shared.read(for: .sessionId)
        }
    ) {
        self.list = list
        self.fetchListDetailsUseCase = fetchListDetailsUseCase
        self.removeMovieFromListUseCase = removeMovieFromListUseCase
        self.sessionIDProvider = sessionIDProvider
    }

    // MARK: - Derived

    var canEdit: Bool {
        guard case .loaded(let details) = state else { return false }
        return !details.movies.isEmpty
    }

    var hasSelection: Bool {
        !selectedMovieIDs.isEmpty
    }

    // MARK: - Load

    func load() async {
        guard let sessionID = sessionIDProvider(),
              !sessionID.isEmpty else {
            state = .failed("Please sign in to your TMDB account.")
            return
        }

        if case .loaded = state {
        } else {
            state = .loading
        }

        do {
            let details = try await fetchListDetailsUseCase.execute(
                listID: list.id,
                sessionID: sessionID
            )
            state = .loaded(details)
        } catch is CancellationError {
            return
        } catch let error as URLError where error.code == .cancelled {
            return
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    // MARK: - Editing

    func startEditing() {
        guard canEdit else { return }
        isEditing = true
    }

    func cancelEditing() {
        guard !isDeleting else { return }
        isEditing = false
        selectedMovieIDs = []
    }

    func toggleSelection(of movieID: Int) {
        guard isEditing, !isDeleting else { return }

        if selectedMovieIDs.contains(movieID) {
            selectedMovieIDs.remove(movieID)
        } else {
            selectedMovieIDs.insert(movieID)
        }
    }

    func isSelected(_ movieID: Int) -> Bool {
        selectedMovieIDs.contains(movieID)
    }

    // MARK: - Delete Selected

    func deleteSelected() async {
        guard !isDeleting, hasSelection else { return }

        guard let sessionID = sessionIDProvider(),
              !sessionID.isEmpty else {
            errorMessage = "Please sign in to your TMDB account."
            return
        }

        isDeleting = true
        defer { isDeleting = false }

        var removedIDs: Set<Int> = []
        var failedIDs: Set<Int> = []

        for movieID in selectedMovieIDs {
            do {
                try await removeMovieFromListUseCase.execute(
                    movieID: movieID,
                    listID: list.id,
                    sessionID: sessionID
                )
                removedIDs.insert(movieID)
            } catch is CancellationError {
                break
            } catch {
                failedIDs.insert(movieID)
            }
        }

        applyRemoval(of: removedIDs)

        // Failed movies stay selected so the user can retry.
        selectedMovieIDs = failedIDs

        if !removedIDs.isEmpty {
            showToast(
                removedIDs.count == 1
                    ? "1 movie removed"
                    : "\(removedIDs.count) movies removed"
            )
        }

        if !failedIDs.isEmpty {
            errorMessage = failedIDs.count == 1
                ? "Couldn't remove 1 movie."
                : "Couldn't remove \(failedIDs.count) movies."
        }

        if !canEdit {
            isEditing = false
            selectedMovieIDs = []
        }
    }

    // MARK: - Helpers

    private func applyRemoval(of movieIDs: Set<Int>) {
        guard !movieIDs.isEmpty,
              case .loaded(let details) = state else { return }

        state = .loaded(
            UserListDetails(
                id: details.id,
                name: details.name,
                description: details.description,
                movies: details.movies.filter { !movieIDs.contains($0.id) }
            )
        )
    }

    private func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message

        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }
}

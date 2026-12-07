//
//  AddToListViewModel.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation
import Combine

// MARK: - Add To List ViewModel

@MainActor
final class AddToListViewModel: ObservableObject {

    // MARK: - State

    enum State {
        case loading
        case loaded([UserList])
        case failed(String)
    }

    // MARK: - Published Properties

    @Published private(set) var state: State = .loading

    @Published private(set) var selectedListIDs: Set<Int> = []

    @Published private(set) var savedListIDs: Set<Int> = []

    @Published private(set) var isSubmitting = false
    @Published private(set) var errorMessage: String?

    // MARK: - Dependencies

    private let movieID: Int
    private let sessionID: String

    private let fetchUserListsUseCase: any FetchUserListsUseCase
    private let fetchListsContainingMovieUseCase: any FetchListsContainingMovieUseCase
    private let addMovieToListUseCase: any AddMovieToListUseCase
    private let removeMovieFromListUseCase: any RemoveMovieFromListUseCase

    // MARK: - Initialization

    init(
        movieID: Int,
        sessionID: String,
        fetchUserLists: any FetchUserListsUseCase,
        fetchListsContainingMovie: any FetchListsContainingMovieUseCase,
        addMovieToList: any AddMovieToListUseCase,
        removeMovieFromList: any RemoveMovieFromListUseCase
    ) {
        self.movieID = movieID
        self.sessionID = sessionID
        self.fetchUserListsUseCase = fetchUserLists
        self.fetchListsContainingMovieUseCase = fetchListsContainingMovie
        self.addMovieToListUseCase = addMovieToList
        self.removeMovieFromListUseCase = removeMovieFromList
    }

    // MARK: - Derived State

    var hasChanges: Bool {
        selectedListIDs != savedListIDs
    }

    var canSubmit: Bool {
        hasChanges && !isSubmitting
    }

    // MARK: - Loading

    func loadIfNeeded() async {
        guard case .loading = state else { return }
        await load()
    }

    func load() async {
        state = .loading

        do {
            let lists = try await fetchUserListsUseCase.execute(
                sessionID: sessionID
            )

            let ids = try await fetchListsContainingMovieUseCase.execute(
                movieID: movieID,
                lists: lists,
                sessionID: sessionID
            )

            guard !Task.isCancelled else { return }

            savedListIDs = ids
            selectedListIDs = ids
            state = .loaded(lists)

        } catch is CancellationError {
            return
        } catch let error as URLError where error.code == .cancelled {
            return
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    // MARK: - Selection

    func isSelected(_ list: UserList) -> Bool {
        selectedListIDs.contains(list.id)
    }

    func willBeRemoved(from list: UserList) -> Bool {
        savedListIDs.contains(list.id) && !selectedListIDs.contains(list.id)
    }

    func toggle(_ list: UserList) {
        guard !isSubmitting else { return }

        if selectedListIDs.contains(list.id) {
            selectedListIDs.remove(list.id)
        } else {
            selectedListIDs.insert(list.id)
        }
    }

    // MARK: - Submit

    func submit() async -> Bool {
        guard canSubmit else { return false }

        isSubmitting = true
        errorMessage = nil

        defer { isSubmitting = false }

        let idsToRemove = savedListIDs.subtracting(selectedListIDs)
        let idsToAdd = selectedListIDs.subtracting(savedListIDs)

        do {
            for listID in idsToRemove.sorted() {
                try await removeMovieFromListUseCase.execute(
                    movieID: movieID,
                    listID: listID,
                    sessionID: sessionID
                )

                savedListIDs.remove(listID)
            }

            for listID in idsToAdd.sorted() {
                try await addMovieToListUseCase.execute(
                    movieID: movieID,
                    listID: listID,
                    sessionID: sessionID
                )

                savedListIDs.insert(listID)
            }

            return true

        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Error

    func clearError() {
        errorMessage = nil
    }
}

//
//  MovieDetailsFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 28/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Movie Details Flow View

struct MovieDetailsFlowView: View {

    // MARK: - Dependencies

    @StateObject private var viewModel: MovieDetailsViewModel

    private let fetchUserListsUseCase: any FetchUserListsUseCase
    private let fetchListsContainingMovieUseCase: any FetchListsContainingMovieUseCase
    private let addMovieToListUseCase: any AddMovieToListUseCase
    private let removeMovieFromListUseCase: any RemoveMovieFromListUseCase

    // MARK: - State

    @State private var isShowingAddToList = false

    // MARK: - Initialization

    init(
        movieID: Int,
        mediaType: MediaType = .movie,
        fetchMovieDetailsUseCase: any FetchMovieDetailsUseCase,
        fetchAccountStatesUseCase: any FetchMovieAccountStatesUseCase,
        updateMovieAccountUseCase: any UpdateMovieAccountUseCase,
        fetchUserListsUseCase: any FetchUserListsUseCase,
        fetchListsContainingMovieUseCase: any FetchListsContainingMovieUseCase,
        addMovieToListUseCase: any AddMovieToListUseCase,
        removeMovieFromListUseCase: any RemoveMovieFromListUseCase,
        sessionIDProvider: @escaping () -> String?
    ) {
        _viewModel = StateObject(
            wrappedValue: MovieDetailsViewModel(
                movieID: movieID,
                mediaType: mediaType,
                fetchMovieDetails: fetchMovieDetailsUseCase,
                fetchAccountStates: fetchAccountStatesUseCase,
                updateMovieAccount: updateMovieAccountUseCase,
                fetchUserLists: fetchUserListsUseCase,
                fetchListsContainingMovie: fetchListsContainingMovieUseCase,
                sessionIDProvider: sessionIDProvider
            )
        )

        self.fetchUserListsUseCase = fetchUserListsUseCase
        self.fetchListsContainingMovieUseCase = fetchListsContainingMovieUseCase
        self.addMovieToListUseCase = addMovieToListUseCase
        self.removeMovieFromListUseCase = removeMovieFromListUseCase
    }

    // MARK: - Body

    var body: some View {
        MovieDetailsView(
            state: viewModel.state,
            onRetry: {
                Task {
                    await viewModel.retry()
                }
            },
            isFavorite: viewModel.isFavorite,
            isInWatchlist: viewModel.isInWatchlist,
            isInList: viewModel.isInList,
            showsAddToList: viewModel.supportsLists,
            onFavoriteTap: {
                Task {
                    await viewModel.toggleFavorite()
                }
            },
            onWatchlistTap: {
                Task {
                    await viewModel.toggleWatchlist()
                }
            },
            onAddToListTap: {
                openAddToList()
            }
        )
        .task {
            await viewModel.loadIfNeeded()
        }
        .sheet(
            isPresented: $isShowingAddToList,
            onDismiss: {
                Task {
                    await viewModel.refreshListMembership()
                }
            }
        ) {
            addToListSheet
        }
        .alert(
            "Action Failed",
            isPresented: Binding(
                get: { viewModel.actionErrorMessage != nil },
                set: { if !$0 { viewModel.clearActionError() } }
            )
        ) {
            Button("OK") {
                viewModel.clearActionError()
            }
        } message: {
            Text(viewModel.actionErrorMessage ?? "")
        }
    }

    // MARK: - Add To List

    private func openAddToList() {
        guard let sessionID = viewModel.sessionID, !sessionID.isEmpty else {
            viewModel.showSignInRequired(for: "Lists")
            return
        }

        isShowingAddToList = true
    }

    @ViewBuilder
    private var addToListSheet: some View {
        if let sessionID = viewModel.sessionID {
            AddToListFlowView(
                viewModel: AddToListViewModel(
                    movieID: viewModel.movieID,
                    sessionID: sessionID,
                    fetchUserLists: fetchUserListsUseCase,
                    fetchListsContainingMovie: fetchListsContainingMovieUseCase,
                    addMovieToList: addMovieToListUseCase,
                    removeMovieFromList: removeMovieFromListUseCase
                ),
                onSaved: {
                    isShowingAddToList = false
                },
                onClose: {
                    isShowingAddToList = false
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color(white: 0.11))
        }
    }
}

// MARK: - Preview

#Preview("Movie Details Flow") {
    let accountRepository = DefaultAccountRepository()

    NavigationStack {
        MovieDetailsFlowView(
            movieID: 155,
            fetchMovieDetailsUseCase: DefaultFetchMovieDetailsUseCase(
                repository: DefaultMovieDetailsRepository()
            ),
            fetchAccountStatesUseCase: DefaultFetchMovieAccountStatesUseCase(
                repository: accountRepository
            ),
            updateMovieAccountUseCase: DefaultUpdateMovieAccountUseCase(
                repository: accountRepository
            ),
            fetchUserListsUseCase: DefaultFetchUserListsUseCase(
                repository: accountRepository
            ),
            fetchListsContainingMovieUseCase: DefaultFetchListsContainingMovieUseCase(
                repository: accountRepository
            ),
            addMovieToListUseCase: DefaultAddMovieToListUseCase(
                repository: accountRepository
            ),
            removeMovieFromListUseCase: DefaultRemoveMovieFromListUseCase(
                repository: accountRepository
            ),
            sessionIDProvider: { nil }
        )
    }
}

//
//  MovieDetailsDIContainer.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Movie Details Dependency Injection Container

@MainActor
final class MovieDetailsDIContainer {

    // MARK: - Dependencies

    private let detailsRepository: any MovieDetailsRepository
    private let accountRepository: any AccountRepository

    // MARK: - Initialization

    init(
        detailsRepository: any MovieDetailsRepository = DefaultMovieDetailsRepository(),
        accountRepository: any AccountRepository = DefaultAccountRepository()
    ) {
        self.detailsRepository = detailsRepository
        self.accountRepository = accountRepository
    }

    // MARK: - Use Cases

    func makeFetchMovieDetailsUseCase() -> any FetchMovieDetailsUseCase {
        DefaultFetchMovieDetailsUseCase(repository: detailsRepository)
    }

    func makeFetchMovieAccountStatesUseCase() -> any FetchMovieAccountStatesUseCase {
        DefaultFetchMovieAccountStatesUseCase(repository: accountRepository)
    }

    func makeUpdateMovieAccountUseCase() -> any UpdateMovieAccountUseCase {
        DefaultUpdateMovieAccountUseCase(repository: accountRepository)
    }

    func makeFetchUserListsUseCase() -> any FetchUserListsUseCase {
        DefaultFetchUserListsUseCase(repository: accountRepository)
    }

    func makeFetchListsContainingMovieUseCase() -> any FetchListsContainingMovieUseCase {
        DefaultFetchListsContainingMovieUseCase(repository: accountRepository)
    }

    func makeAddMovieToListUseCase() -> any AddMovieToListUseCase {
        DefaultAddMovieToListUseCase(repository: accountRepository)
    }
    func makeRemoveMovieFromListUseCase() -> any RemoveMovieFromListUseCase {
        DefaultRemoveMovieFromListUseCase(repository: accountRepository)
    }

    // MARK: - Movie Details Flow

    func makeMovieDetailsFlowView(
        movieID: Int,
        mediaType: MediaType = .movie
    ) -> MovieDetailsFlowView {
        MovieDetailsFlowView(
            movieID: movieID,
            mediaType: mediaType,
            fetchMovieDetailsUseCase: makeFetchMovieDetailsUseCase(),
            fetchAccountStatesUseCase: makeFetchMovieAccountStatesUseCase(),
            updateMovieAccountUseCase: makeUpdateMovieAccountUseCase(),
            fetchUserListsUseCase: makeFetchUserListsUseCase(),
            fetchListsContainingMovieUseCase: makeFetchListsContainingMovieUseCase(),
            addMovieToListUseCase: makeAddMovieToListUseCase(),
            removeMovieFromListUseCase: makeRemoveMovieFromListUseCase(),
            sessionIDProvider: {
                KeychainManager.shared.read(for: .sessionId)
            }
        )
    }
}

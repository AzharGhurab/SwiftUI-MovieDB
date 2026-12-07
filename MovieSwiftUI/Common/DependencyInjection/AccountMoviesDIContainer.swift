//
//  AccountMoviesDIContainer.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Account Movies DI Container

@MainActor
final class AccountMoviesDIContainer {

    // MARK: - Repository

    private lazy var accountRepository: any AccountRepository =
        DefaultAccountRepository()

    // MARK: - Use Cases

    private func makeFetchAccountMoviesUseCase() -> any FetchAccountMoviesUseCase {
        DefaultFetchAccountMoviesUseCase(
            repository: accountRepository
        )
    }

    private func makeUpdateMovieAccountUseCase() -> any UpdateMovieAccountUseCase {
        DefaultUpdateMovieAccountUseCase(
            repository: accountRepository
        )
    }

    // MARK: - ViewModel

    func makeAccountMoviesViewModel(
        action: MovieAccountAction
    ) -> AccountMoviesViewModel {
        AccountMoviesViewModel(
            action: action,
            fetchAccountMovies: makeFetchAccountMoviesUseCase(),
            updateMovieAccount: makeUpdateMovieAccountUseCase()
        )
    }

    // MARK: - Flow

    func makeAccountMoviesFlowView(
        action: MovieAccountAction
    ) -> AccountMoviesFlowView {
        AccountMoviesFlowView(
            viewModel: self.makeAccountMoviesViewModel(action: action)
        )
    }
}

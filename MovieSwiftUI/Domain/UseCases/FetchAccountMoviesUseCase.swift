//
//  FetchAccountMoviesUseCase.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Fetch Account Movies Use Case

protocol FetchAccountMoviesUseCase: Sendable {

    func execute(
        action: MovieAccountAction,
        mediaType: MediaType,
        page: Int,
        sessionID: String
    ) async throws -> MoviesPage
}

// MARK: - Default Implementation

struct DefaultFetchAccountMoviesUseCase: FetchAccountMoviesUseCase {

    // MARK: - Dependencies

    private let repository: any AccountRepository

    // MARK: - Initialization

    init(repository: any AccountRepository) {
        self.repository = repository
    }

    // MARK: - Execute

    func execute(
        action: MovieAccountAction,
        mediaType: MediaType,
        page: Int,
        sessionID: String
    ) async throws -> MoviesPage {

        try await repository.fetchAccountMovies(
            action: action,
            mediaType: mediaType,
            page: page,
            sessionID: sessionID
        )
    }
}

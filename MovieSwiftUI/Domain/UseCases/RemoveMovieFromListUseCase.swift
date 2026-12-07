//
//  RemoveMovieFromListUseCase.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Remove Movie From List Use Case

protocol RemoveMovieFromListUseCase: Sendable {

    func execute(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws
}

// MARK: - Default Implementation

struct DefaultRemoveMovieFromListUseCase: RemoveMovieFromListUseCase {

    // MARK: - Dependencies

    private let repository: any AccountRepository

    // MARK: - Initialization

    init(repository: any AccountRepository) {
        self.repository = repository
    }

    // MARK: - Execute

    func execute(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws {

        try await repository.removeMovieFromList(
            movieID: movieID,
            listID: listID,
            sessionID: sessionID
        )
    }
}

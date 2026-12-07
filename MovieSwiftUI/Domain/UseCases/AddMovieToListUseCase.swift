//
//  AddMovieToListUseCase.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Add Movie To List Use Case

protocol AddMovieToListUseCase: Sendable {

    func execute(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws
}

// MARK: - Default Implementation

struct DefaultAddMovieToListUseCase: AddMovieToListUseCase {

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

        try await repository.addMovieToList(
            movieID: movieID,
            listID: listID,
            sessionID: sessionID
        )
    }
}

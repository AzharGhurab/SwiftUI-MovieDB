//
//  FetchListsContainingMovieUseCase.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Fetch Lists Containing Movie Use Case

protocol FetchListsContainingMovieUseCase: Sendable {

    func execute(
        movieID: Int,
        lists: [UserList],
        sessionID: String
    ) async throws -> Set<Int>
}

// MARK: - Default Implementation

struct DefaultFetchListsContainingMovieUseCase: FetchListsContainingMovieUseCase {

    // MARK: - Dependencies

    private let repository: any AccountRepository

    // MARK: - Initialization

    init(repository: any AccountRepository) {
        self.repository = repository
    }

    // MARK: - Execute

    func execute(
        movieID: Int,
        lists: [UserList],
        sessionID: String
    ) async throws -> Set<Int> {

        try await withThrowingTaskGroup(of: (Int, Bool).self) { group in

            for list in lists {
                group.addTask {
                    let isPresent = try await repository.isMovieInList(
                        movieID: movieID,
                        listID: list.id,
                        sessionID: sessionID
                    )
                    return (list.id, isPresent)
                }
            }

            var result = Set<Int>()

            for try await (listID, isPresent) in group where isPresent {
                result.insert(listID)
            }

            return result
        }
    }
}

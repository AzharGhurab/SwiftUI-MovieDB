//
//  DefaultAccountRepository.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 29/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//


import Foundation

// MARK: - Account Repository Error

enum AccountRepositoryError: LocalizedError {
    case invalidSession
    case operationFailed(String)
    case missingListID

    var errorDescription: String? {
        switch self {
        case .invalidSession:
            return "Please sign in to your TMDB account."

        case .operationFailed(let message):
            return message

        case .missingListID:
            return "TMDB did not return a list ID."
        }
    }
}

// MARK: - Default Account Repository

final class DefaultAccountRepository: AccountRepository {

    // MARK: - Dependencies

    private let client: NetworkClient

    // MARK: - Initialization

    init(client: NetworkClient = NetworkClient()) {
        self.client = client
    }

    // MARK: - Account Details

    private func fetchAccountID(
        sessionID: String
    ) async throws -> Int {

        try validateSession(sessionID)

        let response: AccountDetailsResponseDTO =
            try await client.request(
                AccountEndpoint.accountDetails(
                    sessionID: sessionID
                )
            )

        return response.accountID
    }
    // MARK: - Fetch User Profile

    func fetchUserProfile(
        sessionID: String
    ) async throws -> UserProfile {

        try validateSession(sessionID)

        let response: AccountDetailsResponseDTO =
            try await client.request(
                AccountEndpoint.accountDetails(
                    sessionID: sessionID
                )
            )

        return response.toDomain()
    }

    // MARK: - Movie Account States

    func fetchMovieAccountStates(
        movieID: Int,
        mediaType: MediaType,
        sessionID: String
    ) async throws -> MovieAccountStates {

        try validateSession(sessionID)

        let response: MovieAccountStatesResponseDTO =
            try await client.request(
                AccountEndpoint.movieAccountStates(
                    movieID: movieID,
                    sessionID: sessionID,
                    mediaType: mediaType
                )
            )
        return response.toDomain()
    }

    // MARK: - Update Favorite / Watchlist

    func updateMovie(
        movieID: Int,
        action: MovieAccountAction,
        isAdded: Bool,
        mediaType: MediaType,
        sessionID: String
    ) async throws {

        let accountID = try await fetchAccountID(
            sessionID: sessionID
        )

        let response: AccountStatusResponseDTO =
            try await client.request(
                AccountEndpoint.updateMovie(
                    accountID: accountID,
                    movieID: movieID,
                    action: action,
                    isAdded: isAdded,
                    sessionID: sessionID,
                    mediaType: mediaType
                )
            )

        try validateStatus(response)
    }

    // MARK: - Fetch Favorites / Watchlist

    func fetchAccountMovies(
        action: MovieAccountAction,
        mediaType: MediaType,
        page: Int,
        sessionID: String
    ) async throws -> MoviesPage {

        let accountID = try await fetchAccountID(
            sessionID: sessionID
        )

        let endpoint = AccountEndpoint.accountMovies(
            accountID: accountID,
            action: action,
            mediaType: mediaType,
            page: page,
            sessionID: sessionID
        )

        switch mediaType {
        case .movie:
            let response: MoviesPageResponseDTO =
                try await client.request(endpoint)
            return response.toDomain()

        case .tv:
            let response: TVPageResponseDTO =
                try await client.request(endpoint)
            return response.toDomain()
        }
    }
    // MARK: - Fetch User Lists

    func fetchUserLists(
        sessionID: String
    ) async throws -> [UserList] {

        let accountID = try await fetchAccountID(
            sessionID: sessionID
        )

        let response: UserListsResponseDTO =
            try await client.request(
                AccountEndpoint.userLists(
                    accountID: accountID,
                    sessionID: sessionID
                )
            )

        return response.results.map { list in
            UserList(
                id: list.id,
                name: list.name,
                description: list.description ?? "",
                itemCount: list.itemCount,
                posterPath: list.posterPath,
                updatedAt: nil
            )
        }
    }
    // MARK: - Fetch List Details

    func fetchListDetails(
        listID: Int,
        sessionID: String
    ) async throws -> UserListDetails {

        try validateSession(sessionID)

        let response: ListDetailsResponseDTO =
            try await client.request(
                AccountEndpoint.listDetails(
                    listID: listID,
                    sessionID: sessionID
                )
            )

        return response.toDomain()
    }
    // MARK: - Create List

    func createList(
        name: String,
        description: String,
        sessionID: String
    ) async throws -> Int {

        try validateSession(sessionID)

        let response: CreateUserListResponseDTO =
            try await client.request(
                AccountEndpoint.createList(
                    name: name,
                    description: description,
                    sessionID: sessionID
                )
            )

        guard [1, 12].contains(response.statusCode) else {
            throw AccountRepositoryError.operationFailed(
                response.statusMessage
            )
        }

        guard let listID = response.listID else {
            throw AccountRepositoryError.missingListID
        }

        return listID
    }
    // MARK: - Delete List

    func deleteList(
        listID: Int,
        sessionID: String
    ) async throws {

        try validateSession(sessionID)

        let response: AccountStatusResponseDTO =
            try await client.request(
                AccountEndpoint.deleteList(
                    listID: listID,
                    sessionID: sessionID
                )
            )

        try validateStatus(response)
    }

    // MARK: - Add Movie to List

    func addMovieToList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws {

        try validateSession(sessionID)

        let response: AccountStatusResponseDTO =
            try await client.request(
                AccountEndpoint.addMovie(
                    listID: listID,
                    movieID: movieID,
                    sessionID: sessionID
                )
            )

        try validateStatus(response)
    }

    // MARK: - Remove Movie from List

    func removeMovieFromList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws {

        try validateSession(sessionID)

        let response: AccountStatusResponseDTO =
            try await client.request(
                AccountEndpoint.removeMovie(
                    listID: listID,
                    movieID: movieID,
                    sessionID: sessionID
                )
            )

        try validateStatus(response)
    }
    // MARK: - Is Movie In List

    func isMovieInList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws -> Bool {

        try validateSession(sessionID)

        let response: ListItemStatusResponseDTO =
            try await client.request(
                AccountEndpoint.listItemStatus(
                    listID: listID,
                    movieID: movieID,
                    sessionID: sessionID
                )
            )

        return response.itemPresent
    }

    // MARK: - Helpers

    private func validateSession(
        _ sessionID: String
    ) throws {
        guard !sessionID
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty else {
            throw AccountRepositoryError.invalidSession
        }
    }

    private func validateStatus(
        _ response: AccountStatusResponseDTO
    ) throws {
        guard response.isSuccessful else {
            throw AccountRepositoryError.operationFailed(
                response.statusMessage
            )
        }
    }
}

// MARK: - User Lists Response DTO

private struct UserListsResponseDTO: Decodable {
    let results: [UserListItemDTO]
}

private struct UserListItemDTO: Decodable {
    let id: Int
    let name: String
    let description: String?
    let itemCount: Int
    let posterPath: String?
}

// MARK: - Create List Response DTO

private struct CreateUserListResponseDTO: Decodable {
    let statusCode: Int
    let statusMessage: String
    let listId: Int?

    var listID: Int? { listId }
}
// MARK: - List Item Status Response DTO

private struct ListItemStatusResponseDTO: Decodable {
    let itemPresent: Bool
}

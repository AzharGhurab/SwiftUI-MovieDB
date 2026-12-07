//
//  AccountEndpoint.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 29/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Account Endpoint

enum AccountEndpoint: APIEndpoint {

    // MARK: - Account Details

    case accountDetails(
        sessionID: String
    )

    // MARK: - Account States

    case movieAccountStates(
        movieID: Int,
        sessionID: String,
        mediaType: MediaType = .movie
    )

    // MARK: - Favorites & Watchlist

    case updateMovie(
        accountID: Int,
        movieID: Int,
        action: MovieAccountAction,
        isAdded: Bool,
        sessionID: String,
        mediaType: MediaType = .movie
    )

    case accountMovies(
        accountID: Int,
        action: MovieAccountAction,
        mediaType: MediaType,
        page: Int,
        sessionID: String
    )

    // MARK: - User Lists

    case userLists(
        accountID: Int,
        sessionID: String
    )
    case listDetails(
        listID: Int,
        sessionID: String
    )

    case listItemStatus(
        listID: Int,
        movieID: Int,
        sessionID: String
    )

    case createList(
        name: String,
        description: String,
        sessionID: String
    )

    case addMovie(
        listID: Int,
        movieID: Int,
        sessionID: String
    )

    case removeMovie(
        listID: Int,
        movieID: Int,
        sessionID: String
    )
    case deleteList(
        listID: Int,
        sessionID: String
    )

    // MARK: - Path

    var path: String {
        switch self {

        case .accountDetails:
            return "account"

        case .movieAccountStates(let movieID, _, let mediaType):
            return "\(mediaType.rawValue)/\(movieID)/account_states"

        case .updateMovie(let accountID, _, let action, _, _, _):
            switch action {
            case .favorite:
                return "account/\(accountID)/favorite"

            case .watchlist:
                return "account/\(accountID)/watchlist"
            }

        case .accountMovies(let accountID, let action, let mediaType, _, _):
            let section: String

            switch action {
            case .favorite:
                section = "favorite"

            case .watchlist:
                section = "watchlist"
            }

            let kind = mediaType == .movie ? "movies" : "tv"

            return "account/\(accountID)/\(section)/\(kind)"

        case .userLists(let accountID, _):
            return "account/\(accountID)/lists"
            
        case .listDetails(let listID, _):
            return "list/\(listID)"

        case .listItemStatus(let listID, _, _):
            return "list/\(listID)/item_status"

        case .createList:
            return "list"

        case .addMovie(let listID, _, _):
            return "list/\(listID)/add_item"

        case .removeMovie(let listID, _, _):
            return "list/\(listID)/remove_item"

        case .deleteList(let listID, _):
            return "list/\(listID)"
        }
    }

    // MARK: - HTTP Method

    var method: HTTPMethod {
        switch self {

        case .accountDetails,
             .movieAccountStates,
             .accountMovies,
             .userLists,
             .listDetails,
             .listItemStatus:
            return .get

        case .updateMovie,
             .createList,
             .addMovie,
             .removeMovie:
            return .post

        case .deleteList:
            return .delete
        }
    }

    // MARK: - Query Items

    var queryItems: [URLQueryItem] {
        let sessionID: String

        switch self {
            
        case .accountDetails(let session):
            sessionID = session

        case .movieAccountStates(_, let session, _):
            sessionID = session

        case .updateMovie(_, _, _, _, let session, _):
            sessionID = session

        case .accountMovies(_, _, _, _, let session):
            sessionID = session

        case .userLists(_, let session):
            sessionID = session
            
        case .listDetails(_, let session):
            sessionID = session

        case .listItemStatus(_, _, let session):
            sessionID = session

        case .createList(_, _, let session):
            sessionID = session
            
        case .addMovie(_, _, let session):
            sessionID = session
            
        case .removeMovie(_, _, let session):
            sessionID = session
            
            
        case .deleteList(_, let session):
            sessionID = session
        }

        var items = [
            URLQueryItem(
                name: "session_id",
                value: sessionID
            )
        ]

        if case .listItemStatus(_, let movieID, _) = self {
            items.append(
                URLQueryItem(
                    name: "movie_id",
                    value: String(movieID)
                )
            )
        }

        if case .accountMovies(_, _, _, let page, _) = self {
            items.append(
                URLQueryItem(
                    name: "page",
                    value: String(page)
                )
            )
        }

        return items
    }

    // MARK: - Request Body

    var body: Data? {
        switch self {
        case .accountDetails,
             .movieAccountStates,
             .accountMovies,
             .userLists,
             .listDetails,
             .listItemStatus,
             .deleteList:
            return nil

        case .updateMovie(
            _,
            let movieID,
            let action,
            let isAdded,
            _,
            let mediaType
        ):
            let actionKey: String

            switch action {
            case .favorite:
                actionKey = "favorite"

            case .watchlist:
                actionKey = "watchlist"
            }

            return makeJSON([
                "media_type": mediaType.rawValue,
                "media_id": movieID,
                actionKey: isAdded
            ])

        case .createList(let name, let description, _):
            return makeJSON([
                "name": name,
                "description": description,
                "language": "en"
            ])

        case .addMovie(_, let movieID, _),
             .removeMovie(_, let movieID, _):
            return makeJSON([
                "media_id": movieID
            ])
        }
    }

    // MARK: - JSON Helper

    private func makeJSON(
        _ dictionary: [String: Any]
    ) -> Data? {
        try? JSONSerialization.data(
            withJSONObject: dictionary
        )
    }
}

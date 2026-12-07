//
//  AccountRepository.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 29/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//


import Foundation

// MARK: - Account Repository

protocol AccountRepository: Sendable {

    // MARK: - Movie Account States

    func fetchMovieAccountStates(
        movieID: Int,
        mediaType: MediaType,
        sessionID: String
    ) async throws -> MovieAccountStates

    // MARK: - Account Profile

    func fetchUserProfile(
        sessionID: String
    ) async throws -> UserProfile
    // MARK: - Favorites & Watchlist

    func updateMovie(
        movieID: Int,
        action: MovieAccountAction,
        isAdded: Bool,
        mediaType: MediaType,
        sessionID: String
    ) async throws

    func fetchAccountMovies(
        action: MovieAccountAction,
        mediaType: MediaType,
        page: Int,
        sessionID: String
    ) async throws -> MoviesPage
    
    // MARK: - User Lists

    func fetchUserLists(
        sessionID: String
    ) async throws -> [UserList]
    
    func fetchListDetails(
        listID: Int,
        sessionID: String
    ) async throws -> UserListDetails
    func createList(
        name: String,
        description: String,
        sessionID: String
    ) async throws -> Int

    func deleteList(
        listID: Int,
        sessionID: String
    ) async throws

    func addMovieToList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws

    func removeMovieFromList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws
    
    func isMovieInList(
        movieID: Int,
        listID: Int,
        sessionID: String
    ) async throws -> Bool
}


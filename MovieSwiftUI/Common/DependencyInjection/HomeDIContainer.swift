//
//  HomeDIContainer.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 25/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Home Dependency Injection Container

@MainActor
final class HomeDIContainer {

    // MARK: - Dependencies

    private let repository: any MovieListRepository

    private let genreRepository: any GenreRepository

    private let movieDetailsContainer: MovieDetailsDIContainer

    // MARK: - Initialization

    init(
        repository: any MovieListRepository = DefaultMovieListRepository(),
        genreRepository: any GenreRepository = DefaultGenreRepository(),
        movieDetailsContainer: MovieDetailsDIContainer? = nil
    ) {
        self.repository = repository
        self.genreRepository = genreRepository
        self.movieDetailsContainer = movieDetailsContainer ?? MovieDetailsDIContainer()
    }

    // MARK: - Home Use Cases

    func makeFetchHomeSectionsUseCase() -> any FetchHomeSectionsUseCase {
        DefaultFetchHomeSectionsUseCase(
            repository: repository
        )
    }

    func makeFetchMoviesUseCase() -> any FetchMoviesUseCase {
        DefaultFetchMoviesUseCase(
            repository: repository
        )
    }

    // MARK: - Genres Use Case

    func makeFetchGenresUseCase() -> any FetchGenresUseCase {
        DefaultFetchGenresUseCase(
            repository: genreRepository
        )
    }

    // MARK: - Home Flow

    func makeHomeFlowView() -> HomeFlowView {
        HomeFlowView(
            fetchSectionsUseCase: makeFetchHomeSectionsUseCase(),
            fetchMoviesUseCase: makeFetchMoviesUseCase(),
            fetchGenresUseCase: makeFetchGenresUseCase(),
            makeMovieDetailsFlow: { [movieDetailsContainer] movieID in
                movieDetailsContainer.makeMovieDetailsFlowView(movieID: movieID)
            }
        )
    }
}

//
//  SearchDIContainer.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import Foundation

// MARK: - Search Dependency Injection Container

@MainActor
final class SearchDIContainer {

    // MARK: - Dependencies

    private let searchRepository: any SearchRepository
    private let genreRepository: any GenreRepository
    private let movieDetailsContainer: MovieDetailsDIContainer

    // MARK: - Initialization

    init(
        searchRepository: any SearchRepository = DefaultSearchRepository(),
        genreRepository: any GenreRepository = DefaultGenreRepository(),
        movieDetailsContainer: MovieDetailsDIContainer? = nil
    ) {
        self.searchRepository = searchRepository
        self.genreRepository = genreRepository
        self.movieDetailsContainer = movieDetailsContainer ?? MovieDetailsDIContainer()
    }

    // MARK: - Use Cases

    func makeSearchMoviesUseCase() -> any SearchMoviesUseCase {
        DefaultSearchMoviesUseCase(repository: searchRepository)
    }

    func makeFetchGenresUseCase() -> any FetchGenresUseCase {
        DefaultFetchGenresUseCase(repository: genreRepository)
    }

    // MARK: - ViewModel

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(
            searchMovies: makeSearchMoviesUseCase(),
            fetchGenres: makeFetchGenresUseCase()
        )
    }

    // MARK: - Search Flow

    func makeSearchFlowView() -> SearchFlowView {
        SearchFlowView(
            viewModel: self.makeSearchViewModel(),
            makeMovieDetailsFlow: { [movieDetailsContainer] movieID, mediaType in
                movieDetailsContainer.makeMovieDetailsFlowView(
                    movieID: movieID,
                    mediaType: mediaType
                )
            }
        )
    }
}

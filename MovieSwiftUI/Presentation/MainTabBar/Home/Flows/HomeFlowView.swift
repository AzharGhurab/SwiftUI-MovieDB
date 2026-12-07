//
//  HomeFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 25/05/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Home Flow View

struct HomeFlowView: View {

    // MARK: - Dependencies

    @StateObject private var viewModel: HomeViewModel

    private let fetchMoviesUseCase: any FetchMoviesUseCase
    private let fetchGenresUseCase: any FetchGenresUseCase

    private let makeMovieDetailsFlow: (Int) -> MovieDetailsFlowView

    // MARK: - Initialization

    init(
        fetchSectionsUseCase: any FetchHomeSectionsUseCase,
        fetchMoviesUseCase: any FetchMoviesUseCase,
        fetchGenresUseCase: any FetchGenresUseCase,
        makeMovieDetailsFlow: @escaping (Int) -> MovieDetailsFlowView
    ) {
        _viewModel = StateObject(
            wrappedValue: HomeViewModel(
                fetchSections: fetchSectionsUseCase
            )
        )

        self.fetchMoviesUseCase = fetchMoviesUseCase
        self.fetchGenresUseCase = fetchGenresUseCase
        self.makeMovieDetailsFlow = makeMovieDetailsFlow
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            HomeView(
                sections: viewModel.sections,
                isLoading: viewModel.isLoading
            )
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.loadIfNeeded()
            }
            .refreshable {
                await viewModel.load()
            }
            .navigationDestination(for: MovieCategory.self) { category in
                SeeAllFlowView(
                    category: category,
                    fetchMoviesUseCase: fetchMoviesUseCase,
                    fetchGenresUseCase: fetchGenresUseCase
                )
            }
            .navigationDestination(for: MovieSummary.self) { movie in
                makeMovieDetailsFlow(movie.id)
            }
        }
    }
}

// MARK: - Preview

#Preview("Home") {
    let detailsContainer = MovieDetailsDIContainer()

    HomeFlowView(
        fetchSectionsUseCase: DefaultFetchHomeSectionsUseCase(
            repository: DefaultMovieListRepository()
        ),
        fetchMoviesUseCase: DefaultFetchMoviesUseCase(
            repository: DefaultMovieListRepository()
        ),
        fetchGenresUseCase: DefaultFetchGenresUseCase(
            repository: DefaultGenreRepository()
        ),
        makeMovieDetailsFlow: { movieID in
            detailsContainer.makeMovieDetailsFlowView(movieID: movieID)
        }
    )
}

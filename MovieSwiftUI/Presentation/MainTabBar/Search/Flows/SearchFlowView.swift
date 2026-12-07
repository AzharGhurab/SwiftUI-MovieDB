//
//  SearchFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Search Flow View

struct SearchFlowView: View {

    // MARK: - Dependencies

    @StateObject private var viewModel: SearchViewModel

    private let makeMovieDetailsFlow: (Int, MediaType) -> MovieDetailsFlowView

    // MARK: - Initialization

    init(
        viewModel: @autoclosure @escaping () -> SearchViewModel,
        makeMovieDetailsFlow: @escaping (Int, MediaType) -> MovieDetailsFlowView
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.makeMovieDetailsFlow = makeMovieDetailsFlow
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            SearchView(viewModel: viewModel)
                .navigationDestination(for: MovieSummary.self) { movie in
                    makeMovieDetailsFlow(movie.id, movie.mediaType)
                }
        }
    }
}

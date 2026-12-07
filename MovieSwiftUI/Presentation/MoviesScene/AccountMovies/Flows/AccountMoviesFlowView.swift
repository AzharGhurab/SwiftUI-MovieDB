//
//  AccountMoviesFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Account Movies Flow View

struct AccountMoviesFlowView: View {

    // MARK: - Properties

    @StateObject private var viewModel: AccountMoviesViewModel

    // MARK: - State

    @State private var movieToRemove: MovieSummary?

    // MARK: - Initialization

    init(viewModel: @autoclosure @escaping () -> AccountMoviesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    // MARK: - Body

    var body: some View {
        AccountMoviesView(
            title: viewModel.title,
            selectedType: viewModel.selectedType,
            phase: viewModel.currentContent.phase,
            movies: viewModel.visibleMovies,
            isEditing: viewModel.isEditing,
            isLoadingMore: viewModel.currentContent.isLoadingMore,
            onSelectType: { type in
                Task { await viewModel.select(type) }
            },
            onRemove: { movie in
                movieToRemove = movie
            },
            onMovieAppear: { movie in
                Task { await viewModel.loadMoreIfNeeded(after: movie) }
            },
            onRetry: {
                Task { await viewModel.reload() }
            }
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                navigationButton
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            await viewModel.reload()
        }
        .alert(
            "Delete Movie",
            isPresented: Binding(
                get: { movieToRemove != nil },
                set: { if !$0 { movieToRemove = nil } }
            ),
            presenting: movieToRemove
        ) { movie in
            Button("Cancel", role: .cancel) {}

            Button("Delete", role: .destructive) {
                viewModel.stageRemoval(of: movie)
            }
        } message: { movie in
            Text("Are you sure you want to delete \"\(movie.title)\"?")
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Navigation Button

    @ViewBuilder
    private var navigationButton: some View {
        if viewModel.isEditing {
            Button("Save") {
                Task { await viewModel.save() }
            }
            .disabled(viewModel.isSaving)
        } else if viewModel.canEdit {
            Button("Edit") {
                viewModel.startEditing()
            }
        }
    }
}

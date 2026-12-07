//
//  ListDetailsFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 04/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - List Details Flow View

struct ListDetailsFlowView: View {

    // MARK: - Properties

    @StateObject private var viewModel: ListDetailsViewModel

    // MARK: - Initialization

    init(viewModel: @autoclosure @escaping () -> ListDetailsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    // MARK: - Body

    var body: some View {
        ListDetailsView(
            title: viewModel.list.name,
            state: viewModel.state,
            isEditing: viewModel.isEditing,
            selectedMovieIDs: viewModel.selectedMovieIDs,
            toastMessage: viewModel.toastMessage,
            onMovieTap: { viewModel.toggleSelection(of: $0) },
            onRetry: { Task { await viewModel.load() } }
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                navigationButton
            }
        }
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.load()
        }
        .alert(
            "Couldn't remove movies",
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
            if viewModel.hasSelection {
                Button("Delete") {
                    Task { await viewModel.deleteSelected() }
                }
                .foregroundStyle(.red)
                .disabled(viewModel.isDeleting)
            } else {
                Button("Cancel") {
                    viewModel.cancelEditing()
                }
                .disabled(viewModel.isDeleting)
            }
        } else if viewModel.canEdit {
            Button("Edit") {
                viewModel.startEditing()
            }
        }
    }
}

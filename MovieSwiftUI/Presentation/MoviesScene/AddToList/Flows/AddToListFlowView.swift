//
//  AddToListFlowView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Add To List Flow View

struct AddToListFlowView: View {

    // MARK: - Dependencies

    @StateObject private var viewModel: AddToListViewModel

    private let onSaved: () -> Void
    private let onClose: () -> Void

    // MARK: - Initialization

    init(
        viewModel: @autoclosure @escaping () -> AddToListViewModel,
        onSaved: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onSaved = onSaved
        self.onClose = onClose
    }

    // MARK: - Body

    var body: some View {
        AddToListView(
            state: viewModel.state,
            selectedListIDs: viewModel.selectedListIDs,
            savedListIDs: viewModel.savedListIDs,
            isSubmitting: viewModel.isSubmitting,
            canSubmit: viewModel.canSubmit,
            onToggle: { list in
                viewModel.toggle(list)
            },
            onDone: {
                Task {
                    if await viewModel.submit() {
                        onSaved()
                    }
                }
            },
            onClose: onClose,
            onRetry: {
                Task { await viewModel.load() }
            }
        )
        .task {
            await viewModel.loadIfNeeded()
        }
        .alert(
            "Couldn't Update Lists",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.clearError() } }
            )
        ) {
            Button("OK") {
                viewModel.clearError()
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

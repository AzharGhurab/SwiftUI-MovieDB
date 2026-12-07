//
//  AccountMoviesView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Account Movies View

struct AccountMoviesView: View {

    // MARK: - Properties

    let title: String
    let selectedType: MediaType
    let phase: AccountMoviesViewModel.Phase
    let movies: [MovieSummary]
    let isEditing: Bool
    let isLoadingMore: Bool

    let onSelectType: (MediaType) -> Void
    let onRemove: (MovieSummary) -> Void
    let onMovieAppear: (MovieSummary) -> Void
    let onRetry: () -> Void

    // MARK: - Layout

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12, alignment: .top),
        count: 3
    )

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            typeTabs

            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    // MARK: - Type Tabs (Movies / TV Shows)

    private var typeTabs: some View {
        HStack(spacing: 10) {
            ForEach(MediaType.allCases, id: \.self) { type in
                let isSelected = selectedType == type

                Button {
                    onSelectType(type)
                } label: {
                    Text(type.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            isSelected ? Color.white : Color.white.opacity(0.75)
                        )
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                        .background(
                            Capsule().fill(
                                isSelected
                                    ? AppTheme.accent
                                    : Color.white.opacity(0.08)
                            )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch phase {

        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .failed(let message):
            ContentUnavailableView {
                Label("Something went wrong", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Retry", action: onRetry)
            }

        case .loaded:
            if movies.isEmpty {
                emptyView
            } else {
                grid
            }
        }
    }

    // MARK: - Grid

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(movies) { movie in
                    AccountMovieCardView(
                        movie: movie,
                        isEditing: isEditing,
                        onRemove: { onRemove(movie) }
                    )
                    .onAppear {
                        onMovieAppear(movie)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .animation(.easeInOut(duration: 0.2), value: movies)

            if isLoadingMore {
                ProgressView()
                    .padding(.vertical, 16)
            }
        }
    }

    // MARK: - Empty

    private var emptyView: some View {
        ContentUnavailableView {
            Label("Nothing Here Yet", systemImage: "film")
        } description: {
            Text("\(selectedType.title) you add to \(title) will appear here.")
        }
    }
}

// MARK: - Preview

#Preview("Loaded") {
    NavigationStack {
        AccountMoviesView(
            title: "Favorites",
            selectedType: .movie,
            phase: .loaded,
            movies: (1...9).map {
                MovieSummary(
                    id: $0,
                    title: "Movie \($0)",
                    posterPath: nil,
                    voteAverage: 7.5,
                    genreIds: []
                )
            },
            isEditing: true,
            isLoadingMore: false,
            onSelectType: { _ in },
            onRemove: { _ in },
            onMovieAppear: { _ in },
            onRetry: {}
        )
    }
}

#Preview("Empty") {
    NavigationStack {
        AccountMoviesView(
            title: "Watchlist",
            selectedType: .tv,
            phase: .loaded,
            movies: [],
            isEditing: false,
            isLoadingMore: false,
            onSelectType: { _ in },
            onRemove: { _ in },
            onMovieAppear: { _ in },
            onRetry: {}
        )
    }
}

//
//  ListDetailsView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 04/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - List Details View

struct ListDetailsView: View {

    // MARK: - Properties

    let title: String
    let state: ListDetailsViewModel.State
    let isEditing: Bool
    let selectedMovieIDs: Set<Int>
    let toastMessage: String?
    let onMovieTap: (Int) -> Void
    let onRetry: () -> Void

    // MARK: - Layout

    private let columns = [
        GridItem(.adaptive(minimum: 110), spacing: 16, alignment: .top)
    ]

    // MARK: - Body

    var body: some View {
        Group {
            switch state {

            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .loaded(let details):
                if details.movies.isEmpty {
                    emptyView
                } else {
                    grid(details.movies)
                }

            case .failed(let message):
                ContentUnavailableView {
                    Label("Something went wrong", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Retry", action: onRetry)
                }
            }
        }
        .background(Color.black.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .overlay(alignment: .bottom) {
            if let toastMessage {
                toastView(toastMessage)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: toastMessage)
    }

    // MARK: - Grid

    private func grid(_ movies: [MovieSummary]) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(movies) { movie in
                    movieItem(movie)
                }
            }
            .padding(16)
        }
    }

    private func movieItem(_ movie: MovieSummary) -> some View {
        let isSelected = selectedMovieIDs.contains(movie.id)

        return VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                default:
                    ZStack {
                        Color(.tertiarySystemFill)

                        Image(systemName: "photo.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                if isEditing && isSelected {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppTheme.accent, lineWidth: 3)
                }
            }
            .overlay(alignment: .topTrailing) {
                if isEditing {
                    selectionIndicator(isSelected: isSelected)
                        .padding(8)
                }
            }

            Text(movie.title)
                .font(.subheadline)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if isEditing {
                onMovieTap(movie.id)
            }
        }
    }

    // MARK: - Selection Indicator

    @ViewBuilder
    private func selectionIndicator(isSelected: Bool) -> some View {
        if isSelected {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.white, AppTheme.accent)
        } else {
            Image(systemName: "circle")
                .font(.title2)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 2)
        }
    }

    // MARK: - Toast

    private func toastView(_ message: String) -> some View {
        Text(message)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color(white: 0.18))
            )
            .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
    }

    // MARK: - Empty

    private var emptyView: some View {
        ContentUnavailableView {
            Label("No Movies Yet", systemImage: "film")
        } description: {
            Text("Movies you add to this list will appear here.")
        }
    }
}

// MARK: - Preview

#Preview("Loaded") {
    NavigationStack {
        ListDetailsView(
            title: "Weekend Watchlist",
            state: .loaded(
                UserListDetails(
                    id: 1,
                    name: "Weekend Watchlist",
                    description: "",
                    movies: [
                        MovieSummary(id: 1, title: "Inception", posterPath: nil, voteAverage: 8.8, genreIds: []),
                        MovieSummary(id: 2, title: "Interstellar", posterPath: nil, voteAverage: 8.6, genreIds: [])
                    ]
                )
            ),
            isEditing: false,
            selectedMovieIDs: [],
            toastMessage: nil,
            onMovieTap: { _ in },
            onRetry: {}
        )
    }
}

#Preview("Editing") {
    NavigationStack {
        ListDetailsView(
            title: "Weekend Watchlist",
            state: .loaded(
                UserListDetails(
                    id: 1,
                    name: "Weekend Watchlist",
                    description: "",
                    movies: [
                        MovieSummary(id: 1, title: "Inception", posterPath: nil, voteAverage: 8.8, genreIds: []),
                        MovieSummary(id: 2, title: "Interstellar", posterPath: nil, voteAverage: 8.6, genreIds: [])
                    ]
                )
            ),
            isEditing: true,
            selectedMovieIDs: [1],
            toastMessage: "1 movie removed",
            onMovieTap: { _ in },
            onRetry: {}
        )
    }
}

#Preview("Empty") {
    NavigationStack {
        ListDetailsView(
            title: "Layan",
            state: .loaded(UserListDetails(id: 1, name: "Layan", description: "", movies: [])),
            isEditing: false,
            selectedMovieIDs: [],
            toastMessage: nil,
            onMovieTap: { _ in },
            onRetry: {}
        )
    }
}

//
//  AccountMovieCardView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 06/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//

import SwiftUI

// MARK: - Account Movie Card View

struct AccountMovieCardView: View {

    // MARK: - Properties

    let movie: MovieSummary
    let isEditing: Bool
    let onRemove: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Color.clear
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .overlay { poster }
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(alignment: .topTrailing) {
                    if isEditing {
                        removeButton
                            .padding(6)
                    }
                }

            Text(movie.title)
                .font(.system(size: 14))
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(
                    maxWidth: .infinity,
                    minHeight: 38,
                    alignment: .topLeading
                )
        }
    }

    // MARK: - Poster

    private var poster: some View {
        AsyncImage(url: movie.posterURL) { phase in
            switch phase {
            case .empty:
                placeholder
                    .overlay {
                        ProgressView()
                    }

            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()

            case .failure:
                placeholder

            @unknown default:
                placeholder
            }
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.25))
            .overlay {
                Image(systemName: "film")
                    .foregroundStyle(.gray)
            }
    }

    // MARK: - Remove Button

    private var removeButton: some View {
        Button(action: onRemove) {
            Image(systemName: "minus.circle.fill")
                .font(.title2)
                .foregroundStyle(.white, .red)
                .shadow(color: .black.opacity(0.4), radius: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 12) {
        AccountMovieCardView(
            movie: MovieSummary(
                id: 1,
                title: "Heart of the Beast",
                posterPath: nil,
                voteAverage: 7.6,
                genreIds: []
            ),
            isEditing: false,
            onRemove: {}
        )

        AccountMovieCardView(
            movie: MovieSummary(
                id: 2,
                title: "Inception",
                posterPath: nil,
                voteAverage: 8.8,
                genreIds: []
            ),
            isEditing: true,
            onRemove: {}
        )
    }
    .padding()
    .background(Color.black)
    .frame(width: 260)
}

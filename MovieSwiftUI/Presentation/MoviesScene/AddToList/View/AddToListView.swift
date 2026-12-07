//
//  AddToListView.swift
//  MovieSwiftUI
//
//  Created by Azhar Ghurab on 05/06/1448 AH.
//  Copyright © 1448 AH Alfian Losari. All rights reserved.
//


import SwiftUI

// MARK: - Add To List View

struct AddToListView: View {

    // MARK: - Properties

    let state: AddToListViewModel.State
    let selectedListIDs: Set<Int>
    let savedListIDs: Set<Int>
    let isSubmitting: Bool
    let canSubmit: Bool

    let onToggle: (UserList) -> Void
    let onDone: () -> Void
    let onClose: () -> Void
    let onRetry: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: 16) {
            header

            content

            doneButton
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.11).ignoresSafeArea())
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Add to List")
                .font(.title3.weight(.bold))

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.1), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch state {
        case .loading:
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .loaded(let lists):
            if lists.isEmpty {
                emptyView
            } else {
                listView(lists)
            }

        case .failed(let message):
            errorView(message)
        }
    }

    // MARK: - List

    private func listView(_ lists: [UserList]) -> some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(lists) { list in
                    row(for: list)
                }
            }
        }
    }

    // MARK: - Row

    private func row(for list: UserList) -> some View {
        let isSelected = selectedListIDs.contains(list.id)
        let willBeRemoved = savedListIDs.contains(list.id) && !isSelected

        return Button {
            onToggle(list)
        } label: {
            HStack(spacing: 14) {

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(
                        isSelected ? AppTheme.accent : Color.white.opacity(0.4)
                    )

                thumbnail(for: list)

                VStack(alignment: .leading, spacing: 4) {
                    Text(list.name)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)

                    Text(subtitle(for: list, willBeRemoved: willBeRemoved))
                        .font(.system(size: 13))
                        .foregroundStyle(willBeRemoved ? Color.red : Color.secondary)
                }

                Spacer(minLength: 0)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        isSelected
                            ? AppTheme.accent.opacity(0.18)
                            : Color.white.opacity(0.06)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelected ? AppTheme.accent : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isSubmitting)
    }

    // MARK: - Subtitle

    private func subtitle(for list: UserList, willBeRemoved: Bool) -> String {
        willBeRemoved ? "Will be removed" : itemCountText(for: list)
    }
    // MARK: - Selection Indicator

    @ViewBuilder
    private func selectionIndicator(
        isSelected: Bool,
        isAdded: Bool
    ) -> some View {
        if isAdded {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(.green)

        } else if isSelected {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(AppTheme.accent)

        } else {
            Image(systemName: "circle")
                .font(.system(size: 22))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    // MARK: - Thumbnail

    private func thumbnail(for list: UserList) -> some View {
        AsyncImage(url: list.posterURL) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()

            default:
                ZStack {
                    Color.white.opacity(0.08)

                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 44, height: 58)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func itemCountText(for list: UserList) -> String {
        list.itemCount == 1 ? "1 movie" : "\(list.itemCount) movies"
    }

    // MARK: - Done Button

    private var doneButton: some View {
        Button(action: onDone) {
            Group {
                if isSubmitting {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Done")
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                canSubmit ? AppTheme.accent : AppTheme.accent.opacity(0.35),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .disabled(!canSubmit)
    }

    // MARK: - Empty

    private var emptyView: some View {
        ContentUnavailableView(
            "No Lists Yet",
            systemImage: "list.bullet",
            description: Text("Create a list from your Profile first.")
        )
        .frame(maxHeight: .infinity)
    }

    // MARK: - Error

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text(message)
                .foregroundStyle(.red)
                .multilineTextAlignment(.center)

            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Preview

#Preview {
    AddToListView(
        state: .loaded([
            UserList(id: 1, name: "Watch Later", description: "", itemCount: 12, posterPath: nil, updatedAt: nil),
            UserList(id: 2, name: "Sci-Fi Collection", description: "", itemCount: 28, posterPath: nil, updatedAt: nil),
            UserList(id: 3, name: "Favorites", description: "", itemCount: 1, posterPath: nil, updatedAt: nil)
        ]),
        selectedListIDs: [2],
        savedListIDs: [2, 3],
        isSubmitting: false,
        canSubmit: true,
        onToggle: { _ in },
        onDone: {},
        onClose: {},
        onRetry: {}
    )
}

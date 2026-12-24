import SwiftUI

struct MyFilmsView: View {
    @State private var store = WatchlistStore.shared
    @State private var selectedTab: FilmTab = .watchlist
    @State private var ratingTarget: RatingTarget?
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    enum FilmTab: String, CaseIterable {
        case watchlist = "Watchlist"
        case seen = "Seen"
    }

    /// One sheet serves both jobs: re-rating a seen film, and rating a
    /// watchlisted film as it moves to Seen.
    enum RatingTarget: Identifiable {
        case rerate(UserFilm)
        case markSeen(UserFilm)

        var id: String {
            switch self {
            case .rerate(let film): "rerate-\(film.id)"
            case .markSeen(let film): "seen-\(film.id)"
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if showsBothLists {
                    HStack(spacing: 0) {
                        column(.watchlist)
                        Divider()
                        column(.seen)
                    }
                } else {
                    list(for: selectedTab)
                }
            }
            .navigationTitle("My Films")
            .toolbar {
                if !showsBothLists {
                    ToolbarItem(placement: .principal) {
                        Picker("Tab", selection: $selectedTab) {
                            ForEach(FilmTab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 200)
                    }
                }
            }
        }
        .sheet(item: $ratingTarget) { target in
            switch target {
            case .rerate(let film):
                RateFilmSheet(title: film.title, initialRating: film.personalRating) { rating in
                    // Skip (nil) leaves the existing rating alone; 0 clears it
                    if let rating {
                        store.updateRating(id: film.id, rating: rating == 0 ? nil : rating)
                    }
                    ratingTarget = nil
                }
            case .markSeen(let film):
                // Same as marking seen from This Week: Skip moves it unrated.
                // Swiping the sheet away cancels and leaves it on the watchlist.
                RateFilmSheet(title: film.title) { rating in
                    store.markSeen(film, rating: rating)
                    ratingTarget = nil
                }
            }
        }
    }

    // MARK: - Lists

    /// Where there is room, Watchlist and Seen sit side by side and there is
    /// nothing to switch between.
    private var showsBothLists: Bool { horizontalSizeClass == .regular }

    /// Side by side, each list has a side that isn't the edge of the screen,
    /// where the system would leave its rows no margin.
    private var rowMargin: CGFloat? { showsBothLists ? 20 : nil }

    /// Side by side, the system would draw a line above the first film of the
    /// left list only.
    private func topLine(_ film: UserFilm, in films: [UserFilm]) -> Visibility {
        showsBothLists && film.id == films.first?.id ? .hidden : .automatic
    }

    @ViewBuilder
    private func list(for tab: FilmTab) -> some View {
        switch tab {
        case .watchlist:
            filmList(store.watchlist, emptyMessage: "No films saved yet.\nSwipe a movie to add it to your watchlist.")
        case .seen:
            seenListView
        }
    }

    private func column(_ tab: FilmTab) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tab.rawValue)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, rowMargin)
                .padding(.vertical, 8)
            list(for: tab)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Watchlist

    private func filmList(_ films: [UserFilm], emptyMessage: String) -> some View {
        Group {
            if films.isEmpty {
                emptyState(message: emptyMessage)
            } else {
                List {
                    ForEach(films) { film in
                        filmRow(film)
                            .listRowInsets(.horizontal, rowMargin)
                            .listRowSeparator(topLine(film, in: films), edges: .top)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.removeFromWatchlist(film.id)
                                } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                                Button {
                                    ratingTarget = .markSeen(film)
                                } label: {
                                    Label("Seen", systemImage: "checkmark.circle.fill")
                                }
                                .tint(.green)
                            }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - Seen list (with ratings)

    private var seenListView: some View {
        Group {
            if store.seenList.isEmpty {
                emptyState(message: "No films marked as seen yet.\nSwipe a movie to mark it watched.")
            } else {
                List {
                    ForEach(store.seenList) { film in
                        seenRow(film)
                            .listRowInsets(.horizontal, rowMargin)
                            .listRowSeparator(topLine(film, in: store.seenList), edges: .top)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.removeFromSeen(film.id)
                                } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - Row views

    private func filmRow(_ film: UserFilm) -> some View {
        HStack(spacing: 12) {
            posterThumbnail(PosterSize.w185.url(for: film.posterPath))

            VStack(alignment: .leading, spacing: 4) {
                Text(film.title)
                    .font(.headline)
                    .lineLimit(2)
                Text("Added \(film.dateAdded.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func seenRow(_ film: UserFilm) -> some View {
        HStack(spacing: 12) {
            posterThumbnail(PosterSize.w185.url(for: film.posterPath))

            VStack(alignment: .leading, spacing: 6) {
                Text(film.title)
                    .font(.headline)
                    .lineLimit(2)

                if let seenDate = film.seenDate {
                    Text("Seen \(seenDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                StarRatingView(rating: film.personalRating) {
                    ratingTarget = .rerate(film)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func posterThumbnail(_ url: URL?) -> some View {
        AsyncImage(url: url) { image in
            image.resizable().aspectRatio(contentMode: .fill)
        } placeholder: {
            Rectangle().fill(.quaternary)
                .overlay { Image(systemName: "film").foregroundStyle(.tertiary) }
        }
        .frame(width: 54, height: 80)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func emptyState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "bookmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Star Rating View

private struct StarRatingView: View {
    let rating: Int?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: starIcon(for: star))
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }
                if rating == nil {
                    Text("Rate it")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 4)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func starIcon(for star: Int) -> String {
        guard let rating else { return "star" }
        return star <= rating ? "star.fill" : "star"
    }
}

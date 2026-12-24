import SwiftUI

struct MovieCardView: View {
    let movie: Movie
    @State private var store = WatchlistStore.shared

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            posterImage

            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(movie.releaseDateFormatted)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ratingRow

                typeBadges

                if !movie.streamingProviders.isEmpty {
                    StreamingProvidersRow(providers: movie.streamingProviders)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var posterImage: some View {
        AsyncImage(url: PosterSize.w342.url(for: movie.posterPath)) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } placeholder: {
            Rectangle()
                .fill(.quaternary)
                .overlay {
                    Image(systemName: "film")
                        .font(.title2)
                        .foregroundStyle(.tertiary)
                }
        }
        .frame(width: 80, height: 120)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(alignment: .topTrailing) {
            if store.isInSeen(movie.id) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .background(Circle().fill(.white).padding(2))
                    .padding(4)
            } else if store.isInWatchlist(movie.id) {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(.blue)
                    .background(Circle().fill(.white).padding(2))
                    .padding(4)
            }
        }
    }

    private var ratingRow: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)
                .font(.caption)
            Text(String(format: "%.1f", movie.voteAverage))
                .font(.subheadline)
                .fontWeight(.medium)
            Text("(\(movie.voteCount))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var typeBadges: some View {
        HStack(spacing: 6) {
            if movie.isTheatrical {
                badge(label: "Theater", icon: "film.stack", color: .blue)
            }
            if !movie.streamingProviders.isEmpty {
                badge(label: "Streaming", icon: "play.tv", color: .green)
            }
        }
    }

    // Not a Label: a List gives those a wide icon column, and starts the row's
    // divider at the label's text instead of under the title.
    private func badge(label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .accessibilityHidden(true)
            Text(label)
        }
        .font(.caption)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(color.opacity(0.15))
        .foregroundStyle(color)
        .clipShape(Capsule())
    }
}

struct StreamingProvidersRow: View {
    let providers: [StreamingProvider]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(providers.prefix(5)) { provider in
                AsyncImage(url: provider.logoURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 4).fill(.quaternary)
                }
                .frame(width: 22, height: 22)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .accessibilityLabel(provider.name)
            }
            if providers.count > 5 {
                Text("+\(providers.count - 5)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

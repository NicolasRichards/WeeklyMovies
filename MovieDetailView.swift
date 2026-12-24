import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            // By the width available, not by device: a phone upright or a narrow
            // column gets the banner; anything wider has room for the whole poster.
            ViewThatFits(in: .horizontal) {
                wideLayout
                    .frame(minWidth: 480, idealWidth: 480, maxWidth: 760)
                    .frame(maxWidth: .infinity)
                narrowLayout
            }
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    // MARK: - Layouts

    private var narrowLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            heroImage

            VStack(alignment: .leading, spacing: 20) {
                titleSection

                Divider()

                if !movie.overview.isEmpty {
                    overviewSection
                    Divider()
                }

                creditsAndLinks
            }
            .padding()
        }
    }

    /// The banner fills its width, so the wider it gets the less of the poster
    /// it shows: about half on a phone, a fifth on an open iPhone Duo or an iPad.
    /// Here the poster is whole, and the text beside it keeps a readable length.
    private var wideLayout: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 24) {
                poster
                    .containerRelativeFrame(.horizontal) { width, _ in
                        min(max(width * 0.3, 160), 240)
                    }

                VStack(alignment: .leading, spacing: 20) {
                    titleSection

                    if !movie.overview.isEmpty {
                        Divider()
                        overviewSection
                    }
                }
            }

            Divider()

            creditsAndLinks
        }
        .padding(24)
    }

    @ViewBuilder
    private var creditsAndLinks: some View {
        if movie.director != nil || !movie.cast.isEmpty {
            castSection
            Divider()
        }

        actionButtons

        if !movie.streamingProviders.isEmpty {
            Divider()
            streamingSection
        }

        if !movie.reviews.isEmpty {
            Divider()
            reviewsSection
        }
    }

    // MARK: - Sections

    private var heroImage: some View {
        posterImage
            .frame(maxWidth: .infinity)
            .frame(height: 320)
            .clipped()
    }

    private var poster: some View {
        // Pinned to a poster's own shape, so filling it crops next to nothing
        Color.clear
            .aspectRatio(2 / 3, contentMode: .fit)
            .overlay { posterImage }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var posterImage: some View {
        AsyncImage(url: PosterSize.w500.url(for: movie.posterPath)) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } placeholder: {
            Rectangle()
                .fill(.quaternary)
                .overlay {
                    Image(systemName: "film")
                        .font(.system(size: 60))
                        .foregroundStyle(.tertiary)
                }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(movie.title)
                .font(.title2)
                .fontWeight(.bold)

            // On two lines where large text leaves no room for one
            ViewThatFits(in: .horizontal) {
                HStack {
                    releaseDate
                    Spacer()
                    rating
                }
                VStack(alignment: .leading, spacing: 6) {
                    releaseDate
                    rating
                }
            }

            HStack(spacing: 8) {
                if movie.isTheatrical {
                    typeBadge("In Theaters", icon: "film.stack", color: .blue)
                }
                if !movie.streamingProviders.isEmpty {
                    typeBadge("Streaming", icon: "play.tv", color: .green)
                }
            }
        }
    }

    private var releaseDate: some View {
        Label(movie.releaseDateFormatted, systemImage: "calendar")
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    private var rating: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill").foregroundStyle(.yellow)
            Text(String(format: "%.1f", movie.voteAverage)).fontWeight(.semibold)
            Text("/ 10").foregroundStyle(.secondary)
            Text("(\(movie.voteCount))").font(.caption).foregroundStyle(.tertiary)
        }
        .font(.subheadline)
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Synopsis").font(.headline)
            Text(movie.overview).font(.body)
        }
    }

    private var castSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Cast & Crew").font(.headline)

            if let director = movie.director {
                creditRow(label: "Director", value: director)
            }
            if !movie.cast.isEmpty {
                creditRow(label: "Cast", value: movie.cast.joined(separator: ", "))
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            if let imdbURL = movie.imdbURL {
                Link(destination: imdbURL) {
                    Label("View on IMDb", systemImage: "link")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.yellow)
            }

            if let trailerURL = movie.trailerURL {
                Link(destination: trailerURL) {
                    Label("Watch Trailer", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        // A narrow column fits both only by shrinking them a little
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private var streamingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Available On").font(.headline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 12) {
                ForEach(movie.streamingProviders) { provider in
                    providerCard(provider)
                }
            }
        }
    }

    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reviews (\(movie.reviews.count))").font(.headline)
            ForEach(Array(movie.reviews.prefix(5).enumerated()), id: \.element.id) { idx, review in
                ReviewRowView(review: review)
                if idx < min(movie.reviews.count, 5) - 1 {
                    Divider()
                }
            }
        }
    }

    // MARK: - Helpers

    private func typeBadge(_ label: String, icon: String, color: Color) -> some View {
        Label(label, systemImage: icon)
            .font(.subheadline)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private func creditRow(label: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .foregroundStyle(.secondary)
                .frame(width: 75, alignment: .leading)
            Text(value)
                .fontWeight(.medium)
        }
        .font(.subheadline)
    }

    private func providerCard(_ provider: StreamingProvider) -> some View {
        VStack(spacing: 6) {
            AsyncImage(url: provider.logoURL) { image in
                image.resizable().aspectRatio(contentMode: .fit)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8).fill(.quaternary)
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(provider.name)
                .font(.caption)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Review Row

struct ReviewRowView: View {
    let review: Review
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(review.author)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                if let rating = review.rating {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill").foregroundStyle(.yellow).font(.caption)
                        Text(String(format: "%.1f", rating)).font(.caption).fontWeight(.medium)
                    }
                }
            }

            Text(review.content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(isExpanded ? nil : 4)

            if review.content.count > 200 {
                Button(isExpanded ? "Show less" : "Read more") {
                    withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
                }
                .font(.caption)
            }
        }
    }
}

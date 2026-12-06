import SwiftUI
import StoreKit

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    private let appStoreURL = URL(string: "https://apps.apple.com/app/id6777580481")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Image(systemName: "film.stack")
                            .font(.system(size: 44))
                            .foregroundStyle(.tint)
                        Text("Weekly Movies")
                            .font(.title.bold())
                        Text("This week's theatrical and streaming releases.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 12)

                    supportSection

                    Divider()

                    VStack(spacing: 8) {
                        Text("Movie data provided by")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("The Movie Database (TMDb)") {
                            openURL(URL(string: "https://www.themoviedb.org")!)
                        }
                        .font(.headline)
                        Text("This product uses the TMDb API but is not endorsed or certified by TMDb.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Text("Made with love by Nicolas Richards")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .navigationTitle("About")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Support

    private var supportSection: some View {
        VStack(spacing: 16) {
            Text("Enjoying the app? 🎬")
                .font(.title3.bold())

            Text("This app is 100% free, ad-free and tracking free, a gift meant for every movie lover. If you like it, a rating helps other people find it.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button {
                    requestReview()
                } label: {
                    Label("Rate us", systemImage: "star.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    openURL(appStoreURL)
                } label: {
                    Label("App Store", systemImage: "arrow.up.forward")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

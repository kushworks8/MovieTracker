#if DEBUG
import Foundation

extension MovieDetail {
    static let sample = MovieDetail(
        id: 155,
        title: "The Dark Knight",
        overview: "Batman raises the stakes in his war on crime. With the help "
            + "of Lt. Jim Gordon and DA Harvey Dent, he sets out to dismantle "
            + "the remaining criminal organizations that plague Gotham.",
        posterPath: "/qJ2tW6WMUDux911r6m7haRef0WH.jpg",
        backdropPath: "/hqkIcbrOHL86UncnHIsHVcVmzue.jpg",
        releaseDate: "2008-07-16",
        voteAverage: 8.5,
        voteCount: 31_000,
        runtime: 152,
        tagline: "Why so serious?",
        status: "Released",
        genres: [
            Genre(id: 28, name: "Action"),
            Genre(id: 80, name: "Crime"),
            Genre(id: 18, name: "Drama"),
        ],
        homepage: "https://www.warnerbros.com/movies/dark-knight"
    )
}
#endif

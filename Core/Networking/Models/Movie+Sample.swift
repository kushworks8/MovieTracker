#if DEBUG
import Foundation

/// Sample `Movie` values for SwiftUI Previews and unit tests.
/// Compiled only in DEBUG builds — never ships to production.
extension Movie {
    static let sample = Movie(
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
        genreIDs: [28, 80, 18]
    )

    static let samples: [Movie] = [
        sample,
        Movie(
            id: 27205,
            title: "Inception",
            overview: "A thief who steals corporate secrets through dream-sharing "
                + "technology is given the inverse task of planting an idea.",
            posterPath: "/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg",
            backdropPath: "/s3TBrRGB1iav7gFOCNx3H31MoES.jpg",
            releaseDate: "2010-07-15",
            voteAverage: 8.4,
            voteCount: 35_000,
            genreIDs: [28, 878, 12]
        ),
        Movie(
            id: 157336,
            title: "Interstellar",
            overview: "A team of explorers travel through a wormhole in space in "
                + "an attempt to ensure humanity's survival.",
            posterPath: "/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
            backdropPath: "/xu9zaAevzQ5nnrsXN6JcahLnG4i.jpg",
            releaseDate: "2014-11-05",
            voteAverage: 8.4,
            voteCount: 33_000,
            genreIDs: [12, 18, 878]
        ),
    ]
}
#endif

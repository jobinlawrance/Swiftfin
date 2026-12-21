//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import Foundation
import Get
import JellyfinAPI

/// Who is on screen and when in a title, from the X-Ray server plugin.
///
/// The plugin finds the cast's faces in the video on the server. Each scene lists
/// people by their position in `people`, from when they appear until shortly after
/// they leave. API: https://jobinlawrance.github.io/jellyfin-xray/
struct XRayTimeline: Decodable, Equatable, Sendable {

    struct Person: Decodable, Equatable, Sendable {

        let id: String?
        let name: String
        let role: String?

        enum CodingKeys: String, CodingKey {

            case id = "Id"
            case name = "Name"
            case role = "Role"
        }
    }

    struct Scene: Decodable, Equatable, Sendable {

        let start: Double
        let end: Double
        let people: [Int]

        enum CodingKeys: String, CodingKey {

            case start = "Start"
            case end = "End"
            case people = "People"
        }
    }

    let people: [Person]
    let scenes: [Scene]

    enum CodingKeys: String, CodingKey {

        case people = "People"
        case scenes = "Scenes"
    }

    /// The people in the scene at `seconds`. Between scenes, such as during
    /// credits, nobody is listed.
    func people(at seconds: Duration) -> [Person] {
        let position = seconds / .seconds(1)

        guard let scene = scenes.first(where: { position >= $0.start && position < $0.end }) else { return [] }

        return scene.people.compactMap { people.indices.contains($0) ? people[$0] : nil }
    }

    /// The timeline of the media source being played, or `nil` when the server
    /// has none: the plugin is not installed or the title is not analysed yet.
    static func load(mediaSourceID: String, client: JellyfinClient) async -> XRayTimeline? {
        let request = Request<Data>(path: "/XRay/Items/\(mediaSourceID)")

        guard let data = try? await client.send(request).value else { return nil }

        return try? JSONDecoder().decode(XRayTimeline.self, from: data)
    }
}

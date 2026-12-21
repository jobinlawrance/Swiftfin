//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import JellyfinAPI
import SwiftUI

/// The people on screen now, from the X-Ray server plugin's timeline.
@MainActor
struct InSceneSupplement {

    let id: String
    let timeline: XRayTimeline
    let cast: [BaseItemPerson]

    /// The people in the scene at `seconds`. Their entries in the cast are used
    /// where there are any, as those carry the image tags for their pictures.
    func people(at seconds: Duration) -> [BaseItemPerson] {
        timeline.people(at: seconds).map { person in
            cast.first { $0.id != nil && $0.id == person.id }
                ?? BaseItemPerson(id: person.id, name: person.name, role: person.role, type: .actor)
        }
    }
}

extension InSceneSupplement: VideoPlayerSupplement {

    nonisolated var displayText: Text {
        L10n.inScene
    }

    @ContentBuilder
    var body: some View {
        InSceneOverlay(supplement: self)
    }

    private struct InSceneOverlay: View {

        @Environment(MediaSession.self)
        private var mediaSession

        let supplement: InSceneSupplement

        private var people: [BaseItemPerson] {
            supplement.people(at: mediaSession.seconds)
        }

        @ContentBuilder
        var body: some View {
            if people.isEmpty {
                Text(L10n.noOneInScene)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .edgePadding(.horizontal)
            } else {
                MediaPeopleSupplement(people: people)
            }
        }
    }
}

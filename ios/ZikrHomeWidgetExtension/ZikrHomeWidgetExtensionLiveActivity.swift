//
//  ZikrHomeWidgetExtensionLiveActivity.swift
//  ZikrHomeWidgetExtension
//
//  Created by tekon on 15.12.2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct ZikrHomeWidgetExtensionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct ZikrHomeWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ZikrHomeWidgetExtensionAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension ZikrHomeWidgetExtensionAttributes {
    fileprivate static var preview: ZikrHomeWidgetExtensionAttributes {
        ZikrHomeWidgetExtensionAttributes(name: "World")
    }
}

extension ZikrHomeWidgetExtensionAttributes.ContentState {
    fileprivate static var smiley: ZikrHomeWidgetExtensionAttributes.ContentState {
        ZikrHomeWidgetExtensionAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: ZikrHomeWidgetExtensionAttributes.ContentState {
         ZikrHomeWidgetExtensionAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: ZikrHomeWidgetExtensionAttributes.preview) {
   ZikrHomeWidgetExtensionLiveActivity()
} contentStates: {
    ZikrHomeWidgetExtensionAttributes.ContentState.smiley
    ZikrHomeWidgetExtensionAttributes.ContentState.starEyes
}

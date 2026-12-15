//
//  ZikrHomeWidgetExtensionBundle.swift
//  ZikrHomeWidgetExtension
//
//  Created by tekon on 15.12.2026.
//

import WidgetKit
import SwiftUI

@main
struct ZikrHomeWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        ZikrHomeWidgetExtension()
        ZikrHomeWidgetExtensionControl()
        ZikrHomeWidgetExtensionLiveActivity()
    }
}

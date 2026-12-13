//
//  lkmWidgetExtensionBundle.swift
//  lkmWidgetExtension
//
//  Created by LittleSheep on 2026/1/3.
//

import WidgetKit
import SwiftUI

@main
struct lkmWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        lkmCheckInWidget()
        lkmNotificationWidget()
        lkmPostShuffleWidget()
        lkmUnreadChatsWidget()
        lkmAgendaWidget()
        lkmFriendsWidget()
        CallLiveActivity()
    }
}

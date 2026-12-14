//
//  OrbitApp.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI
import Carbon.HIToolbox
import UserNotifications

@main
struct OrbitApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        // No main window - we only use the menu bar
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    var hotKeyRef: EventHotKeyRef?
    var notificationTimer: Timer?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Request notification permissions
        requestNotificationPermission()
        
        // Create the menu bar icon
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.dashed", accessibilityDescription: "Orbit")
            button.action = #selector(togglePopover)
            button.target = self
        }
        
        // Create the popover content
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 380, height: 500)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: ContentView())
        
        // Register global hotkey (Cmd+Shift+O)
        registerGlobalHotkey()
        
        // Schedule daily 5:30 PM notification
        scheduleLifeOpsNotification()
    }

    func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else {
                print("Notification permission denied: \(error?.localizedDescription ?? "unknown")")
            }
        }
    }
    
    func scheduleLifeOpsNotification() {
        let center = UNUserNotificationCenter.current()
        
        // Remove any existing notifications first
        center.removeAllPendingNotificationRequests()
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "⏰ Time for Life Ops!"
        content.body = "Want to draft a proactive text to your wife or plan the weekend? Open Orbit."
        content.sound = .default
        
        // Schedule for 5:30 PM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 17
        dateComponents.minute = 30
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "lifeOpsReminder", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            } else {
                print("Scheduled daily 5:30 PM Life Ops notification")
            }
        }
    }
    
    func registerGlobalHotkey() {
            var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            
            InstallEventHandler(
                GetApplicationEventTarget(),
                { (_, event, _) -> OSStatus in
                    if let appDelegate = NSApp.delegate as? AppDelegate {
                        appDelegate.togglePopover()
                    }
                    return noErr
                },
                1,
                &eventType,
                nil,
                nil
            )
            
            var hotKeyID = EventHotKeyID(signature: 0x4F524254, id: 1) // "ORBT"
            RegisterEventHotKey(
                UInt32(kVK_ANSI_O),
                UInt32(cmdKey | shiftKey),
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &hotKeyRef
            )
        }
        
        deinit {
            if let hotKey = hotKeyRef {
                UnregisterEventHotKey(hotKey)
            }
        }
    
    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }
        
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                popover.contentViewController?.view.window?.makeKey()
            }
        }
    }
}

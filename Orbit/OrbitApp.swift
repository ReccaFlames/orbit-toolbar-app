//
//  OrbitApp.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI
import Carbon.HIToolbox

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
    
    func applicationDidFinishLaunching(_ notification: Notification) {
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
        registerGlobalHotkey()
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

//
//  OrbitApp.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI
import Carbon.HIToolbox
import UserNotifications
import ServiceManagement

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
    var healthCheckTimer: Timer?
    var isBackendHealthy = false
    private var focusTimerDisplay: String?
    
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
        
        // Start health check timer
        startHealthCheck()
        
        // Enable launch at login
        setupLaunchAtLogin()
    }
    
    func setupLaunchAtLogin() {
        // Enable launch at login (macOS 13+)
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.register()
                print("Launch at login enabled")
            } catch {
                print("Failed to enable launch at login: \(error)")
            }
        }
    }
    
    func startHealthCheck() {
        // Check immediately
        checkBackendHealth()
        
        // Then check every 30 seconds
        healthCheckTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.checkBackendHealth()
        }
    }
    
    func checkBackendHealth() {
        guard let url = URL(string: "http://127.0.0.1:8000/health") else { return }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 3.0  // Quick timeout
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    self?.isBackendHealthy = true
                    self?.updateStatusIcon(healthy: true)
                } else {
                    self?.isBackendHealthy = false
                    self?.updateStatusIcon(healthy: false)
                }
            }
        }.resume()
    }
    
    func updateStatusIcon(healthy: Bool) {
        guard let button = statusItem?.button else { return }
        
        if healthy {
            button.image = NSImage(systemSymbolName: "circle.dashed", accessibilityDescription: "Orbit - Connected")
            button.contentTintColor = .systemGreen
        } else {
            button.image = NSImage(systemSymbolName: "circle.dashed", accessibilityDescription: "Orbit - Disconnected")
            button.contentTintColor = .systemRed
        }

        button.title = focusTimerDisplay.map { " \($0)" } ?? ""
        button.imagePosition = .imageLeading
    }

    func updateFocusTimerDisplay(_ title: String?) {
        focusTimerDisplay = title
        updateStatusIcon(healthy: isBackendHealthy)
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
                DispatchQueue.main.async {
                    (NSApp.delegate as? AppDelegate)?.openQuickCapture()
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
        healthCheckTimer?.invalidate()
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

    @objc func openQuickCapture() {
        guard let button = statusItem?.button, let popover else { return }

        if !popover.isShown {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }

        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .orbitQuickCapture, object: nil)
        }
    }
}

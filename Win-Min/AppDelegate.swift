import Cocoa
import SwiftUI
import OpenMultitouchSupport

class AppDelegate: NSObject, NSApplicationDelegate {
    
    let multitouchManager = OMSManager.shared
    var statusBarItem: NSStatusItem!
    
    // Gesture State Tracking
    var initialFingerY: CGFloat? = nil
    var hasTriggeredGesture = false
    let swipeThreshold: CGFloat = 0.2 // 20% of trackpad height (Tune this 0.1 - 0.4)
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        
        // 1. Setup Menu Bar Icon
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusBarItem.button {
            button.image = NSImage(systemSymbolName: "macwindow.on.rectangle", accessibilityDescription: "Win-Min")
        }
        
        // 2. Setup Menu
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit Win-Min", action: #selector(quitApp), keyEquivalent: "q"))
        statusBarItem.menu = menu
        
        // 3. Permissions
        checkAccessibilityPermissions()
        
        // 4. Start Listening for Raw Touches (No more scroll wheel listener)
        setupMultitouchListener()
    }
    
    @objc func quitApp() {
        NSApplication.shared.terminate(self)
    }
    
    // MARK: - Permissions
    func checkAccessibilityPermissions() {
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let accessEnabled = AXIsProcessTrustedWithOptions(options as CFDictionary)
        if !accessEnabled {
            print("Access denied. Please enable Accessibility in System Settings.")
        }
    }
    
    
    // MARK: - Raw Gesture Detection
    func setupMultitouchListener() {
        multitouchManager.startListening()
        
        Task {
            for await touches in multitouchManager.touchDataStream {
                await MainActor.run {
                    
                    // 1. Only track if exactly 3 fingers are present
                    guard touches.count == 3 else {
                        self.initialFingerY = nil
                        self.hasTriggeredGesture = false
                        return
                    }
                    
                    // 2. Calculate the average Y position across the 3 touches
                    let currentAverageY = touches.reduce(CGFloat(0)) { $0 + CGFloat($1.position.y) } / CGFloat(touches.count)
                    
                    // 3. Initialize Start Point
                    if self.initialFingerY == nil {
                        self.initialFingerY = currentAverageY
                        return
                    }
                    
                    // 4. Detect Swipe Logic
                    if let startY = self.initialFingerY, !self.hasTriggeredGesture {
                        let deltaY = currentAverageY - startY
                        
                        if abs(deltaY) > self.swipeThreshold {
                            if deltaY < 0 {
                                print("Swipe Down Detected - Minimizing")
                                self.minimizeFrontWindow()
                            } else {
                                print("Swipe Up Detected - Restoring")
                                self.restoreLastMinimizedWindow()
                            }
                            
                            self.hasTriggeredGesture = true
                        }
                    }
                }
            }
        }
    }
    
    
    
    // MARK: - Window Control (Accessibility API)
    
    func minimizeFrontWindow() {
        guard let frontApp = NSWorkspace.shared.frontmostApplication else { return }
        let appRef = AXUIElementCreateApplication(frontApp.processIdentifier)
        
        var focusedWindow: AnyObject?
        let result = AXUIElementCopyAttributeValue(appRef, kAXFocusedWindowAttribute as CFString, &focusedWindow)
        
        if result == .success, let window = focusedWindow {
            let windowRef = window as! AXUIElement
            AXUIElementSetAttributeValue(windowRef, kAXMinimizedAttribute as CFString, true as CFTypeRef)
        }
    }
    
    func restoreLastMinimizedWindow() {
        guard let frontApp = NSWorkspace.shared.frontmostApplication else { return }
        let appRef = AXUIElementCreateApplication(frontApp.processIdentifier)
        
        var windowsList: AnyObject?
        let result = AXUIElementCopyAttributeValue(appRef, kAXWindowsAttribute as CFString, &windowsList)
        
        if result == .success, let windows = windowsList as? [AXUIElement] {
            for window in windows {
                var isMinimized: AnyObject?
                AXUIElementCopyAttributeValue(window, kAXMinimizedAttribute as CFString, &isMinimized)
                
                if let minBool = isMinimized as? Bool, minBool == true {
                    AXUIElementSetAttributeValue(window, kAXMinimizedAttribute as CFString, false as CFTypeRef)
                    AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, true as CFTypeRef)
                    frontApp.activate(options: .activateIgnoringOtherApps)
                    break
                }
            }
        }
    }
}

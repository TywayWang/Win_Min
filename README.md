# Win-Min

> A simple macOS utility that lets you minimise windowed (non-full-screen) apps into the Dock using a three-finger downwards swipe, replicating the native Windows gesture.

[![macOS](https://img.shields.io/badge/platform-macOS-lightgrey.svg)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## 📖 Overview

Coming from Windows to macOS, one of the most intuitive gestures users miss is the **three-finger swipe downwards** to quickly minimize the active window. While macOS provides gestures for Mission Control and App Exposé, it lacks a dedicated gesture to minimize individual windowed apps into the Dock.

**Win-Min** brings this seamless Windows gesture to macOS. Running as a lightweight menu bar utility, Win-Min tracks raw multitouch trackpad data and utilizes the native macOS Accessibility APIs to minimize and restore windows on the fly.

---

## ✨ Features

- **👇 Three-Finger Swipe Down**: Immediately minimizes the active frontmost window into the Dock.
- **☝️ Three-Finger Swipe Up**: Restores the most recently minimized window back to focus.
- **⚡ Low Latency & High Precision**: Directly captures raw trackpad touches via the `OpenMultitouchSupport` framework without synthetic scroll event delays.
- **🎛️ Minimalist Menu Bar Utility**: Operates unobtrusively in the menu bar with zero clutter and minimal resource footprint.
- **🛡️ Native Accessibility Integration**: Uses macOS `AXUIElement` APIs for smooth, crash-free window state manipulation.

---

## 🛠️ Requirements

- **Operating System**: macOS 13.0 (Ventura), macOS 14.0 (Sonoma), macOS 15.0 (Sequoia), or later.
- **Hardware**: Built-in Apple Trackpad or Magic Trackpad.
- **Permissions**: **Accessibility** permission enabled in macOS System Settings.

---

## 🚀 Getting Started

### 1. Building from Source

1. Clone this repository:
   ```bash
   git clone https://github.com/TywayWang/Win_Min.git
   cd Win_Min
   ```

2. Open the project in Xcode:
   ```bash
   open Win-Min.xcodeproj
   ```

3. Build and run:
   - Select the **Win-Min** scheme with destination **My Mac**.
   - Press **Cmd + R** to run, or go to **Product > Archive** to export a standalone application.

---

### 2. Granting Permissions

To allow Win-Min to manage windows, you must grant it Accessibility permissions:

1. Open **System Settings** > **Privacy & Security** > **Accessibility**.
2. Locate **Win-Min** in the list and toggle it **ON**.
3. If Win-Min does not appear automatically, click the `+` button and select `Win-Min.app` from your Applications or build folder.

---

### 3. Trackpad Gesture Optimization (Recommended)

To prevent conflicts with macOS default gestures (such as Mission Control or App Exposé):

1. Open **System Settings** > **Trackpad** > **More Gestures**.
2. Change **Mission Control** to **"Swipe Up with Four Fingers"** (or disable three-finger swipe conflicts).
3. Change **App Exposé** to **"Swipe Down with Four Fingers"**.

---

## 🧠 How It Works

1. **Multitouch Event Stream**: Win-Min initializes an `OMSManager` listener from `OpenMultitouchSupport` to tap into raw multitouch stream events.
2. **Gesture Recognition**: When exactly 3 fingers touch the trackpad, Win-Min computes the average centroid position ($Y$) and tracks the vertical delta ($\Delta Y$).
3. **Threshold Trigger**: Once the displacement exceeds the threshold ($20\%$ of trackpad height), the gesture triggers:
   - **$\Delta Y < 0$ (Swipe Down)**: `AXUIElementSetAttributeValue(windowRef, kAXMinimizedAttribute, true)`
   - **$\Delta Y > 0$ (Swipe Up)**: Finds the frontmost app's minimized window, restores `kAXMinimizedAttribute = false`, and brings it to focus via `kAXMainAttribute`.

---

## 📦 Tech Stack & Dependencies

- **Language**: Swift / SwiftUI / AppKit
- **Dependency**: [OpenMultitouchSupport](https://github.com/Kyome22/OpenMultitouchSupport) (SPM Package Dependency)
- **Frameworks**: `Cocoa`, `Accessibility`, `OpenMultitouchSupport`

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

//
//  PhotoSaver.swift
//  Cheezy — saves a rendered badge image to the user's photo library (add-only).
//
//  Permission: requested only when the user taps Share (never on launch). Requires the
//  Info.plist key NSPhotoLibraryAddUsageDescription (set via INFOPLIST_KEY_… build setting).
//

import UIKit
import Photos

enum PhotoSaver {
    /// Saves `image` to the photo library. `completion(true)` on success (main thread).
    static func save(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        func write() {
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { ok, _ in
                DispatchQueue.main.async { completion(ok) }
            }
        }
        switch PHPhotoLibrary.authorizationStatus(for: .addOnly) {
        case .authorized, .limited:
            write()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                if status == .authorized || status == .limited { write() }
                else { DispatchQueue.main.async { completion(false) } }
            }
        default:
            DispatchQueue.main.async { completion(false) }
        }
    }
}

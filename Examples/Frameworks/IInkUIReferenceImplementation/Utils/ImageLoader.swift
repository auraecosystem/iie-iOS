// Copyright @ MyScript. All rights reserved.

import CoreGraphics
import Foundation
import ImageIO
import UIKit

fileprivate let CACHE_MAX_BYTES = 200*1000000
fileprivate let DECODED_CACHE_MAX_BYTES = 96*1000000

/// The ImageLoader role is to load Images from a path

class ImageLoader: NSObject {

    private let cache: NSCache<AnyObject, NSData> = NSCache()
    // Decoded images keyed by url, so `Canvas.drawObject` doesn't re-decode the same
    // image on every tile/redraw. That decoding runs on iink's render threads, which have
    // no autorelease pool, so each freshly decoded raster stayed alive until the process died.
    private let decodedCache: NSCache<NSString, CGImage> = NSCache()

    override init() {
        super.init()
        self.cache.name = String(format: "Image Loader (%p)",self)
        self.cache.totalCostLimit = CACHE_MAX_BYTES
        self.decodedCache.name = String(format: "Image Loader Decoded (%p)", self)
        self.decodedCache.totalCostLimit = DECODED_CACHE_MAX_BYTES
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.didReceiveMemoryWarning),
                                               name: UIApplication.didReceiveMemoryWarningNotification,
                                               object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func imageData(from url: String) -> NSData? {
        var obj: NSData? = nil
        synchronized(self) {
            obj = self.cache.object(forKey: url as NSString)
            if obj == nil {
                obj = NSData(contentsOfFile: url)
                guard let objUnwrapped = obj else { return }
                self.cache.setObject(objUnwrapped, forKey: url as NSString, cost: objUnwrapped.length)
            }
        }
        return obj
    }

    /// Returns the decoded image for `url`, cached so drawing it into successive tiles and
    /// redraws reuses the pixels instead of decoding a fresh full-size raster every time.
    func decodedImage(from url: String) -> CGImage? {
        let key = url as NSString
        if let cached = self.decodedCache.object(forKey: key) {
            return cached
        }
        guard let encoded = self.imageData(from: url),
              let image = Self.decode(encoded as Data) else {
            return nil
        }
        self.decodedCache.setObject(image, forKey: key, cost: image.height * image.bytesPerRow)
        return image
    }

    @objc private func didReceiveMemoryWarning() {
        self.cache.removeAllObjects()
        self.decodedCache.removeAllObjects()
    }

    /// Decodes `data` to a fully decoded CGImage (`ShouldCacheImmediately`, so the pixels are
    /// ready and reused rather than decoded again on each draw). EXIF orientation is
    /// intentionally not applied, matching the previous `UIImage(data:).cgImage` behavior.
    private static func decode(_ data: Data) -> CGImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            return nil
        }
        let options = [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
        return CGImageSourceCreateImageAtIndex(source, 0, options)
    }
}

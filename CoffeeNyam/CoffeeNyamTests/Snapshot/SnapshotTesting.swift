//
//  SnapshotTesting.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import SwiftUI
import UIKit
import XCTest

@MainActor
func assertSnapshot<V: View>(
    matching view: V,
    named name: String,
    size: CGSize,
    precision: Double = 0.995,
    testCase: XCTestCase,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    let actual = SnapshotRenderer.render(view, size: size)
    guard let actualData = actual.pngData() else {
        return XCTFail("Failed to create PNG data for snapshot \(name)", file: file, line: line)
    }

    let referenceURL = snapshotURL(named: name, testCase: testCase, file: file)
    let shouldRecord = ProcessInfo.processInfo.environment["RECORD_SNAPSHOTS"] == "1"

    if shouldRecord {
        do {
            try FileManager.default.createDirectory(
                at: referenceURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try actualData.write(to: referenceURL)
            attach(actual, named: "Recorded \(name)", to: testCase)
            return
        } catch {
            return XCTFail("Failed to record snapshot \(name): \(error)", file: file, line: line)
        }
    }

    guard FileManager.default.fileExists(atPath: referenceURL.path) else {
        let failedURL = failedSnapshotURL(named: name, testCase: testCase, file: file)
        try? FileManager.default.createDirectory(
            at: failedURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try? actualData.write(to: failedURL)
        attach(actual, named: "Actual \(name)", to: testCase)

        return XCTFail(
            "Missing reference snapshot \(referenceURL.path). Actual saved at \(failedURL.path).",
            file: file,
            line: line
        )
    }

    guard
        let referenceData = try? Data(contentsOf: referenceURL),
        let reference = UIImage(data: referenceData)
    else {
        return XCTFail("Failed to load reference snapshot \(referenceURL.path)", file: file, line: line)
    }

    let comparison = SnapshotComparator.compare(actual: actual, reference: reference)
    guard comparison.matches(precision: precision) else {
        let failedURL = failedSnapshotURL(named: name, testCase: testCase, file: file)
        try? FileManager.default.createDirectory(
            at: failedURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try? actualData.write(to: failedURL)

        attach(reference, named: "Reference \(name)", to: testCase)
        attach(actual, named: "Actual \(name)", to: testCase)

        return XCTFail(
            "Snapshot \(name) changed. Similarity: \(comparison.similarity), required: \(precision). Actual saved at \(failedURL.path)",
            file: file,
            line: line
        )
    }
}

private enum SnapshotRenderer {
    @MainActor
    static func render<V: View>(_ view: V, size: CGSize) -> UIImage {
        UIView.setAnimationsEnabled(false)

        let rootView = view
            .frame(width: size.width, height: size.height)
            .environment(\.colorScheme, .light)

        let controller = UIHostingController(rootView: rootView)
        let container = UIView(frame: CGRect(origin: .zero, size: size))

        container.backgroundColor = .white
        container.addSubview(controller.view)

        controller.view.frame = container.bounds
        controller.view.bounds = container.bounds
        controller.view.backgroundColor = .white
        controller.view.insetsLayoutMarginsFromSafeArea = false

        for _ in 0..<4 {
            controller.view.frame = container.bounds
            controller.view.bounds = container.bounds
            container.setNeedsLayout()
            controller.view.setNeedsLayout()
            container.layoutIfNeeded()
            controller.view.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = true

        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            container.drawHierarchy(in: container.bounds, afterScreenUpdates: true)
        }

        return image
    }
}

private struct SnapshotComparison {
    let similarity: Double

    func matches(precision: Double) -> Bool {
        similarity >= precision
    }
}

private enum SnapshotComparator {
    static func compare(actual: UIImage, reference: UIImage) -> SnapshotComparison {
        guard
            let actualPixels = rgbaPixels(from: actual),
            let referencePixels = rgbaPixels(from: reference),
            actualPixels.width == referencePixels.width,
            actualPixels.height == referencePixels.height,
            actualPixels.data.count == referencePixels.data.count
        else {
            return SnapshotComparison(similarity: 0)
        }

        let matchingBytes = zip(actualPixels.data, referencePixels.data).reduce(0) { result, pair in
            abs(Int(pair.0) - Int(pair.1)) <= 1 ? result + 1 : result
        }

        return SnapshotComparison(
            similarity: Double(matchingBytes) / Double(actualPixels.data.count)
        )
    }

    private static func rgbaPixels(from image: UIImage) -> PixelBuffer? {
        guard let cgImage = image.cgImage else { return nil }

        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var data = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
            let context = CGContext(
                data: &data,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
            )
        else {
            return nil
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return PixelBuffer(width: width, height: height, data: data)
    }
}

private struct PixelBuffer {
    let width: Int
    let height: Int
    let data: [UInt8]
}

private func snapshotURL(named name: String, testCase: XCTestCase, file: StaticString) -> URL {
    snapshotRootURL(testCase: testCase, file: file)
        .appendingPathComponent("\(name).png")
}

private func failedSnapshotURL(named name: String, testCase: XCTestCase, file: StaticString) -> URL {
    projectRootURL(file: file)
        .appendingPathComponent("SnapshotFailures")
        .appendingPathComponent(String(describing: type(of: testCase)))
        .appendingPathComponent("\(name).png")
}

private func snapshotRootURL(testCase: XCTestCase, file: StaticString) -> URL {
    URL(fileURLWithPath: "\(file)")
        .deletingLastPathComponent()
        .appendingPathComponent("__Snapshots__")
        .appendingPathComponent(String(describing: type(of: testCase)))
}

private func projectRootURL(file: StaticString) -> URL {
    var url = URL(fileURLWithPath: "\(file)").deletingLastPathComponent()

    while url.lastPathComponent != "CoffeeNyamTests", url.path != "/" {
        url.deleteLastPathComponent()
    }

    return url.deletingLastPathComponent()
}

private func attach(_ image: UIImage, named name: String, to testCase: XCTestCase) {
    let attachment = XCTAttachment(image: image)
    attachment.name = name
    attachment.lifetime = .keepAlways
    testCase.add(attachment)
}

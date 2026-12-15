// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "syncfusion_pdfviewer_macos",
    platforms: [
        .macOS("10.14")
    ],
    products: [
        .library(name: "syncfusion-pdfviewer-macos", targets: ["syncfusion_pdfviewer_macos"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "syncfusion_pdfviewer_macos",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: []
        )
    ]
)

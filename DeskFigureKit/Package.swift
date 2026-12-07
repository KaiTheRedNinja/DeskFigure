// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DeskFigureKit",
    platforms: [
        .macOS(.v26)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(name: "DeskFigureKit", targets: ["Access", "Input", "Output", "Element", "Util"])
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Access",
            dependencies: [
                .target(name: "Input"),
                .target(name: "Output"),
                .target(name: "Element")
            ]
        ),
        .target(
            name: "Input",
            dependencies: [
                .target(name: "Util")
            ]
        ),
        .target(name: "Output"),
        .target(name: "Element"),
        .target(name: "Util")
    ]
)

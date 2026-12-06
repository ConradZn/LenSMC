// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LenSMC",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "LenSMC", targets: ["LenSMC"])
    ],
    targets: [
        .target(
            name: "CLenSMC",
            path: "Sources/CLenSMC",
            publicHeadersPath: "include"
        ),
        .executableTarget(
            name: "LenSMC",
            dependencies: ["CLenSMC"],
            path: "Sources/LenSMC",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("IOKit"),
                .linkedFramework("QuartzCore"),
                .linkedFramework("ServiceManagement")
            ]
        )
    ]
)

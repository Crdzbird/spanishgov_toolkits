// swift-tools-version: 5.9
import PackageDescription

/// The plugin is Swift, and the protocol of the card is jmulticard, a Java
/// library that j2objc turned into Objective-C. A target holds one language, so
/// each has its own, and the runtime j2objc needs is a binary.
let package = Package(
    name: "felectronic_dnie_ios",
    platforms: [.iOS("15.0")],
    products: [
        .library(name: "felectronic-dnie-ios", targets: ["felectronic_dnie_ios"]),
    ],
    targets: [
        .target(
            name: "felectronic_dnie_ios",
            dependencies: ["felectronic_dnie_jmulticard"]
        ),
        .target(
            name: "felectronic_dnie_jmulticard",
            dependencies: ["JRE"],
            exclude: [
                "jmulticard-objc/resources",
                "jmulticard-objc/afirma/afirma_resources",
            ],
            cSettings: [
                .define("J2OBJC", to: "1"),
                .headerSearchPath("j2objc"),
                .headerSearchPath("jmulticard-objc"),
                .headerSearchPath("jmulticard-objc/afirma"),
                .unsafeFlags(["-fno-objc-arc"]),
            ],
            linkerSettings: [
                .linkedLibrary("z"),
                .linkedLibrary("icucore"),
                .linkedLibrary("iconv"),
                .unsafeFlags(["-ObjC"]),
            ]
        ),
        .binaryTarget(
            name: "JRE",
            url: "https://github.com/Crdzbird/spanishgov_toolkits/releases/download/j2objc-jre-3.0.0/JRE.xcframework-3.0.0.zip",
            checksum: "b7c829a683c3ecd82d8f1a719491dd2b45f63b701c9dc62296f5961f2482f0d4"
        ),
    ]
)

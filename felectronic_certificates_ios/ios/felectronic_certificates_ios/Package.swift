// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "felectronic_certificates_ios",
    platforms: [.iOS("13.0")],
    products: [
        .library(name: "felectronic-certificates-ios", targets: ["felectronic_certificates_ios"]),
    ],
    targets: [
        .target(name: "felectronic_certificates_ios"),
    ]
)

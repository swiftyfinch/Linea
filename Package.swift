// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Linea",
    products: [
        .library(name: "Linea", targets: ["Linea"])
    ],
    targets: [
        .target(name: "Linea"),
        .testTarget(name: "LineaTests", dependencies: ["Linea"])
    ]
)

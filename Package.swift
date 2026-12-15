// swift-tools-version:5.9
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

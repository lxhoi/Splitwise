// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TripLedger",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "TripLedger", targets: ["TripLedger"])],
    targets: [
        .target(name: "TripLedger"),
        .testTarget(name: "TripLedgerTests", dependencies: ["TripLedger"]),
    ]
)

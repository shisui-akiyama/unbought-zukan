// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "MononomaCore", platforms: [.iOS(.v17), .macOS(.v14)], products: [.library(name: "MononomaCore", targets: ["MononomaCore"])], targets: [.target(name: "MononomaCore"), .testTarget(name: "MononomaCoreTests", dependencies: ["MononomaCore"])])

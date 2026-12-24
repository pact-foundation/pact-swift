// swift-tools-version:5.7

import PackageDescription

let package = Package(
	name: "PactSwift",

	platforms: [
		.macOS("14.0"),
		.iOS(.v16),
	],

	products: [
		.library(
			name: "PactSwift",
			targets: ["PactSwift"]
		)
	],

	dependencies: [
		.package(url: "https://github.com/pact-foundation/pact-swift-xcframework", exact: "0.5.12"),
		.package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.16.0"),
	],

	targets: [

		// PactSwift
		.target(
			name: "PactSwift",
			dependencies: [
				.product(name: "PactSwiftMockServer", package: "pact-swift-xcframework", condition: .when(platforms: [.iOS, .macOS])),
			],
			path: "./Sources"
		),

		// Tests
		.testTarget(
			name: "PactSwiftTests",
			dependencies: [
				"PactSwift",
				.product(name: "InlineSnapshotTesting", package: "swift-snapshot-testing"),
			],
			path: "./Tests"
		),
	],
	swiftLanguageVersions: [.v5]
)

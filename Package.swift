// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "SystemUp",
  platforms: [.macOS(.v14), .iOS(.v15), .tvOS(.v15), .watchOS(.v9), .macCatalyst(.v15)],
  products: [
    .library(name: "SystemUp", targets: ["SystemUp"]),
    .library(name: "SystemPath", targets: ["SystemPath"]),
    .library(name: "IOModule", targets: ["IOModule"]),
    .library(name: "IOStreams", targets: ["IOStreams"]),
    .library(name: "SystemFileManager", targets: ["SystemFileManager"]),
    .library(name: "Command", targets: ["Command"]),
  ],
  traits: [
    "SwiftSystem",
    .default(enabledTraits: []),
  ],
  dependencies: [
    .package(url: "https://github.com/kojirou1994/CUtility.git", from: "0.9.0"),
    .package(url: "https://github.com/kojirou1994/LittleC.git", branch: "main"),
    .package(url: "https://github.com/apple/swift-system.git", from: "1.0.0"),
  ],
  targets: [
    .target(
      name: "SystemLibc",
      dependencies: [
        .product(name: "LittleC", package: "LittleC"),
      ]),
    .target(
      name: "SystemUp",
      dependencies: [
        "SystemLibc",
        .product(name: "SyscallValue", package: "CUtility"),
        .product(name: "CUtility", package: "CUtility"),
        .product(name: "SwiftExperimental", package: "CUtility"),
      ],
      swiftSettings: [
        .define("APPLE", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .macCatalyst])),
        .define("UNIX_BSD", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .macCatalyst])),
        .unsafeFlags(["-Xfrontend", "-disable-stack-protector"]),
        .enableExperimentalFeature("Extern"),
        .enableExperimentalFeature("LifetimeDependence"),
        .enableExperimentalFeature("Lifetimes"),
        .enableExperimentalFeature("StaticExclusiveOnly"),
      ]
    ),
    .target(
      name: "SystemPath",
      dependencies: [
        .product(name: "CStringInterop", package: "CUtility"),
        .product(name: "SystemPackage", package: "swift-system", condition: .when(platforms: [.linux], traits: ["SwiftSystem"])),
        .product(name: "CUtilityDarwin", package: "CUtility", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS])),
      ],
      swiftSettings: [
        .define("APPLE", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .macCatalyst])),
      ],
    ),
    .target(
      name: "IOModule",
      dependencies: [
      ]),
    .target(
      name: "IOStreams",
      dependencies: [
        "IOModule",
        "SystemUp",
      ]),
    .target(
      name: "SystemFileManager",
      dependencies: [
        "SystemUp",
      ],
      swiftSettings: [
        .define("APPLE", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .macCatalyst])),
        .define("UNIX_BSD", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .macCatalyst])),
      ]
    ),
    .target(
      name: "Command",
      dependencies: [
        "SystemUp",
        "SystemPath",
      ]),
    .testTarget(
      name: "SystemExtensionTests",
      dependencies: ["SystemUp", "SystemFileManager"]),
  ]
)

package.targets.append(contentsOf: [
])

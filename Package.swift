// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "DebtFlow",
    targets: [
        .executableTarget(
            name: "DebtFlow",
            path: "Sources/DebtFlow",
            exclude: ["implementation_plan.md"],
            linkerSettings: [
                .linkedLibrary("ws2_32", .when(platforms: [.windows]))
            ]
        ),
        .testTarget(
            name: "DebtFlowTests",
            dependencies: ["DebtFlow"],
            path: "Tests/DebtFlowTests"
        )
    ]
)
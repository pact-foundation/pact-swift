# Releasing

There are two kinds of release. [Architecture](ARCHITECTURE.md) explains how the repositories fit together.

- **Only `pact-swift` changed:** go to [Release pact-swift](#release-pact-swift).
- **You need a newer `pact_ffi`, or a fix in the Swift wrapper:** release the framework first, then update `pact-swift` to use it.

## Release the framework

This happens in `pact-swift-mock-server`. Follow its [release guide][mock-server-release]. The Rust libraries take about an hour to build the first time.

When it's done, there's a new release in [`pact-swift-xcframework`][xcframework-releases], such as `v0.5.12`.

## Use the new framework in pact-swift

The version is pinned exactly, in four places:

1. `Package.swift`: change `exact: "0.5.12"`.
2. `Package.resolved`: run `swift package resolve` to update it.
3. `PactSwift.xcodeproj`: open it in Xcode, select the project, then change the version under **Package Dependencies**.
4. `Tests/Model/PactTests.swift`: update the version that the test expects.

Run `./Scripts/run_tests`, then open a pull request. CI tests it on iOS and macOS with two versions of Xcode.

> [!IMPORTANT]
> Never replace a framework version that a released `pact-swift` uses. People who already have it would get a checksum or revision error. Release a new version instead.

## Release pact-swift

### Before you start

- Everything you want to release is merged, and CI passed.
- You're on `main`, it matches `origin/main`, and you have no uncommitted changes.
- You can push to `main`.
- You've picked a version number: a new major version for breaking changes, minor for features, patch for fixes.
- For a new major version, [the migration guide](MIGRATING.md) covers the changes.
- You've drafted a release on [GitHub][releases]. Don't publish it yet.

### Rehearse

```sh
./Scripts/release 2.1.0 'Name of the release' -d
```

`-d` has to come last. The script asks a few questions and lists the commits it would release. It doesn't commit, tag or push anything.

### Release

Run the same command without `-d`:

```sh
./Scripts/release 2.1.0 'Name of the release'
```

The script:

1. Adds the commits since the last release to `CHANGELOG.md`.
2. Writes the new version to `Sources/Model/PactSwiftVersion.swift` and `Configurations/Project-Shared.xcconfig`. It replaces the second line of each file, so don't move those lines.
3. Commits, creates the tag `v2.1.0`, and pushes both to `main` together.

The tag is the release: as soon as it's pushed, Swift Package Manager can use it.

### Afterwards

1. On GitHub, choose the new tag in your draft release and publish it.
2. Check that the [example projects][examples] still work with the new version.

### If it goes wrong

- **The script stopped before pushing:** nothing is public. Run `git status`, `git log -1` and `git tag --points-at HEAD` to see whether it left changes, a commit or a tag on your Mac, and undo those before trying again.
- **The tag is already pushed:** don't move or delete it, because people may already be using it. Fix the problem and release a new patch version.

[examples]: https://github.com/surpher/pact-swift-examples
[mock-server-release]: https://github.com/pact-foundation/pact-swift-mock-server/blob/main/docs/development-and-release.md
[releases]: https://github.com/pact-foundation/pact-swift/releases
[xcframework-releases]: https://github.com/pact-foundation/pact-swift-xcframework/releases

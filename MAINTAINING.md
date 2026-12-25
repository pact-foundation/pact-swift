# Maintaining pact-swift

This page is for anyone who looks after `pact-swift` and [`pact-swift-mock-server`][mock-server], or is thinking about helping.

## Who looks after it

The [Pact Foundation][pact-foundation] maintains both projects, together with the community.

To help, start with a pull request or by answering issues. [Core Contributor Expectations][core-contributor] explains how to become a regular contributor. To reach the maintainers, ask on the [Pact Slack][pact-slack].

## What support to expect

This is a community project, with no guaranteed response times.

- **Questions:** ask on the [Pact Slack][pact-slack].
- **Bugs:** open an issue with a small test that shows the problem. A pull request that fixes it is more likely to get attention than an issue alone.
- **Security problems:** follow the [security policy][security], not a public issue.

Only the latest release gets fixes.

## What there is to do

| Task | When | How |
| --- | --- | --- |
| Review pull requests | As they arrive | CI has to pass. See [ADR-002][adr-002] and [ADR-003][adr-003] for the coding style |
| Take a new version of `pact_ffi` | When [`pact-reference`][pact-reference] releases a fix or feature you need | [Releasing][releasing] |
| Release `pact-swift` | When there are changes worth shipping | [Releasing][releasing] |
| Update Xcode and simulator versions in CI | When GitHub removes an old version from its [macOS images][runner-images] | `.github/workflows` in each repository |

## Access

| To do this | You need |
| --- | --- |
| Merge pull requests | Write access to the repository |
| Release `pact-swift` | Permission to push to its `main` branch, which is protected |
| Release the framework | Permission to push to `main` in both `pact-swift-mock-server` and [`pact-swift-xcframework`][xcframework], and a key for signing commits |

A Pact Foundation admin can grant these.

Releases run on a maintainer's Mac and use their own GitHub login, so they don't need any stored secrets. The workflows in `pact-swift-mock-server` mention two secrets, but neither has to be set:

- `CODECOV_TOKEN` is for uploading coverage reports.
- `RELEASE_PAT` is for creating the GitHub release after a merge. Without it, the workflow uses GitHub's built-in token.

## Known gaps

These would make good contributions:

- **Skipped tests:** search `Tests` for `XCTSkip`. Each one gives its reason.
- **Missing matchers and generators:** search `Sources/Matchers` for `TODO`. Values from provider state are the biggest gap, as version 1 supported them.
- **Log level:** `ProviderVerifier.Options` accepts a `logLevel` but ignores it.
- **Filters:** when verifying a provider, only the first state or description in a filter is used.
- **Linux:** version 1 supported it and version 2 doesn't. `Scripts/build_test_linux` and `Scripts/build_rust_dependencies` are left over from then.
- **Mock server:** see its [known issues][mock-server-issues]. The most important is that its pull requests aren't tested automatically.

[adr-002]: Documentation/ADRs/ADR-002-Coding_standard.md
[adr-003]: Documentation/ADRs/ADR-003-Organization_of_type_members.md
[core-contributor]: Documentation/CORE_CONTRIBUTOR.md
[mock-server]: https://github.com/pact-foundation/pact-swift-mock-server
[mock-server-issues]: https://github.com/pact-foundation/pact-swift-mock-server/blob/main/docs/known-issues.md
[pact-foundation]: https://github.com/pact-foundation
[pact-reference]: https://github.com/pact-foundation/pact-reference
[pact-slack]: https://slack.pact.io
[releasing]: Documentation/RELEASING.md
[runner-images]: https://github.com/actions/runner-images/tree/main/images/macos
[security]: SECURITY.md
[xcframework]: https://github.com/pact-foundation/pact-swift-xcframework

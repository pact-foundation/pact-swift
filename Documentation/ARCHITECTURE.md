# Architecture

`pact-swift` is a thin Swift layer. The work of matching requests, running the mock server and verifying providers is done by `pact_ffi`, a Rust library shared by many Pact implementations.

## The repositories

```mermaid
flowchart LR
    A["pact-reference<br/>Rust source of pact_ffi"] --> B["pact-swift-mock-server<br/>Swift wrapper and build scripts"]
    B -->|release script| C["pact-swift-xcframework<br/>published binary"]
    C -->|Swift package| D["pact-swift<br/>what people install"]
    D --> E["Your tests"]
```

| Repository | What it holds | Changes when |
| --- | --- | --- |
| [`pact-reference`][pact-reference] | The Rust library. Not specific to Swift | Its own maintainers release it |
| [`pact-swift-mock-server`][mock-server] | The Swift code that calls the Rust library, and the scripts that build both into a framework | There's a new `pact_ffi`, or the wrapper needs a fix |
| [`pact-swift-xcframework`][xcframework] | A `Package.swift` that points to the built framework. Written by the release script, so never edit it by hand | Each release of `pact-swift-mock-server` |
| `pact-swift` (this one) | Matchers, convenience methods and the provider verification API | Most day-to-day work |

The binary has its own repository because of its size. The Rust libraries come to more than 200 MB, and this way nobody has to download or build them to use `pact-swift`.

## Where does a change belong?

Some types you use through `pact-swift` are defined in `pact-swift-mock-server`. `import PactSwift` makes them available too, so the split is easy to miss.

| If it's about | Look in |
| --- | --- |
| Matchers and generators, such as `.like` and `.randomUUID` | `pact-swift`, `Sources/Matchers` |
| `jsonBody`, `queryParam(_:value:)`, `contentType` and similar helpers | `pact-swift`, `Sources/Model/*+Extensions.swift` |
| `ProviderVerifier` and `PactBroker` | `pact-swift`, `Sources` |
| `Pact`, `PactBuilder`, `Interaction` or logging | `pact-swift-mock-server`, `Sources` |
| Build errors that mention `PactSwiftMockServer` | `pact-swift-mock-server`, `Support/Scripts` |
| Whether a request matches, or what ends up in the contract file | Usually `pact-reference` |

## What happens in a consumer test

1. `Pact` and `PactBuilder` describe the consumer, the provider and where to write the contract.
2. `uponReceiving`, `given`, `withRequest` and `willRespond` pass one interaction to the Rust library. Matchers are encoded as JSON that it understands.
3. `verify` starts a mock server on a free port, inside the test process, and gives your closure its URL.
4. Your closure calls the mock server with your own API client.
5. If the requests matched, the interaction is added to the contract file. If not, `verify` throws an error that lists each mismatch.

The contract file is added to, not replaced. An interaction whose test you delete stays in the file until you delete the file.

## What happens when verifying a provider

1. `ProviderVerifier.Options` says where the provider is running and where the contracts are: a broker, folders, files or URLs.
2. For each interaction, the Rust library sends the provider state to `stateChangeURL`, if you set one, then sends the request to the provider.
3. It compares the response with the contract. `verify` returns the result, and also fails the current test if something doesn't match.

`verify` blocks its thread until it finishes. If the provider runs in the same process, call `verify` from another thread.

## Tests

`Tests/Services/PactContractTests.swift` runs whole interactions against the real mock server. The other tests cover one type each, and many compare the JSON sent to the Rust library with a snapshot.

[mock-server]: https://github.com/pact-foundation/pact-swift-mock-server
[pact-reference]: https://github.com/pact-foundation/pact-reference
[xcframework]: https://github.com/pact-foundation/pact-swift-xcframework

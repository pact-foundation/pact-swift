# Moving from version 1 to version 2

Version 2 has a new home, `pact-foundation/pact-swift`, and a new way to write consumer tests. Provider verification works as before.

If you can't move yet, version 1 is still available from [`surpher/PactSwift`][old-repo], but it no longer gets fixes.

## Check that you can upgrade

| | Version 1 | Version 2 |
| --- | --- | --- |
| iOS | 12 or later | 16 or later |
| macOS | 10.13 or later | 14 or later |
| tvOS, Linux, Intel Macs | Supported | Not supported |
| Objective-C | `PFMockService` | Not supported |
| Installation | | Swift Package Manager only |

These features don't have a replacement yet:

- `Matcher.FromProviderState` and `ExampleGenerator.ProviderStateGenerator`
- `Matcher.EachKeyLike`
- `Matcher.IncludesLike` with more than one string
- A mock server that uses HTTPS

## Change the package

Replace `https://github.com/surpher/PactSwift` with `https://github.com/pact-foundation/pact-swift`, starting from version 2.0.0. The product and the import are still called `PactSwift`. In a `Package.swift`, the package name in `.product(name: "PactSwift", package: ...)` becomes `"pact-swift"`.

## Change the consumer tests

Version 1:

```swift
static var mockService = MockService(consumer: "Example-iOS-app", provider: "some-api-service")

func testGetUser() {
  Self.mockService
    .uponReceiving("A request for a user")
    .given("user exists")
    .withRequest(method: .GET, path: "/api/users/1")
    .willRespondWith(
      status: 200,
      body: [
        "id": Matcher.IntegerLike(1),
        "first_name": Matcher.SomethingLike("John")
      ]
    )

  Self.mockService.run { mockServiceURL, done in
    let apiClient = RestManager(baseUrl: mockServiceURL)
    apiClient.getUser(id: 1) { user in
      XCTAssertEqual(user?.firstName, "John")
      done()
    }
  }
}
```

Version 2:

```swift
func testGetUser() async throws {
  let pact = try Pact(consumer: "Example-iOS-app", provider: "some-api-service")
    .withSpecification(.v4)
  let builder = PactBuilder(pact: pact, config: .init(pactDirectory: "/tmp/pacts"))

  try builder
    .uponReceiving("A request for a user")
    .given("user exists")
    .withRequest(method: .GET, path: "/api/users/1")
    .willRespond(with: 200) { response in
      try response.jsonBody(
        .like([
          "id": .integer(1),
          "first_name": .like("John")
        ])
      )
    }

  try await builder.verify { context in
    let apiClient = RestManager(baseUrl: context.mockServerURL)
    let user = try await apiClient.getUser(id: 1)

    XCTAssertEqual(user.firstName, "John")
  }
}
```

What's different:

- **Create a `Pact` and a `PactBuilder` in each test.** Don't share them the way you shared `MockService`. Tests with the same consumer and provider names still write to the same contract file.
- **`verify` replaces `run`.** There's no `done` to call and no timeout. It throws if the requests don't match.
- **`mockServerURL` is a `URL`**, not a `String`.
- **You have to say where to write the contract.** Version 2 has no default folder and doesn't read `PACT_OUTPUT_DIR` for you. The folder has to be on your Mac, so run the tests in a simulator or on macOS, not on a device.
- **Contracts use the version of the Pact specification you choose.** Version 1 of the package wrote version 3 contracts. Use `.v3` if your provider's tools can't read version 4.
- **Bodies, headers and query items are set in a closure**, for example `request.jsonBody(...)`, `request.header("Accept", value: "...")` and `request.queryParam("page", value: "1")`.
- **A provider state can have one parameter.** Use `.given(.init(description: "user exists", name: "id", value: "1"))`.

## Change the matchers

Matchers are now short functions. Every value in a dictionary has to be a matcher, so use `.equals("John")` where you had a plain `"John"`.

| Version 1 | Version 2 |
| --- | --- |
| `Matcher.SomethingLike("a")` | `.like("a")` |
| `Matcher.EqualTo("a")` | `.equals("a")` |
| `Matcher.EachLike([...], min: 1)` | `.eachLike([...], min: 1)`. There's no `count` |
| `Matcher.IntegerLike(1)` | `.integer(1)` |
| `Matcher.DecimalLike(1.5)` | `.decimal(1.5)` |
| `Matcher.RegexLike(value: "a1", pattern: #"\w\d"#)` | `.regex(#"\w\d"#, example: "a1")`. The pattern comes first |
| `Matcher.OneOf("a", "b")` | `.oneOf(["a", "b"])` |
| `Matcher.IncludesLike("a")` | `.includes("a")` |
| `Matcher.MatchNull()` | `.null()` |

## Change the example generators

Most generators now also need an example value.

| Version 1 | Version 2 |
| --- | --- |
| `ExampleGenerator.RandomBool()` | `.randomBoolean()` |
| `ExampleGenerator.RandomInt(min: 1, max: 9)` | `.randomInteger(1...9)` |
| `ExampleGenerator.RandomDecimal(digits: 4)` | `.randomDecimal(like: 12.34, digits: 4)` |
| `ExampleGenerator.RandomHexadecimal(digits: 4)` | `.randomHexadecimal(like: "3F2A", digits: 4)` |
| `ExampleGenerator.RandomString(size: 5)` | `.randomString(like: "hello", size: 5)` |
| `ExampleGenerator.RandomString(regex: #"\d{3}"#)` | `.regex(#"\d{3}"#, example: "123")` |
| `ExampleGenerator.RandomUUID()` | `.randomUUID(like: UUID())` |
| `ExampleGenerator.RandomDate(format: "yyyy-MM-dd")` | `.generatedDate("2026-01-31", format: "yyyy-MM-dd")` |
| `ExampleGenerator.RandomTime(format: "HH:mm")` | `.generatedTime("09:41", format: "HH:mm")` |
| `ExampleGenerator.RandomDateTime(format: "yyyy-MM-dd HH:mm")` | `.generatedDatetime("2026-01-31 09:41", format: "yyyy-MM-dd HH:mm")` |
| `ExampleGenerator.DateTimeExpression(expression: "+1 day", format: "yyyy-MM-dd")` | `.generatedDate("2026-01-31", format: "yyyy-MM-dd", expression: "+1 day")` |

## Check the provider tests

The code doesn't need to change, but two options do less than before:

- `logLevel` is ignored.
- `.states` and `.descriptions` filters use only the first value.

## Check the result

Delete the old contract file before you run the new tests. New interactions are added to an existing file, so old ones would stay in it. Then compare the new contract with the old one before you share it with your provider.

The [example projects][examples] show a complete consumer and provider.

[examples]: https://github.com/surpher/pact-swift-examples
[old-repo]: https://github.com/surpher/PactSwift

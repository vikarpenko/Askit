---
name: askit
description: Loads server-defined questionnaires and collects responses in Swift iOS apps, offline-first, using the Askit package (AskitService, FormSession, FormView). Use when an app imports Askit, when the user builds a questionnaire or form whose questions come from a backend as JSON, or needs offline drafts, answer validation, or conditional questions.
license: MIT
metadata:
  version: "1.0.0"
  package-url: "https://github.com/vikarpenko/Askit"
---

# Askit

Askit shows questionnaires that are described as JSON on a server, not hardcoded in the app. It has two products: `Askit` (logic) and `AskitUI` (a ready-made SwiftUI form). The entry point is the `AskitService` actor; a filled-in session becomes a `Response`.

Do not invent other APIs: there is no `AskitService.shared` singleton, no synchronous methods, and questionnaires are never built in code - they come from an `AskitClient`.

## Install

If `import Askit` fails, add the package:

- Xcode project: File -> Add Package Dependencies -> `https://github.com/vikarpenko/Askit`, Up to Next Major from `1.0.0`. Add the `Askit` product, plus `AskitUI` for the form.
- Swift package: `.package(url: "https://github.com/vikarpenko/Askit", from: "1.0.0")` and `"Askit"` / `"AskitUI"` in the target's `dependencies`.

Requires iOS 17+ and Swift 6.0+. `Askit` is cross-platform; `AskitUI` is iOS only.

## Core pattern

```swift
import Askit

let service = AskitService(
    client: HTTPAskitClient(baseURL: URL(string: "https://example.com/api")!),
    directory: .applicationSupportDirectory.appending(path: "Askit")
)

let (session, isDraftOutdated) = try await service.startSession(questionnaireId: "demo")
try await service.submit(response)   // queue the response and try to send it
try await service.sendPending()      // retry the queue when back online
```

- `AskitService` is an actor: `await` every call.
- Give it a stable, app-private `directory`; it stores the questionnaire cache, drafts and the response queue there.
- `startSession` restores a matching draft. `isDraftOutdated` is `true` when a draft for an older questionnaire version was discarded.

## Show the form (AskitUI)

```swift
FormView(session: $session) { response in
    Task { try await service.submit(response) }
}
```

`FormView` needs a `Binding<FormSession>`; `onSubmit` fires once with a valid `Response`.

## Build a response yourself

```swift
var session = FormSession(questionnaire: questionnaire, language: "en")
_ = session.setAnswer(.string("Ada"), for: "name")   // false if the id or type is wrong
let issues = session.issues                          // blocks submit while non-empty
let response = try session.makeResponse()            // throws SubmissionError if invalid
```

`AnswerValue` is `.string`, `.number(Double)`, `.bool`, or `.list([String])`. Dates are `.string` in `yyyy-MM-dd`; choice answers store choice ids.

## Custom server

Conform your own type to `AskitClient` to load from any backend:

```swift
struct MyClient: AskitClient {
    func questionnaire(id: String) async throws -> Questionnaire { ... }
    func send(_ response: Response) async throws {
        // Throw AskitClientError.rejected(statusCode:) if the server will never accept it.
        // Any other error keeps the response queued to try again later.
    }
}
```

## Rules

1. Build a `Response` only through `FormSession.makeResponse()`: it collects answers to visible questions and enforces validation. Never construct one by hand.
2. `makeResponse()` includes only answers to currently visible questions; hidden answers are never sent.
3. In a custom client, throw `AskitClientError.rejected(statusCode:)` for a permanently bad response, or it retries forever.
4. Treat every `QuestionnaireIssue` as fatal: the service rejects a questionnaire whose validation list is non-empty. `QuestionnaireValidator.validate(_:)` runs automatically on load.
5. Call `sendPending()` when connectivity returns, for example on `scenePhase == .active`.
6. Keep business logic on `Askit`; import `AskitUI` only for `FormView`.

## Questionnaire JSON

A questionnaire is sections of questions plus shared choice lists. Types: `text`, `integer`, `decimal`, `rating`, `date`, `boolean`, `singleChoice`, `multipleChoice`. Validators: `range`, `length`, `format` (email or phone), `selection`. A `showIf` condition (`equals`, `notEquals`, `lessThan`, `greaterThan`, `contains`, `isAnswered`, or an `all` / `any` group) may only reference an earlier question. See the project README for the full schema.

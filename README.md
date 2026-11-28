# Askit
Askit is a Swift package for dynamic forms. A questionnaire is described in JSON on the server, and the app shows it, checks the answers and sends them back. Questionnaires are cached for offline use, unfinished answers are kept as drafts, and responses wait in a queue until the server accepts them.

## Contents
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
  - [Create a service](#1-create-a-service)
  - [Show the form](#2-show-the-form)
  - [Send responses saved offline](#3-send-responses-saved-offline)
  - [Custom UI](#4-custom-ui)
  - [Custom network client](#5-custom-network-client)
- [JSON format](#json-format)
  - [Questionnaire](#questionnaire)
  - [Localization](#localization)
  - [Questions](#questions)
  - [Validators](#validators)
  - [Conditions](#conditions)
  - [Response](#response)
- [Documentation](#documentation)
- [Using with AI coding agents](#using-with-ai-coding-agents)
- [Example](#example)
- [License](#license)

## Features
- **Dynamic forms:** build questionnaires from JSON with sections, 8 question types (text, integer, decimal, rating, date, boolean, single choice and multiple choice), and conditional questions (showIf).
- **Validation:** validate questionnaires before displaying them and check answers for required fields, number ranges, text length, email and phone formats, and the number of selected choices.
- **Offline support:**
    - **Caching:** use the last downloaded questionnaire without an internet connection.
    - **Drafts:** save unfinished answers with `saveDraft` and restore them when the user returns.
    - **Response queue:** store responses locally and retry sending them; a response the server permanently rejects is set aside instead of blocking the queue.
- **Versioning:** link each response to a questionnaire version and discard drafts from older versions.
- **Localization:** a questionnaire can carry several languages and is shown in the device language. Built-in UI strings - buttons, placeholders and validation messages - are English only for now.
- **SwiftUI integration:** use the ready-made SwiftUI form `FormView` or build your own UI with `FormSession`.
- **Flexible networking:** use the built-in HTTP client or provide your own implementation of AskitClient.

## Requirements
- iOS 17+
- Swift 6
- Xcode 16+

## Installation
Askit is available through Swift Package Manager.

### Xcode
1. In your project, go to **File -> Add Package Dependencies...**
2. Enter the repository URL: `https://github.com/vikarpenko/Askit`
3. For **Dependency Rule**, choose **Up to Next Major Version** from `1.0.0`.
4. Add the products to your target: **Askit**, plus **AskitUI** if you want the ready-made form.

### Package.swift
Add the package dependency and the products you need to your target:
```swift
dependencies: [
    .package(url: "https://github.com/vikarpenko/Askit", from: "1.0.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "Askit", package: "Askit"),
            .product(name: "AskitUI", package: "Askit") // optional: SwiftUI form
        ]
    )
]
```

### Products
- **`Askit`** - the logic: models, validation, sessions, storage and networking.
- **`AskitUI`** - the ready-made SwiftUI form (`FormView`). Depends on `Askit`; import it only if you use it.

## Usage
### 1. Create a service
`AskitService` is the entry point. It needs a client that talks to your server and a folder for offline data. The built-in `HTTPAskitClient` uses a REST API. To load questionnaires from a different backend, pass your own `AskitClient` instead - see [Custom network client](#5-custom-network-client).

```swift
import Askit

let service = AskitService(
        client: HTTPAskitClient(
        baseURL: URL(string: "https://example.com/api")!,
        headers: ["Authorization": "Bearer <token>"]
    ),
    directory: .applicationSupportDirectory.appending(path: "Askit")
)
```

### 2. Show the form
`FormView` shows one section per page. Put it inside a `NavigationStack` to show the questionnaire title.

```swift
import SwiftUI
import Askit
import AskitUI

struct QuestionnaireView: View {

    let service: AskitService

    @State private var session: FormSession?
    @State private var isSubmitted = false

    var body: some View {
        NavigationStack {
            if let session = Binding($session) {
                FormView(session: session) { response in
                    isSubmitted = true
                    Task { try? await service.submit(response) }
                }
            } else {
                ProgressView()
            }
        }
        .task {
            do {
                let result = try await service.startSession(questionnaireId: "feedback")
                session = result.session
            } catch {
                // show the error to the user
            }
        }
        .task(id: session) {
            // Saves a draft half a second after the last change.
            guard let session, !isSubmitted else { return }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled, !isSubmitted else { return }
            try? await service.saveDraft(session)
        }
    }
}
```

The returned `isDraftOutdated` flag is `true` when a saved draft no longer matches the questionnaire's version, so a fresh session is started. Show a note asking the user to fill in the form again.

### 3. Send responses saved offline
`submit` saves the response and tries to send it once. Call `sendPending()` when the app becomes active so responses saved while offline are sent too:

```swift
.onChange(of: scenePhase) {
    if scenePhase == .active {
        Task { try? await service.sendPending() }
    }
}
```

### 4. Custom UI
If you prefer to build your own UI instead of using `FormView`, you can use `FormSession` directly. It manages answers, question visibility and validation.

```swift
var session = FormSession(questionnaire: questionnaire, language: "uk")

// Set answers
_ = session.setAnswer(.string("Anna"), for: "name")
_ = session.setAnswer(.bool(true), for: "hasPet")

// Access the form state
session.visibleQuestions  // Visible questions
session.issues            // Validation errors
session.canSubmit         // Whether the form is ready to submit

// Create and submit a response
let response = try session.makeResponse()
try await service.submit(response)
```

### 5. Custom network client
`HTTPAskitClient` uses two endpoints:
- `GET {baseURL}/questionnaires/{id}` returns a questionnaire.
- `POST {baseURL}/responses` receives a response.

For another API, conform your own type to `AskitClient`:

```swift
struct MyClient: AskitClient {

    func questionnaire(id: String) async throws -> Questionnaire {
        // Load and decode the questionnaire.
    }

    func send(_ response: Response) async throws {
        // Throw AskitClientError.rejected(statusCode:) if the server will never accept this response.
        // Any other error keeps it in the queue to try again later.
    }
}
```

## JSON format
The server describes a questionnaire as JSON. Below is a complete example, then each part in detail.

### Questionnaire
```json
{
  "id": "feedback",
  "version": 3,
  "status": "active",
  "language": ["en", "uk"],
  "title": { "en": "Feedback", "uk": "Відгук" },
  "description": { "en": "It takes two minutes.", "uk": "Це займе дві хвилини." },
  "choiceLists": [
    { "id": "pets", "choices": [
      { "id": "cat", "text": { "en": "Cat", "uk": "Кіт" } },
      { "id": "none", "text": { "en": "No pets", "uk": "Немає" }, "exclusive": true }
    ]}
  ],
  "sections": [
    { "id": "about", "title": { "en": "About you", "uk": "Про вас" }, "questions": [
      { "id": "name", "type": "text", "text": { "en": "Your name", "uk": "Ваше ім'я" }, "required": true },
      { "id": "hasPet", "type": "boolean", "text": { "en": "Do you have a pet?", "uk": "У вас є тварина?" } },
      { "id": "pet", "type": "singleChoice", "choiceList": "pets", "allowOther": true,
        "text": { "en": "Which one?", "uk": "Яка?" },
        "showIf": { "question": "hasPet", "operator": "equals", "value": true } }
    ]}
  ]
}
```

| Field | Description |
|---|---|
| `id` | The same for all versions of the questionnaire. |
| `version` | A positive number, increased on every change. Drafts for other versions are discarded. |
| `status` | `draft`, `active` or `retired`. Only `active` questionnaires can be filled in. |
| `language` | One language code (`"en"`) or a list (`["en", "uk"]`). The first one is the default. |
| `title`, `description` | Text. `description` is optional. |
| `choiceLists` | Choice lists shared by choice questions. Optional. |
| `sections` | Sections in display order. Each one has `id`, `title`, `questions` and optional `description` and `showIf`. |

### Localization
Any text is either a plain string, which is the same in every language, or a map of translations:
```json
"text": "Email"
"text": { "en": "Your name", "uk": "Ваше ім'я" }
```

The session uses the device language if it is listed in `language`, otherwise the default one. If a text is translated, it must have a translation for every listed language. Use two-letter codes such as `en` and `uk`, because the device language is matched by its language code.

---

### Questions
Every question has `id`, `type` and `text`. Optional fields:
- `hint`: help text shown under the question;
- `required`: whether an answer is needed (`false` by default);
- `validators`: extra rules for the answer;
- `showIf`: a condition for showing the question.

| `type` | Extra fields | Answer value |
|---|---|---|
| `text` | `multiline` (default `false`) | string |
| `integer` | - | whole number |
| `decimal` | - | number |
| `rating` | `min`, `max` (default 1 and 5) | whole number from `min` to `max` |
| `date` | - | `"yyyy-MM-dd"` |
| `boolean` | - | `true` or `false` |
| `singleChoice` | `choiceList`, `allowOther` | choice id |
| `multipleChoice` | `choiceList`, `allowOther` | list of choice ids |

A choice has `id`, `text` and optional `exclusive`. An exclusive choice, such as "None of the above", cannot be selected together with others. With `allowOther`, the user can pick "Other" and type their own text. The id `other` is reserved for this.

---

### Validators
| `type` | Fields | For |
|---|---|---|
| `range` | `min`, `max` | `integer`, `decimal` |
| `length` | `min`, `max` | `text` |
| `format` | `format`: `email` or `phone` | `text` |
| `selection` | `min`, `max` | `multipleChoice` |

All bounds are inclusive and optional. A phone number is `+` followed by 7-15 digits; spaces, dashes and parentheses are ignored.
```json
"validators": [{ "type": "range", "min": 0, "max": 120 }]
```

---

### Conditions
```json
"showIf": { "question": "age", "operator": "greaterThan", "value": 17 }
"showIf": { "all": [ { ... }, { ... } ] }
"showIf": { "any": [ { ... }, { ... } ] }
```

| `operator` | Meaning |
|---|---|
| `equals`, `notEquals` | The answer equals the value. For multiple choice, order does not matter. |
| `lessThan`, `greaterThan` | For numbers, ratings and dates. |
| `contains` | The selected choices include the value. For multiple choice. |
| `isAnswered` | The question has any answer. No `value` is needed. |

A condition can only refer to a question that comes earlier. Answers to hidden questions are ignored by conditions and are not sent.

---

### Response
The server receives:

```json
{
  "id": "6F1C2A7E-0B5D-4C8E-9F3A-2D7B1E4C5A90",
  "questionnaireId": "feedback",
  "questionnaireVersion": 3,
  "language": "en",
  "startedAt": "2026-11-28T10:00:00Z",
  "submittedAt": "2026-11-28T10:04:12Z",
  "answers": [
    { "questionId": "name", "value": "Anna" },
    { "questionId": "pet", "value": "other", "otherText": "Parrot" }
  ]
}
```

`id` is unique per response, so the server can ignore a response it has already received.

## Documentation
- In Xcode: **Product -> Build Documentation**.
- From the terminal (optional): add [swift-docc-plugin](https://github.com/swiftlang/swift-docc-plugin) to `Package.swift`, then run `swift package generate-documentation --target Askit`.
- Online: the Swift Package Index builds and hosts it.

## Using with AI coding agents
The repository ships an [Agent Skill](https://agentskills.io) in [`skills/askit`](skills/askit/SKILL.md). It tells Claude, Codex, Cursor and other agents how to use Askit correctly in your app.

```bash
npx skills add https://github.com/vikarpenko/Askit --skill askit
```

Or copy `skills/askit` into your project's `.claude/skills/` or `.agents/skills/` folder.

## Example
`Example/AskitDemo` is a SwiftUI app that fills the same questionnaire two ways: **With Askit** and **Without Askit**, hand-built. Compare both implementations to see the difference. Close the package in Xcode before opening the example project: one package can't be open in two windows.

## License
Askit is available under the MIT license. See [LICENSE](LICENSE) for details.


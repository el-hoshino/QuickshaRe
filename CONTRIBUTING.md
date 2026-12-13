# Contributing to QuickshaRe

## Swift APIs

Follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/).
Read the call site before settling on a name. Choose names and argument labels
that explain each value’s role, use consistent terminology, and document what
callers can expect. For example, `qrPicture(for: text)` returns `nil` when the
text cannot be encoded.

## Give alternative results equal weight

When several branches answer the same question, prefer a single
`if` / `else if` / `else` chain. Keep the `return` statements at the same
indentation level so readers can compare the outcomes directly.

```swift
func scanTitle(for text: String, picture: Picture?) -> String {
    if text.isEmpty {
        return "Enter text"
    } else if picture != nil {
        return "Ready to scan"
    } else {
        return "QR code unavailable"
    }
}
```

Avoid a series of independent `if` statements with early returns followed by
a final, unindented `return` unless that makes the control flow clearer. For
example, a `guard` that stops a cancelled task before it updates the UI makes
the boundary between loading and committing the result explicit.

## SwiftUI dependencies

Follow the [environment-based design used in QuickshaRe](https://qiita.com/lovee/items/a7eb15f766ca4da406e9).

- Keep transient view state, such as the draft or selected tab, in the view
  that owns it. Supply shared dependencies at the root of each SwiftUI
  hierarchy, including the share extension.
- Read just the values and actions a view needs through `@Environment`.
  For example, a view that records a code reads `@Environment(\.addHistory)`.
  The root supplies the history manager.
- Expose individual operations as callable values with `callAsFunction` when
  that makes them easy to replace in previews and tests. A small protocol
  also works for a focused dependency such as QR generation.

## Stored properties in structs

Declare stored instance properties with `var` by default. Use a `let` binding
at the call site when the entire value should stay fixed.

Use `let` for a property when changing it must go through an initializer again.
For example, if an initializer validates a range, assigning a new bound
directly could invalidate that range. Keep the bounds fixed and construct a
new validated range instead.

See [why Swift structs benefit from mutable stored properties](https://qiita.com/omochimetaru/items/7265e440418b38088ccb).

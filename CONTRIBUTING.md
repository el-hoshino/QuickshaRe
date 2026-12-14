# Contributing to QuickshaRe

## Swift APIs

Follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/).
Read the call site before settling on a name. Choose names and argument labels
that explain each value’s role, use consistent terminology, and document what
callers can expect. For example, `qrPicture(for: text)` returns `nil` when the
text cannot be encoded.

## Control flow

### Use `guard` for early exits

Use `guard ... else` when an error, a missing prerequisite or cancellation
means the operation should stop. Handle the failure in the `else` block and
keep the normal path at the outer indentation level.

```swift
import Foundation

func sharedURL(from text: String) -> URL? {
    guard let url = URL(string: text), url.scheme != nil, !url.isFileURL else {
        return nil
    }
    return url
}
```

### Give alternative results equal weight

When several branches choose between equally valid outcomes, prefer a single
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

Use separate `if` statements with early returns and a final, unindented
`return` only when doing so makes the control flow clearer.

## SwiftUI dependencies

Use `import SwiftUI` only in UI code. Keep models, domain logic and their
unit tests independent of SwiftUI. Keep managers, generators, their protocols
and other domain types in `Domain/Objects`. For example, `QRPictureGenerator`
owns the Core Image context. The app root supplies it through
`EnvironmentValues.qrCodeGenerator` in `UI`, and views read
`@Environment(\.generateQRCode)` to generate a code.

Follow the [environment-based design used in QuickshaRe](https://qiita.com/lovee/items/a7eb15f766ca4da406e9).

- Keep transient view state, such as the draft or selected tab, in the view
  that owns it. Supply shared dependencies at the root of each SwiftUI
  hierarchy, including the share extension.
- Read just the values and actions a view needs through `@Environment`.
  For example, a view that records a code reads `@Environment(\.addHistory)`.
  The root supplies the history manager.
- Pass a closure directly when a parent or host handles a specific view event.
  For example, the share extension passes `onClose` to `ShareQRCodeView`.

### Domain actions

Use a callable action for a domain operation when its provider and consumer
can be far apart in the view hierarchy. An action can coordinate several
dependencies. Give each action its own file in `Domain/Actions` and keep
managers independent of the actions that use them.

- Give the action an internal initializer that takes the dependencies needed
  for that operation, such as `AddFavoriteAction(favoriteManager:)`.
  Keep the stored closure and the initializer that accepts a closure private.
  Views invoke the action through `callAsFunction`.
- In `UI`, store injectable dependencies with `@Entry`. Build each action in a
  read-only computed property on `EnvironmentValues` using those dependencies.
- Keep the action nonoptional. Implement `static func emptyAction() -> Self`
  to return an action that does nothing. When a required dependency is
  missing, return `.emptyAction()` from the environment property. Use separate
  availability or data properties to decide which controls to show.
- For previews and tests, expose custom behavior through
  `static func preview(_:) -> Self` inside `#if DEBUG` by default.

See [action construction](https://speakerdeck.com/lovee/no-you-dont-need-a-viewmodel?slide=94)
and [environment composition](https://speakerdeck.com/lovee/no-you-dont-need-a-viewmodel?slide=95).

## SwiftUI view identity

When the same view needs different arguments, declare it once and vary the
arguments. For example, keep one label as the favorite status changes.

```swift
Label(
    isFavorite ? "Remove from Favorites" : "Add to Favorites",
    systemImage: isFavorite ? "star.fill" : "star"
)
```

Putting the same view in both branches of an `if` gives it two structural
identities. Switching branches can reset local state or focus. Use conditional
views for distinct content or for content that should appear or disappear.
When only the arrangement changes, choose a layout with `AnyLayout` and
declare its children once.

## Extensions

Use a `private extension` for helpers that belong to one file. If members
are shared across the module, put the extension in a file named for the
extended type. For example, define shared SwiftUI colors in `Color.swift`.
For a large group of extensions, keep the type name in each filename,
as in `EnvironmentValues+Favorites.swift`.

## Property declarations

Write an explicit type for every property, including properties with default
values and property wrappers. Local variables can use type inference.

Declare stored and computed properties before a SwiftUI view’s `body` by
default. This puts the definitions of layout decisions and helper views
above the code that uses them.

Keep view-owned `@State` and `@FocusState` private. Give each `@Environment`
property an explicit value type and leave it internal by default.

```swift
@Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
@State private var draft: String = ""
@FocusState private var isEditing: Bool
```

### Replacing a read-only environment value

Use `.environment(_:_:)` for a writable key path. An action such as
`EnvironmentValues.addFavorite` is a read-only computed property, so the
modifier cannot replace it directly. In a preview or test, an internal
`@Environment` property lets the caller pass a different `Environment` wrapper
to the view’s synthesized memberwise initializer. For example, making
`QRFavoriteButton.addFavorite` private would prevent a preview in another file
from passing the `addFavorite:` argument.

This preview supplies an empty favorites list and redirects the Add action.
Reserve these overrides for previews and tests. Production callers use the
view’s default key paths.

```swift
#if DEBUG
private extension EnvironmentValues {
    var previewFavorites: [Favorite]? { [] }

    var previewAddFavorite: AddFavoriteAction {
        .preview { favorite in print("Would add \(favorite)") }
    }
}

#Preview {
    QRFavoriteButton(
        favorites: .init(\.previewFavorites),
        addFavorite: .init(\.previewAddFavorite),
        content: "https://example.com"
    )
}
#endif
```

See [overriding an environment key path in a preview](https://speakerdeck.com/lovee/no-you-dont-need-a-viewmodel?slide=97).

## Stored properties in structs

Declare stored instance properties with `var` by default. Use a `let` binding
at the call site when the entire value should stay fixed.

Use `let` for a property when changing it must go through an initializer again.
For example, if an initializer validates a range, assigning a new bound
directly could invalidate that range. Keep the bounds fixed and construct a
new validated range instead.

See [why Swift structs benefit from mutable stored properties](https://qiita.com/omochimetaru/items/7265e440418b38088ccb).

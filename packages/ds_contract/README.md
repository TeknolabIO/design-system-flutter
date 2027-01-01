# ds_contract

The v2 API owns constructors, defaults and interaction state. Applications use
the ds facade. Adapters implement DsTier and DsRendererRegistry, apply the
DsAppConfig token themes in buildApp and render the supplied props. Use the
resolved callbacks directly. A null action must stay unavailable. Read-only
fields retain focus and selection.

A renderer supplies native focus, labels, values, visible feedback and layout.
The contract blocks disabled input, supplies state semantics and handles
activation and selection keys left unhandled by focused controls. Tests and
previews can install DsTierScope directly.

Run `dart pub get`, `dart analyze` and `flutter test` here with Flutter installed.

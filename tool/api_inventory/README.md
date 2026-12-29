# API inventory generator

Generates `docs/v2/inventory/api-inventory.md` and `docs/v2/inventory/api-inventory.json` from the public libraries of the design-system packages.

From the repository root:

```bash
(cd tool/api_inventory && dart pub get)
dart run tool/api_inventory/bin/api_inventory.dart
dart run tool/api_inventory/bin/api_inventory.dart --check
```

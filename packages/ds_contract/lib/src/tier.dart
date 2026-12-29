/// SKELETON. Tier identifiers of the v2 design.
enum DsTierId { starter, shadcn, mix, material }

/// SKELETON. A tier supplies renderers. The registry is intentionally empty
/// until the contract interfaces are implemented in WP-01.
abstract interface class DsTier {
  /// Stable tier id.
  DsTierId get id;
}

/// SKELETON. Marker for a component renderer. Props and build methods are
/// defined per component in WP-01, as specified in docs/v2/CONTRACT.md.
abstract interface class DsRenderer {
  /// Canonical component this renderer paints.
  String get component;
}

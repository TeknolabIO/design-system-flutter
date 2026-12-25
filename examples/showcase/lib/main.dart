import 'package:flutter/material.dart';

import 'src/showcase_state.dart';
import 'src/tier_material_view.dart';
import 'src/tier_mix_view.dart';
import 'src/tier_shadcn_view.dart';
import 'src/tier_starter_view.dart';

const String _envTier = String.fromEnvironment(
  'DS_TIER',
  defaultValue: 'starter',
);

void main() {
  runApp(ShowcaseBootstrap(tier: ShowcaseTier.fromName(_envTier)));
}

class ShowcaseBootstrap extends StatelessWidget {
  const ShowcaseBootstrap({super.key, required this.tier});

  final ShowcaseTier tier;

  @override
  Widget build(BuildContext context) {
    return switch (tier) {
      ShowcaseTier.starter => const StarterTierShowcase(),
      ShowcaseTier.shadcn => const ShadcnTierShowcase(),
      ShowcaseTier.mix => const MixTierShowcase(),
      ShowcaseTier.material => const MaterialTierShowcase(),
    };
  }
}

import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

enum ShowcaseTier {
  starter(
    slug: 'starter',
    packageName: 'ds_starter',
    title: 'Starter Tier',
    tagline: 'Restricted & opinionated multiplatform admin shell themed only via BrandConfig.',
  ),
  shadcn(
    slug: 'shadcn',
    packageName: 'ds_shadcn',
    title: 'Shadcn Tier',
    tagline: 'Minimalist shadcn_ui visual layer with crisp borders, zinc/slate surfaces, and BrandConfig bridge.',
  ),
  mix(
    slug: 'mix',
    packageName: 'ds_mix',
    title: 'Mix Tier',
    tagline: 'Utility-first composable primitives powered by Mix tokens with live radius, density, and surface controls.',
  ),
  material(
    slug: 'material',
    packageName: 'ds_material',
    title: 'Material 3 Tier',
    tagline: 'Catalog-ready Material 3 tonal surfaces with comfortable, compact, and high-contrast density presets.',
  );

  const ShowcaseTier({
    required this.slug,
    required this.packageName,
    required this.title,
    required this.tagline,
  });

  final String slug;
  final String packageName;
  final String title;
  final String tagline;

  static ShowcaseTier fromName(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final value in ShowcaseTier.values) {
      if (value.slug == normalized) return value;
    }
    return ShowcaseTier.starter;
  }
}

enum ShowcaseFlow { login, onboarding, dashboard }

@immutable
class BrandPreset {
  const BrandPreset({
    required this.id,
    required this.label,
    required this.brandName,
    required this.primary,
    required this.secondary,
  });

  final String id;
  final String label;
  final String brandName;
  final Color primary;
  final Color secondary;

  BrandConfig toBrandConfig({
    BrandSpacing? spacing,
    BrandRadii? radii,
  }) {
    return BrandConfig(
      brandName: brandName,
      primary: primary,
      secondary: secondary,
      spacing: spacing ?? const BrandSpacing(),
      radii: radii ?? const BrandRadii(),
    );
  }
}

const List<BrandPreset> kBrandPresets = [
  BrandPreset(
    id: 'teknolab',
    label: 'Teknolab Blue',
    brandName: 'Teknolab Console',
    primary: Color(0xFF1D4ED8),
    secondary: Color(0xFF0F766E),
  ),
  BrandPreset(
    id: 'myharness',
    label: 'MyHarness Indigo',
    brandName: 'MyHarness Ops',
    primary: Color(0xFF4F46E5),
    secondary: Color(0xFF0284C7),
  ),
  BrandPreset(
    id: 'supercash',
    label: 'Supercash Emerald',
    brandName: 'Supercash Admin',
    primary: Color(0xFF059669),
    secondary: Color(0xFF0D9488),
  ),
  BrandPreset(
    id: 'enlive',
    label: 'Enlive Amber',
    brandName: 'Enlive Portal',
    primary: Color(0xFFD97706),
    secondary: Color(0xFF0F766E),
  ),
  BrandPreset(
    id: 'crimson',
    label: 'Crimson Studio',
    brandName: 'Crimson Suite',
    primary: Color(0xFFBE123C),
    secondary: Color(0xFF7C3AED),
  ),
  BrandPreset(
    id: 'zinc',
    label: 'Zinc Mono',
    brandName: 'Zinc Workspace',
    primary: Color(0xFF18181B),
    secondary: Color(0xFF52525B),
  ),
];

@immutable
class SampleDeployment {
  const SampleDeployment({
    required this.id,
    required this.service,
    required this.region,
    required this.status,
    required this.tone,
    required this.owner,
    required this.latencyMs,
    required this.updatedAt,
  });

  final String id;
  final String service;
  final String region;
  final String status;
  final DsBadgeTone tone;
  final String owner;
  final int latencyMs;
  final String updatedAt;
}

const List<SampleDeployment> kSampleDeployments = [
  SampleDeployment(
    id: 'DEP-1042',
    service: 'myharness-runner-api',
    region: 'us-east-1',
    status: 'Healthy',
    tone: DsBadgeTone.success,
    owner: 'Ana Costa',
    latencyMs: 38,
    updatedAt: '2m ago',
  ),
  SampleDeployment(
    id: 'DEP-1041',
    service: 'supercash-ledger-sync',
    region: 'sa-east-1',
    status: 'Healthy',
    tone: DsBadgeTone.success,
    owner: 'Lucas Silva',
    latencyMs: 54,
    updatedAt: '11m ago',
  ),
  SampleDeployment(
    id: 'DEP-1040',
    service: 'enlive-notifications-worker',
    region: 'us-east-1',
    status: 'Degraded',
    tone: DsBadgeTone.warning,
    owner: 'Marina Rocha',
    latencyMs: 215,
    updatedAt: '24m ago',
  ),
  SampleDeployment(
    id: 'DEP-1039',
    service: 'design-system-mcp-edge',
    region: 'us-east-1',
    status: 'Healthy',
    tone: DsBadgeTone.success,
    owner: 'Rafael Lima',
    latencyMs: 29,
    updatedAt: '41m ago',
  ),
  SampleDeployment(
    id: 'DEP-1038',
    service: 'billing-webhook-replay',
    region: 'eu-west-1',
    status: 'Failed',
    tone: DsBadgeTone.danger,
    owner: 'Carla Mendes',
    latencyMs: 0,
    updatedAt: '1h ago',
  ),
  SampleDeployment(
    id: 'DEP-1037',
    service: 'analytics-rollup-cron',
    region: 'us-east-1',
    status: 'Queued',
    tone: DsBadgeTone.info,
    owner: 'Pedro Alves',
    latencyMs: 0,
    updatedAt: '2h ago',
  ),
];

@immutable
class SampleMember {
  const SampleMember({
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.tone,
    required this.lastActive,
  });

  final String name;
  final String email;
  final String role;
  final String status;
  final DsBadgeTone tone;
  final String lastActive;
}

const List<SampleMember> kSampleMembers = [
  SampleMember(
    name: 'Ana Costa',
    email: 'ana@teknolab.example',
    role: 'Owner',
    status: 'Active',
    tone: DsBadgeTone.success,
    lastActive: 'Online now',
  ),
  SampleMember(
    name: 'Lucas Silva',
    email: 'lucas@teknolab.example',
    role: 'Admin',
    status: 'Active',
    tone: DsBadgeTone.success,
    lastActive: '8m ago',
  ),
  SampleMember(
    name: 'Marina Rocha',
    email: 'marina@teknolab.example',
    role: 'Operator',
    status: 'MFA Pending',
    tone: DsBadgeTone.warning,
    lastActive: '1h ago',
  ),
  SampleMember(
    name: 'Rafael Lima',
    email: 'rafael@teknolab.example',
    role: 'Viewer',
    status: 'Invited',
    tone: DsBadgeTone.info,
    lastActive: 'Pending',
  ),
];

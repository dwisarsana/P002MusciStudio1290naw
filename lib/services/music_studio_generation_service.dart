// lib/services/music_studio_generation_service.dart
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../replicate_nano_banana_service_multi.dart';
import '../safe_prompt_filter.dart';

export '../replicate_nano_banana_service_multi.dart'
    show GenerationConfig, UnsafePromptException, NetworkException;

/// Builds an optimised Replicate prompt from the settings that the
/// user selected in [CustomStudioScreen].
class MusicStudioPromptBuilder {
  static const _floorMaterials = [
    'acoustic rubber flooring',
    'premium studio hardwood',
    'anti-static studio vinyl',
    'thick sound-absorbing carpet',
    'heavy-duty equipment matting',
    'sleek metallic epoxy',
    'classic herringbone wood',
    'isolated drum platform',
    'acoustic cork flooring',
    'retro studio checkered tile',
  ];

  static const _wallFinishes = [
    'acoustic foam panels',
    'wood diffusers',
    'fabric-wrapped panels',
    'exposed brick with acoustic treatment',
    'soundproof studio glass',
    'raw concrete with diffusers',
    'heavy sound blankets',
    'gobo isolation panels',
  ];

  static const _ceilingTypes = [
    'suspended acoustic cloud panels',
    'exposed pipes with bass traps',
    'professional drop acoustic tiles',
    'wood beams with diffusers',
    'corner bass traps',
    'soundproof double-drywall ceiling',
  ];

  static const _lightingStyles = [
    'cool neon cyan accent lighting',
    'vibrant neon pink and magenta lighting',
    'warm vintage Edison bulb lighting',
    'bright studio-white task lighting',
    'dynamic RGB color-changing lighting',
    'soft dim ambient lighting',
    'recessed LED downlights',
    'dramatic industrial pendant lighting',
  ];

  static const _amenityTypes = [
    'analog mixing console',
    'outboard gear racks',
    'tape machine setup',
    'flush-mounted studio monitors',
    'master MIDI keyboard controller',
    'hardware synthesizer wall',
  ];

  static String build({
    required String styleName,
    required Map<String, dynamic> settings,
  }) {
    final parts = <String>[];

    // ── Preservation prefix ──────────────────────────────────────────────────
    parts.add(
      'Transform this existing music studio photo while preserving the '
      'exact same camera angle, perspective, spatial layout, '
      'and surrounding structure.',
    );

    // ── Style ────────────────────────────────────────────────────────────────
    parts.add('Apply a $styleName music studio interior design to the space.');

    // ── Room type ────────────────────────────────────────────────────────────
    final roomType = settings['roomType'] as String?;
    if (roomType != null && roomType.isNotEmpty) {
      parts.add('Design this as a $roomType with all appropriate furniture, '
          'equipment, and decor for that purpose.');
    }

    // ── Atmosphere ───────────────────────────────────────────────────────────
    final season = settings['season'] as String?;
    if (season != null && season.isNotEmpty) {
      parts.add('Give the space a $season atmosphere with '
          'fitting colors, textures, and mood.');
    }

    // ── Lighting mood ────────────────────────────────────────────────────────
    final timeOfDay = settings['timeOfDay'] as String?;
    if (timeOfDay != null && timeOfDay.isNotEmpty) {
      parts.add('Overall lighting ambiance should feel like $timeOfDay.');
    }

    // ── Furniture density ────────────────────────────────────────────────────
    final density = (settings['density'] as num?)?.toDouble() ?? 0.5;
    if (density > 0.7) {
      parts.add('Pack the space with abundant furniture, decor items, and accessories.');
    } else if (density < 0.3) {
      parts.add('Keep the layout minimal and open — very few furniture pieces, '
          'maximising floor space.');
    } else {
      parts.add('Balanced furniture layout with well-spaced pieces and breathing room.');
    }

    // ── TV / screen size ─────────────────────────────────────────────────────
    final treeSize = (settings['treeSize'] as num?)?.toDouble() ?? 0.5;
    if (treeSize > 0.7) {
      parts.add('Feature a large wall-mounted TV or projector screen as a focal point.');
    } else if (treeSize > 0.35) {
      parts.add('Include a medium-sized TV or display screen.');
    } else {
      parts.add('No large screens — keep the space screen-free or with a small monitor.');
    }

    // ── Neon / LED intensity ─────────────────────────────────────────────────
    final flowers = (settings['flowers'] as num?)?.toDouble() ?? 0.3;
    if (flowers > 0.65) {
      parts.add('Abundant neon signs and LED strip lighting in vibrant colors.');
    } else if (flowers > 0.25) {
      parts.add('Tasteful neon accents and LED underlighting for atmosphere.');
    }

    // ── Amenities scale ──────────────────────────────────────────────────────
    final water = (settings['water'] as num?)?.toDouble() ?? 0.0;
    if (water > 0.5) {
      parts.add('Fully equipped amenity zone with bar, appliances and entertainment setup.');
    } else if (water > 0.2) {
      parts.add('Basic amenities such as a small bar or beverage station included.');
    }

    // ── Ambient intensity ────────────────────────────────────────────────────
    final sunlight = (settings['sunlight'] as num?)?.toDouble() ?? 0.7;
    if (sunlight > 0.65) {
      parts.add('Bright, well-lit space with high ambient light throughout.');
    } else if (sunlight > 0.35) {
      parts.add('Moderately lit space with balanced ambient and accent lighting.');
    } else {
      parts.add('Moody, dimly lit atmosphere with targeted accent lighting.');
    }

    // ── Color vibrancy ───────────────────────────────────────────────────────
    final vibrancy = (settings['colorVibrancy'] as num?)?.toDouble() ?? 0.6;
    if (vibrancy > 0.7) {
      parts.add('Bold, highly saturated color palette throughout the space.');
    } else if (vibrancy < 0.3) {
      parts.add('Muted, desaturated tones — neutral grays, blacks, and earth tones.');
    }

    // ── Brightness ───────────────────────────────────────────────────────────
    final brightness = (settings['brightness'] as num?)?.toDouble() ?? 0.6;
    if (brightness > 0.75) {
      parts.add('Very bright lighting — almost showroom or studio level illumination.');
    } else if (brightness < 0.3) {
      parts.add('Very dim, low-key lighting with deep shadows and contrast.');
    }

    // ── Floor material ───────────────────────────────────────────────────────
    final floorIdx = (settings['pathway'] as num?)?.toInt() ?? 0;
    if (floorIdx < _floorMaterials.length) {
      parts.add('Flooring is ${_floorMaterials[floorIdx]}.');
    }

    // ── Wall finish ──────────────────────────────────────────────────────────
    final wallIdx = (settings['wallFinish'] as num?)?.toInt() ?? 0;
    if (wallIdx < _wallFinishes.length) {
      parts.add('Walls feature ${_wallFinishes[wallIdx]} finish.');
    }

    // ── Ceiling type ─────────────────────────────────────────────────────────
    final ceilIdx = (settings['ceilingType'] as num?)?.toInt() ?? 0;
    if (ceilIdx < _ceilingTypes.length) {
      parts.add('Ceiling is a ${_ceilingTypes[ceilIdx]}.');
    }

    // ── Lighting fixture ─────────────────────────────────────────────────────
    final lightingIdx = (settings['lighting'] as num?)?.toInt() ?? 0;
    if (lightingIdx < _lightingStyles.length) {
      parts.add('Primary lighting uses ${_lightingStyles[lightingIdx]}.');
    }

    // ── Amenity type ─────────────────────────────────────────────────────────
    final amenityIdx = (settings['waterFeature'] as num?)?.toInt() ?? -1;
    if (amenityIdx >= 0 && amenityIdx < _amenityTypes.length) {
      parts.add('Include a ${_amenityTypes[amenityIdx]} as a prominent feature.');
    }

    // ── Active features ──────────────────────────────────────────────────────
    final features = settings['activeFeatures'];
    if (features is List && features.isNotEmpty) {
      final cleaned = features
          .map((f) => f.toString().replaceAll(RegExp(r'[^\w\s&/]'), '').trim())
          .where((f) => f.isNotEmpty)
          .join(', ');
      if (cleaned.isNotEmpty) {
        parts.add('Include these elements in the design: $cleaned.');
      }
    }

    // ── Quality suffix ───────────────────────────────────────────────────────
    parts.add(
      'Photorealistic interior design render, professional architectural photography, '
      'consistent lighting and realistic shadows, high resolution 8K quality, '
      'maintaining the exact same room proportions, walls, and structural elements.',
    );

    return parts.join(' ');
  }
}

/// Thin wrapper that loads image bytes from a file path and calls the API.
class MusicStudioGenerationService {
  MusicStudioGenerationService()
      : _api = ReplicateMusicStudioAIService(
          filter: SafePromptFilter(mode: 'strict'),
        );

  final ReplicateMusicStudioAIService _api;

  Future<String?> generate({
    required String imagePath,
    required String styleName,
    required Map<String, dynamic> settings,
    String? manualPrompt,
    GenerationConfig config = const GenerationConfig(),
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    final prompt = manualPrompt ??
        MusicStudioPromptBuilder.build(
          styleName: styleName,
          settings: settings,
        );
    debugPrint('[MusicStudioGeneration] Prompt: $prompt');

    return _api.generateMultiBytes(
      images: [bytes],
      prompt: prompt,
      config: config,
    );
  }

  void dispose() => _api.dispose();
}

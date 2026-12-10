import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';

/// Karşılaştırılan motorlar.
List<JourneyEngine> journeyEngines(Map<String, Exercise> ex) => [V1JourneyEngine(ex), V2JourneyEngine(ex)];

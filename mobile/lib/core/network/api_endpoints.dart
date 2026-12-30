/// Contratos base de endpoints REST (ativados somente quando backend próprio for aprovado).
class ApiEndpoints {
  const ApiEndpoints({
    required this.apiBaseUrl,
  });

  final String apiBaseUrl;

  String get health => '$apiBaseUrl/health';
  String get placesSearch => '$apiBaseUrl/places/search';
  String get computeRoutes => '$apiBaseUrl/routes/compute';
}

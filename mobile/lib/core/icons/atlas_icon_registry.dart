/// Espelho arquitetural da Biblioteca Oficial de Ícones Atlas para Flutter/Android.
///
/// Mantém paridade de IDs, categorias, cores claro/escuro, molduras inspiradas
/// em HUDs de jogos e mapeamento de tipos oficiais do Google Places API (Table A)
/// sem alterar localização, Riverpod ou o `google_navigation_flutter`.
library;

enum AtlasIconCategoryId {
  food('A', 'Alimentação', 0xFFC2410C, 0xFFFB923C, AtlasIconFrame.circle),
  health('B', 'Saúde', 0xFFBE123C, 0xFFFB7185, AtlasIconFrame.shield),
  residential('C', 'Residências e hospedagem', 0xFF4F46E5, 0xFFA5B4FC, AtlasIconFrame.rounded),
  transport('D', 'Transporte e mobilidade', 0xFF0369A1, 0xFF38BDF8, AtlasIconFrame.chamfer),
  shopping('E', 'Comércio', 0xFF0F766E, 0xFF2DD4BF, AtlasIconFrame.rounded),
  leisure('F', 'Lazer e entretenimento', 0xFF7E22CE, 0xFFC084FC, AtlasIconFrame.hex),
  nature('G', 'Natureza e exploração', 0xFF15803D, 0xFF4ADE80, AtlasIconFrame.diamond),
  publicServices('H', 'Serviços públicos e segurança', 0xFF1E3A8A, 0xFF60A5FA, AtlasIconFrame.shield),
  education('I', 'Educação', 0xFF4338CA, 0xFF818CF8, AtlasIconFrame.shield),
  finance('J', 'Finanças', 0xFFA16207, 0xFFFBBF24, AtlasIconFrame.chamfer),
  tourism('K', 'Turismo e pontos de interesse', 0xFFB45309, 0xFFF59E0B, AtlasIconFrame.diamond),
  navigation('L', 'Navegação e alertas', 0xFF0284C7, 0xFF38BDF8, AtlasIconFrame.hex),
  system('M', 'Sistema e fallback', 0xFF475569, 0xFF94A3B8, AtlasIconFrame.circle);

  const AtlasIconCategoryId(
    this.code,
    this.label,
    this.lightColorHex,
    this.darkColorHex,
    this.frameArchetype,
  );

  final String code;
  final String label;
  final int lightColorHex;
  final int darkColorHex;
  final AtlasIconFrame frameArchetype;
}

enum AtlasIconFrame {
  circle,
  diamond,
  shield,
  hex,
  chamfer,
  rounded,
}

enum AtlasIconVariant {
  primary,
  minimal,
  filled,
  outline,
  mapMarker,
  list,
  selected,
  disabled,
}

enum AtlasIconSize {
  xs(16),
  s(20),
  m(24),
  l(32),
  xl(48);

  const AtlasIconSize(this.logicalPx);
  final double logicalPx;
}

class AtlasIconResolution {
  const AtlasIconResolution({
    required this.iconId,
    required this.category,
    required this.matchedBy,
    this.matchedType,
    this.googleIconMaskBaseUri,
    this.googleIconBackgroundColor,
  });

  final String iconId;
  final AtlasIconCategoryId category;
  final String matchedBy;
  final String? matchedType;
  final String? googleIconMaskBaseUri;
  final String? googleIconBackgroundColor;
}

/// Contrato de mapeamento O(1) de Google Places Types para IDs internos da Skin Padrão Atlas.
class AtlasIconPlaceMapper {
  AtlasIconPlaceMapper._();

  static const String fallbackIconId = 'system.pin_generic';

  static const Map<String, (String, AtlasIconCategoryId)> _placeTypeIndex = {
    // A. Alimentação
    'restaurant': ('food.restaurant', AtlasIconCategoryId.food),
    'fast_food_restaurant': ('food.fast_food', AtlasIconCategoryId.food),
    'sandwich_shop': ('food.snack_bar', AtlasIconCategoryId.food),
    'meal_takeaway': ('food.snack_bar', AtlasIconCategoryId.food),
    'cafe': ('food.cafe', AtlasIconCategoryId.food),
    'coffee_shop': ('food.cafe', AtlasIconCategoryId.food),
    'bakery': ('food.bakery', AtlasIconCategoryId.food),
    'pizza_restaurant': ('food.pizzeria', AtlasIconCategoryId.food),
    'hamburger_restaurant': ('food.burger', AtlasIconCategoryId.food),
    'steak_house': ('food.steakhouse', AtlasIconCategoryId.food),
    'japanese_restaurant': ('food.japanese', AtlasIconCategoryId.food),
    'sushi_restaurant': ('food.japanese', AtlasIconCategoryId.food),
    'ramen_restaurant': ('food.japanese', AtlasIconCategoryId.food),
    'bar': ('food.bar', AtlasIconCategoryId.food),
    'pub': ('food.bar', AtlasIconCategoryId.food),
    'brewery': ('food.brewery', AtlasIconCategoryId.food),
    'ice_cream_shop': ('food.ice_cream', AtlasIconCategoryId.food),
    'dessert_shop': ('food.dessert', AtlasIconCategoryId.food),
    'pastry_shop': ('food.pastry', AtlasIconCategoryId.food),
    'food_court': ('food.food_court', AtlasIconCategoryId.food),
    'food_truck': ('food.food_truck', AtlasIconCategoryId.food),
    'farmers_market': ('food.market', AtlasIconCategoryId.food),
    // B. Saúde
    'hospital': ('health.hospital', AtlasIconCategoryId.health),
    'medical_clinic': ('health.clinic', AtlasIconCategoryId.health),
    'pharmacy': ('health.pharmacy', AtlasIconCategoryId.health),
    'drugstore': ('health.pharmacy', AtlasIconCategoryId.health),
    'emergency_room': ('health.emergency', AtlasIconCategoryId.health),
    'medical_lab': ('health.lab', AtlasIconCategoryId.health),
    'dentist': ('health.dentist', AtlasIconCategoryId.health),
    'optician': ('health.optician', AtlasIconCategoryId.health),
    'veterinary_care': ('health.veterinary', AtlasIconCategoryId.health),
    'physiotherapist': ('health.physiotherapy', AtlasIconCategoryId.health),
    'doctor': ('health.medical_office', AtlasIconCategoryId.health),
    // C. Residências e hospedagem
    'single_family_residence': ('residential.house', AtlasIconCategoryId.residential),
    'apartment_building': ('residential.apartment', AtlasIconCategoryId.residential),
    'condominium_complex': ('residential.condo', AtlasIconCategoryId.residential),
    'hotel': ('residential.hotel', AtlasIconCategoryId.residential),
    'bed_and_breakfast': ('residential.inn', AtlasIconCategoryId.residential),
    'hostel': ('residential.hostel', AtlasIconCategoryId.residential),
    'motel': ('residential.motel', AtlasIconCategoryId.residential),
    'vacation_rental': ('residential.vacation_rental', AtlasIconCategoryId.residential),
    'campground': ('residential.camping', AtlasIconCategoryId.residential),
    // D. Transporte e mobilidade
    'gas_station': ('transport.gas_station', AtlasIconCategoryId.transport),
    'electric_vehicle_charging_station': ('transport.ev_charging', AtlasIconCategoryId.transport),
    'parking': ('transport.parking', AtlasIconCategoryId.transport),
    'airport': ('transport.airport', AtlasIconCategoryId.transport),
    'heliport': ('transport.helipad', AtlasIconCategoryId.transport),
    'bus_stop': ('transport.bus_stop', AtlasIconCategoryId.transport),
    'bus_station': ('transport.bus_station', AtlasIconCategoryId.transport),
    'subway_station': ('transport.subway', AtlasIconCategoryId.transport),
    'train_station': ('transport.train', AtlasIconCategoryId.transport),
    'ferry_terminal': ('transport.port', AtlasIconCategoryId.transport),
    'car_rental': ('transport.car_rental', AtlasIconCategoryId.transport),
    'car_wash': ('transport.car_wash', AtlasIconCategoryId.transport),
    'car_repair': ('transport.auto_repair', AtlasIconCategoryId.transport),
    'tire_shop': ('transport.tire_shop', AtlasIconCategoryId.transport),
    'bicycle_store': ('transport.bike_rental', AtlasIconCategoryId.transport),
    'taxi_stand': ('transport.taxi', AtlasIconCategoryId.transport),
    'toll_booth': ('transport.toll', AtlasIconCategoryId.transport),
    // E. Comércio
    'shopping_mall': ('shopping.mall', AtlasIconCategoryId.shopping),
    'supermarket': ('shopping.supermarket', AtlasIconCategoryId.shopping),
    'grocery_store': ('shopping.supermarket', AtlasIconCategoryId.shopping),
    'convenience_store': ('shopping.convenience', AtlasIconCategoryId.shopping),
    'store': ('shopping.store', AtlasIconCategoryId.shopping),
    'clothing_store': ('shopping.clothing', AtlasIconCategoryId.shopping),
    'electronics_store': ('shopping.electronics', AtlasIconCategoryId.shopping),
    'furniture_store': ('shopping.furniture', AtlasIconCategoryId.shopping),
    'hardware_store': ('shopping.hardware', AtlasIconCategoryId.shopping),
    'book_store': ('shopping.bookstore', AtlasIconCategoryId.shopping),
    'pet_store': ('shopping.pet_shop', AtlasIconCategoryId.shopping),
    'florist': ('shopping.florist', AtlasIconCategoryId.shopping),
    'liquor_store': ('shopping.liquor_store', AtlasIconCategoryId.shopping),
    'jewelry_store': ('shopping.jewelry', AtlasIconCategoryId.shopping),
    'laundry': ('shopping.laundry', AtlasIconCategoryId.shopping),
    'barber_shop': ('shopping.salon', AtlasIconCategoryId.shopping),
    // F. Lazer e entretenimento
    'movie_theater': ('leisure.cinema', AtlasIconCategoryId.leisure),
    'performing_arts_theater': ('leisure.theater', AtlasIconCategoryId.leisure),
    'concert_hall': ('leisure.concert', AtlasIconCategoryId.leisure),
    'night_club': ('leisure.nightclub', AtlasIconCategoryId.leisure),
    'park': ('leisure.park', AtlasIconCategoryId.leisure),
    'plaza': ('leisure.square', AtlasIconCategoryId.leisure),
    'sports_complex': ('leisure.sports_court', AtlasIconCategoryId.leisure),
    'stadium': ('leisure.stadium', AtlasIconCategoryId.leisure),
    'gym': ('leisure.gym', AtlasIconCategoryId.leisure),
    'swimming_pool': ('leisure.pool', AtlasIconCategoryId.leisure),
    'bowling_alley': ('leisure.bowling', AtlasIconCategoryId.leisure),
    'video_arcade': ('leisure.arcade', AtlasIconCategoryId.leisure),
    'go_kart_track': ('leisure.kart', AtlasIconCategoryId.leisure),
    'amusement_park': ('leisure.amusement_park', AtlasIconCategoryId.leisure),
    'zoo': ('leisure.zoo', AtlasIconCategoryId.leisure),
    'aquarium': ('leisure.aquarium', AtlasIconCategoryId.leisure),
    'museum': ('leisure.museum', AtlasIconCategoryId.leisure),
    'art_gallery': ('leisure.art_gallery', AtlasIconCategoryId.leisure),
    // G. Natureza e exploração
    'forest': ('nature.forest', AtlasIconCategoryId.nature),
    'hiking_area': ('nature.trail', AtlasIconCategoryId.nature),
    'mountain_peak': ('nature.mountain', AtlasIconCategoryId.nature),
    'observation_deck': ('nature.viewpoint', AtlasIconCategoryId.nature),
    'beach': ('nature.beach', AtlasIconCategoryId.nature),
    'river': ('nature.river', AtlasIconCategoryId.nature),
    'lake': ('nature.lake', AtlasIconCategoryId.nature),
    'waterfall': ('nature.waterfall', AtlasIconCategoryId.nature),
    'cave': ('nature.cave', AtlasIconCategoryId.nature),
    'nature_preserve': ('nature.reserve', AtlasIconCategoryId.nature),
    // H. Serviços públicos e segurança
    'police': ('public.police', AtlasIconCategoryId.publicServices),
    'fire_station': ('public.fire_station', AtlasIconCategoryId.publicServices),
    'city_hall': ('public.city_hall', AtlasIconCategoryId.publicServices),
    'courthouse': ('public.courthouse', AtlasIconCategoryId.publicServices),
    'post_office': ('public.post_office', AtlasIconCategoryId.publicServices),
    'notary_public': ('public.notary', AtlasIconCategoryId.publicServices),
    'embassy': ('public.embassy', AtlasIconCategoryId.publicServices),
    'library': ('public.library', AtlasIconCategoryId.publicServices),
    'church': ('public.church', AtlasIconCategoryId.publicServices),
    'place_of_worship': ('public.temple', AtlasIconCategoryId.publicServices),
    'cemetery': ('public.cemetery', AtlasIconCategoryId.publicServices),
    // I. Educação
    'school': ('education.school', AtlasIconCategoryId.education),
    'preschool': ('education.daycare', AtlasIconCategoryId.education),
    'university': ('education.university', AtlasIconCategoryId.education),
    'vocational_school': ('education.technical', AtlasIconCategoryId.education),
    'language_school': ('education.language', AtlasIconCategoryId.education),
    'research_institute': ('education.research', AtlasIconCategoryId.education),
    // J. Finanças
    'bank': ('finance.bank', AtlasIconCategoryId.finance),
    'atm': ('finance.atm', AtlasIconCategoryId.finance),
    'lottery_retailer': ('finance.lottery', AtlasIconCategoryId.finance),
    'currency_exchange': ('finance.exchange', AtlasIconCategoryId.finance),
    // K. Turismo e pontos de interesse
    'tourist_attraction': ('tourism.attraction', AtlasIconCategoryId.tourism),
    'monument': ('tourism.monument', AtlasIconCategoryId.tourism),
    'historical_landmark': ('tourism.historic', AtlasIconCategoryId.tourism),
    'visitor_center': ('tourism.info', AtlasIconCategoryId.tourism),
    'landmark': ('tourism.landmark', AtlasIconCategoryId.tourism),
    'scenic_lookout': ('tourism.scenic', AtlasIconCategoryId.tourism),
    'convention_center': ('tourism.fair', AtlasIconCategoryId.tourism),
    'tourist_shop': ('tourism.souvenirs', AtlasIconCategoryId.tourism),
  };

  static AtlasIconResolution resolve({
    String? primaryType,
    List<String> types = const [],
    String? iconMaskBaseUri,
    String? iconBackgroundColor,
  }) {
    final normalizedPrimary = primaryType?.trim().toLowerCase();
    if (normalizedPrimary != null && _placeTypeIndex.containsKey(normalizedPrimary)) {
      final entry = _placeTypeIndex[normalizedPrimary]!;
      return AtlasIconResolution(
        iconId: entry.$1,
        category: entry.$2,
        matchedBy: 'primaryType',
        matchedType: normalizedPrimary,
        googleIconMaskBaseUri: iconMaskBaseUri,
        googleIconBackgroundColor: iconBackgroundColor,
      );
    }

    for (final raw in types) {
      final key = raw.trim().toLowerCase();
      if (_placeTypeIndex.containsKey(key)) {
        final entry = _placeTypeIndex[key]!;
        return AtlasIconResolution(
          iconId: entry.$1,
          category: entry.$2,
          matchedBy: 'types',
          matchedType: key,
          googleIconMaskBaseUri: iconMaskBaseUri,
          googleIconBackgroundColor: iconBackgroundColor,
        );
      }
    }

    return AtlasIconResolution(
      iconId: fallbackIconId,
      category: AtlasIconCategoryId.system,
      matchedBy: iconMaskBaseUri != null ? 'googleMaskFallback' : 'genericFallback',
      matchedType: normalizedPrimary ?? (types.isNotEmpty ? types.first : null),
      googleIconMaskBaseUri: iconMaskBaseUri,
      googleIconBackgroundColor: iconBackgroundColor,
    );
  }
}

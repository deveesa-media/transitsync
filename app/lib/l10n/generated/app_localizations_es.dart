// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get mapStationPromptTitle => 'Tu estación cercana';

  @override
  String get mapStationPromptSubtitle => 'Toca para elegir una estación';

  @override
  String get crowdRatingLegend => 'Valoraciones de estaciones';

  @override
  String get crowdGood => 'Buena valoración';

  @override
  String get crowdModerate => 'Valoración regular';

  @override
  String get crowdBad => 'Mala valoración';

  @override
  String crowdStationAlert(String station) {
    return 'Aviso: esta estación tiene una mala valoración: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Estación cercana mejor valorada: $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation => 'Esta es la mejor estación disponible.';

  @override
  String get transportCompareTitle => 'Comparar transporte';

  @override
  String get transportTrain => 'Tren';

  @override
  String get transportMicrobus => 'Microbús';

  @override
  String get transportBus => 'Autobús';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'Tarifa verificada: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'Precio no disponible';

  @override
  String transportCompareDeparture(String time) {
    return 'Salida: $time';
  }

  @override
  String get transportCompareNoSchedule => 'No hay horario verificado';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[AI] Recomendación: $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'Tarifa verificada más baja con horario verificado';

  @override
  String get stationBusName => 'Parada de autobús';

  @override
  String get stationTramName => 'Parada de tranvía';

  @override
  String get stationMetroName => 'Estación de metro';

  @override
  String get optionTileMissingTitle => 'Falta el título';

  @override
  String get homeFromPrompt => '¿Desde dónde?';

  @override
  String get homeToPrompt => '¿Hacia dónde?';

  @override
  String get homeLinesTitle => 'Tus líneas';

  @override
  String get homeNearestTitle => 'Estación más cercana';

  @override
  String get homeLineSharaElKheimaToElAteeb => 'Shara El Kheima - El Ateeb';

  @override
  String get homeLineDahlauToNewMarket => 'Dahlau - Mercado nuevo';

  @override
  String homeLineStationCount(String count) {
    return '$count estaciones';
  }

  @override
  String get homeStationMaghagheh => 'Maghagheh';

  @override
  String get homeStationIshninHalt => 'Ishnin Halt';

  @override
  String get homeStationAbaAlWaqf => 'Aba al Waqf';

  @override
  String get homeStationAlFant => 'Al Fant';

  @override
  String get homeStationBeniMazar => 'Beni Mazar';

  @override
  String get meetingPointPrompt => 'Elige un punto de encuentro';

  @override
  String get homeStationMinya => 'Minya';

  @override
  String get homeOperationalPressureTitle => 'Nivel de presión operativa';

  @override
  String get homePressureLoadFailed =>
      'La información de presión no está disponible ahora.';

  @override
  String get homePressureLoading => 'Cargando información de presión…';

  @override
  String get homePressureLow => 'Presión baja';

  @override
  String get homePressureMedium => 'Presión media';

  @override
  String get homePressureHigh => 'Presión alta';

  @override
  String get homePressureUnknown => 'Desconocida';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'Viajes programados por hora: $count';
  }

  @override
  String get homePressureDisclaimer =>
      'Estimación basada en horarios, no una medición directa de la afluencia de pasajeros.';

  @override
  String get homeNoLinesAvailable => 'No hay líneas de transporte disponibles.';

  @override
  String get settingsMyPlaces => 'Mis lugares';

  @override
  String settingsPlacesCount(int count) {
    return '$count lugares';
  }

  @override
  String get mapRegionEgypt => 'Egipto';

  @override
  String get mapFilterMetro => 'Metro';

  @override
  String get mapFilterTrain => 'Tren';

  @override
  String get mapFilterMonorail => 'Monorraíl';

  @override
  String get mapFilterElectricTrain => 'Tren eléctrico';

  @override
  String get mapFilterBrt => 'BRT';

  @override
  String get greaterCairo => 'Gran Cairo';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count estaciones disponibles — pronto habrá más.';
  }

  @override
  String get mapFilterTram => 'Tranvía';

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'No hay estaciones de $mode en $city.';
  }

  @override
  String get mapLegend => 'Leyenda del mapa';

  @override
  String get mapZoomIn => 'Acercar';

  @override
  String get mapZoomOut => 'Alejar';

  @override
  String get mapFullscreen => 'Pantalla completa';

  @override
  String get mapExitFullscreen => 'Salir de pantalla completa';

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'Cargando…';

  @override
  String get errorTitle => 'Algo salió mal';

  @override
  String get errorBody => 'Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get tripsServerUnavailable =>
      'El servicio de viajes no responde. Inténtalo de nuevo.';

  @override
  String get tripsApiError =>
      'El servicio de viajes devolvió un error. Inténtalo de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get homeGreeting => '¿A dónde vas hoy?';

  @override
  String get navigationHome => 'Inicio';

  @override
  String get navigationMap => 'Mapa';

  @override
  String get navigationPlanTrip => 'Planificar';

  @override
  String get navigationProfile => 'Perfil';

  @override
  String get moreTitle => 'Más';

  @override
  String get mapTilesOfflineCache =>
      'Sin conexión: las teselas guardadas aparecerán cuando estén disponibles.';

  @override
  String get mapAutoCacheDescription =>
      'El mapa se guarda automáticamente mientras lo recorres y estará disponible sin conexión en las zonas que ya hayas visitado.';

  @override
  String get mapAutoCacheEnabled =>
      'El guardado automático del mapa está activado.';

  @override
  String get mapAutoCacheUnavailable =>
      'El guardado automático sin conexión no está disponible en esta plataforma.';

  @override
  String get mapClearSaved => 'Borrar el mapa guardado';

  @override
  String get mapCacheCleared => 'Se borraron las teselas guardadas.';

  @override
  String get mapCacheClearFailed =>
      'No se pudieron borrar las teselas guardadas.';

  @override
  String get mapDownloadArea => 'Descargar mapa de la zona';

  @override
  String get mapDownloadMinya =>
      'Descargar el mapa de Minya para usarlo sin conexión';

  @override
  String get mapOfflineMapStatusTitle => 'Estado del mapa sin conexión';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Mapa sin conexión: $tiles teselas guardadas · $megabytes MB';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Estimación: $tiles teselas, unos $megabytes MB (20 KB por tesela).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent% · $tiles teselas intentadas';
  }

  @override
  String get mapDownloadCancel => 'Cancelar';

  @override
  String get mapDownloadProviderUnavailable =>
      'Descargas no disponibles. Configura un proveedor que permita almacenar y descargar; no se pueden descargar masivamente las teselas públicas de OSM.';

  @override
  String get mapDownloadFailed =>
      'No se pudo descargar el mapa. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get mapDownloadCompleted =>
      'El mapa de la zona está listo para usarse sin conexión.';

  @override
  String get whereTo => 'Planificar un viaje';

  @override
  String get settings => 'Ajustes';

  @override
  String get fromLabel => 'Desde';

  @override
  String get toLabel => 'Hasta';

  @override
  String get leaveAt => '¿Cuándo sales?';

  @override
  String get leaveNow => 'Ahora';

  @override
  String get chooseTime => 'Elegir una hora';

  @override
  String get chooseStation => 'Elegir un lugar';

  @override
  String get chooseBothPlaces => 'Elige dónde empiezas y a dónde vas.';

  @override
  String get searchTrips => 'Buscar viajes';

  @override
  String get swapPlaces => 'Invertir';

  @override
  String get resultsTitle => 'Tus viajes';

  @override
  String get fastestTag => 'Más rápido';

  @override
  String get noTrips => 'No encontramos viajes. Prueba otra hora.';

  @override
  String get minUnit => 'min';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String waitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Esperas $minutes minutos',
      one: 'Esperas 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios',
      one: '1 cambio',
      zero: 'Sin cambios',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'Sale a las $time';
  }

  @override
  String arriveAt(String time) {
    return 'Llegas a las $time';
  }

  @override
  String get statusLive => 'En vivo';

  @override
  String get statusScheduled => 'Según el horario';

  @override
  String get sourceLive => 'en vivo';

  @override
  String get sourcePredicted => 'estimado';

  @override
  String get crowdLow => 'Hay mucho espacio';

  @override
  String get crowdMedium => 'Algunos de pie';

  @override
  String get crowdHigh => 'Muy lleno';

  @override
  String get tripTitle => 'Tu viaje';

  @override
  String stepNumber(int n) {
    return 'Paso $n';
  }

  @override
  String get modeMetro => 'Metro';

  @override
  String get modeBus => 'Autobús';

  @override
  String get modeMicrobus => 'Microbús';

  @override
  String get modeWalk => 'Caminar';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'Toma el $mode $line de $origin a $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'Camina hasta $destination';
  }

  @override
  String get rateTitle => '¿Cómo fue el viaje?';

  @override
  String get rateThanks => '¡Gracias! Esto ayuda a otros pasajeros.';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeLight => 'Día';

  @override
  String get themeDark => 'Noche';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma del dispositivo';

  @override
  String get largeText => 'Texto grande';

  @override
  String get largeTextHint => 'Agranda el texto en todas partes';

  @override
  String get adminTitle => 'Administración de TransitSync';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get fieldRequired => 'Este campo es obligatorio';

  @override
  String get demoLoginNote =>
      'El acceso de administración no está disponible porque la autenticación no está conectada.';

  @override
  String get navOverview => 'Resumen';

  @override
  String get navDemand => 'Demanda';

  @override
  String get navLines => 'Líneas';

  @override
  String get navFleet => 'Flota';

  @override
  String get navPerformance => 'Resultados';

  @override
  String get kpiPassengers => 'Pasajeros hoy';

  @override
  String get kpiAvgWait => 'Espera media';

  @override
  String get kpiBusyLines => 'Líneas llenas';

  @override
  String get kpiFleetUse => 'Uso de la flota';

  @override
  String get busiestLines => 'Líneas más llenas ahora';

  @override
  String get demandTitle => 'Pasajeros esperados por hora';

  @override
  String get legendPredicted => 'Previsión';

  @override
  String get legendActual => 'Hasta ahora hoy';

  @override
  String peakHourLabel(String time) {
    return 'Hora punta: $time';
  }

  @override
  String loadPercent(int percent) {
    return 'Lleno al $percent %';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehículos',
      one: '1 vehículo',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Funciona con normalidad';

  @override
  String get healthDelayed => 'Retrasos';

  @override
  String get fleetTitle => 'Vehículos por línea';

  @override
  String get fleetNow => 'Ahora';

  @override
  String get fleetSuggested => 'Sugerencia de TransitSync';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehículos',
      one: '1 vehículo',
    );
    return 'TransitSync sugiere mover $_temp0 entre líneas.';
  }

  @override
  String get perfTitle => 'TransitSync frente al método tradicional';

  @override
  String get perfTraditional => 'Tradicional';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Espera media (min)';

  @override
  String get metricUtilization => 'Uso de vehículos (%)';

  @override
  String get metricCrowded => 'Horas de líneas llenas';

  @override
  String improvedBy(int percent) {
    return '$percent % mejor';
  }

  @override
  String get modeTrain => 'Tren';

  @override
  String get chooseGovernorate => 'Elegir una gobernación';

  @override
  String get searchHint => 'Buscar';

  @override
  String get stationSearchHint => 'Buscar una estación';

  @override
  String get chooseCityHint => 'Elegir una ciudad';

  @override
  String placesIn(String governorate) {
    return 'Lugares en $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'Aún no hay datos de transporte para esta gobernación.';

  @override
  String get noData => 'Sin datos';

  @override
  String get exploreMap => 'Explorar el mapa';

  @override
  String get mapTitle => 'Mapa de transporte';

  @override
  String get mapRegion => 'Ciudad';

  @override
  String get mapModes => 'Tipos de transporte';

  @override
  String mapStationCount(int count) {
    return '$count estaciones';
  }

  @override
  String get mapLimitedCoverage => 'Datos limitados';

  @override
  String mapLineCount(int count) {
    return '$count líneas cartografiadas';
  }

  @override
  String get mapNoStations =>
      'No hay estaciones de estos tipos de transporte disponibles en esta zona.';

  @override
  String get stationEnglishOnly => 'Nombre solo en inglés';

  @override
  String get stationWithoutName => 'Estación sin nombre';

  @override
  String get mapNoLineRoutes =>
      'No hay rutas de líneas disponibles para esta ciudad.';

  @override
  String get mapTilesError =>
      'No se pudieron cargar los mosaicos; las estaciones y líneas siguen visibles.';

  @override
  String get mapMeetingPointFirstPrompt => 'Elige el primer punto en el mapa.';

  @override
  String get mapMeetingPointSecondPrompt =>
      'Elige el segundo punto en el mapa.';

  @override
  String get mapMeetingPointError =>
      'No se pudo encontrar una estación de encuentro.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'Distancia desde el primer punto: $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'Distancia desde el segundo punto: $distance';
  }

  @override
  String mapDistanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String mapDistanceMeters(int distance) {
    return '$distance m';
  }

  @override
  String get mapStartTrip => 'Iniciar viaje';

  @override
  String get mapMeetingPointButton => 'Quedar en una estación';

  @override
  String get mapOfflineNotice =>
      'Modo sin conexión: las estaciones están disponibles.';

  @override
  String get mapOfflineRoadNotice =>
      'Modo sin conexión: las estaciones están disponibles; el mapa de calles puede no estarlo.';

  @override
  String get mapReload => 'Recargar mapa';

  @override
  String get mapUnavailable =>
      'Los mapas no están disponibles en este dispositivo.';

  @override
  String get mapLoadFailure =>
      'No se pudo cargar el mapa. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get mapPickerSearchHint => 'Busca un lugar o una estación...';

  @override
  String get mapPickerSearchFailure => 'No se pudo buscar la dirección.';

  @override
  String get mapPickerResolvingAddress => 'Buscando la dirección...';

  @override
  String get mapPickerConfirm => 'Confirmar lugar';

  @override
  String get editPlace => 'Editar lugar';

  @override
  String get placeNameExample =>
      'Por ejemplo: gimnasio, casa de la abuela, clase';

  @override
  String get placeOnMap => 'Ubicación en el mapa';

  @override
  String get placeChooseOnMap => 'Toca para elegir una ubicación';

  @override
  String get placeNameRequired => 'Escribe el nombre del lugar.';

  @override
  String placeNameLength(int min, int max) {
    return 'El nombre debe tener entre $min y $max caracteres.';
  }

  @override
  String get placeSelectOnMap => 'Elige primero el lugar en el mapa.';

  @override
  String get placeOutsideEgypt => 'Elige una ubicación dentro de Egipto.';

  @override
  String get placeNotFound => 'No se encontró el lugar.';

  @override
  String placeSaved(String name) {
    return 'Se guardó $name.';
  }

  @override
  String get placeDeleteTitle => '¿Eliminar lugar?';

  @override
  String placeDeleteConfirmation(String name) {
    return '¿Seguro que quieres eliminar $name?';
  }

  @override
  String get placesFixedTitle => 'Lugares fijos';

  @override
  String get emptyCustomPlacesTitle => 'Aún no tienes lugares personalizados';

  @override
  String get emptyCustomPlacesHint => 'Añade tu gimnasio, clase u otro lugar.';

  @override
  String savedPlacesLimit(int count) {
    return 'Puedes guardar hasta $count lugares personalizados.';
  }

  @override
  String get nearbyLocationRequired =>
      'Activa la ubicación para encontrar estaciones cercanas.';

  @override
  String get nearbyDistanceUnavailable =>
      'La distancia no está disponible hasta activar la ubicación.';

  @override
  String preferencesLoadError(String error) {
    return 'No se pudieron cargar los ajustes: $error';
  }

  @override
  String get mapOsmAttribution =>
      'Datos aportados por la comunidad de OpenStreetMap · © colaboradores de OpenStreetMap; no oficiales';

  @override
  String get mapSourceOfficial => 'Fuente oficial';

  @override
  String get mapSourceOpenData => 'Datos abiertos';

  @override
  String get mapSourceOsm => 'OpenStreetMap · comunidad';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'Aún no hay horarios verificados, por lo que no se pueden mostrar resultados de viaje.';

  @override
  String get modeTram => 'Tranvía';

  @override
  String get modeFerry => 'Ferri';

  @override
  String get onboardingTitle => 'Configurar TransitSync';

  @override
  String get onboardingIntro =>
      'Elige opciones para facilitar tus viajes. Podrás cambiarlas después en Ajustes.';

  @override
  String get onboardingLanguageTitle => 'Elige el idioma';

  @override
  String get onboardingTextSizeTitle => 'Elige el tamaño del texto';

  @override
  String get textSizeHint =>
      'Previsualiza el texto mientras cambias su tamaño.';

  @override
  String get textPreview =>
      'Una configuración adecuada hace tu viaje más claro.';

  @override
  String get textSizeSmall => 'Pequeño';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeVeryLarge => 'Muy grande';

  @override
  String get onboardingThemeTitle => 'Elige la apariencia';

  @override
  String get themePreviewHint =>
      'Previsualiza la aplicación o sigue la apariencia del dispositivo.';

  @override
  String get onboardingWalkingTitle => '¿Cómo prefieres caminar?';

  @override
  String get walkingTimeHint =>
      'Estas opciones estiman el tiempo a pie hasta una estación; la distancia es aproximada.';

  @override
  String get walkingSpeedTitle => 'Ritmo al caminar';

  @override
  String get paceSlow => 'Tranquilo';

  @override
  String get paceNormal => 'Normal';

  @override
  String get paceFast => 'Rápido';

  @override
  String get maxWalkingDistanceTitle =>
      'Máxima distancia a pie hasta una estación';

  @override
  String walkDistance(int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      meters,
      locale: localeName,
      other: '$meters m',
    );
    return '$_temp0';
  }

  @override
  String get onboardingPlacesTitle => 'Guarda lugares útiles';

  @override
  String get onboardingPlacesHint =>
      'Opcional: elige casa o trabajo de la lista actual de estaciones.';

  @override
  String get homePlace => 'Casa';

  @override
  String get workPlace => 'Trabajo';

  @override
  String get onboardingLocationTitle => 'Usa tu ubicación';

  @override
  String get locationRationale =>
      'La ubicación ayuda a encontrar estaciones cercanas y seguir el trayecto a pie. Permanece en este dispositivo.';

  @override
  String get requestLocation => 'Permitir ubicación';

  @override
  String get locationGranted => 'El permiso de ubicación está listo.';

  @override
  String get locationDenied =>
      'Ubicación no disponible o permiso denegado. Puedes elegir una estación manualmente.';

  @override
  String get chooseManually => 'La elegiré manualmente';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingFinish => 'Terminar';

  @override
  String get settingsFontSize => 'Tamaño del texto';

  @override
  String get settingsWalking => 'Preferencias para caminar';

  @override
  String get resetOnboarding => 'Repetir configuración';

  @override
  String get debugResetOnboardingShowLogs =>
      'Restablecer configuración + mostrar registros';

  @override
  String get offlineBannerText =>
      'Estás sin conexión. Se usan los datos de transporte guardados.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Sin conexión - última actualización: $time';
  }

  @override
  String get offlineBannerNoUpdate =>
      'Sin conexión - no hay actualización guardada';

  @override
  String get connectionStatusUnavailable =>
      'El estado de la conexión no está disponible.';

  @override
  String get savedItemsTitle => 'Guardados';

  @override
  String get savedItemUnavailable => 'No disponible en los datos actuales';

  @override
  String get cancel => 'Cancelar';

  @override
  String get savedPlacesTitle => 'Lugares guardados';

  @override
  String get savedRoutesTitle => 'Rutas guardadas';

  @override
  String get recentTripsTitle => 'Viajes recientes';

  @override
  String get favoritesTitle => 'Estaciones y líneas favoritas';

  @override
  String get addPlace => 'Añadir un lugar';

  @override
  String get placeName => 'Nombre del lugar';

  @override
  String get emptySavedPlaces => 'Aún no hay lugares guardados.';

  @override
  String get emptySavedRoutes => 'Aún no hay rutas guardadas.';

  @override
  String get emptyRecentTrips => 'Tus búsquedas recientes aparecerán aquí.';

  @override
  String get emptyFavorites => 'Aún no hay estaciones ni líneas favoritas.';

  @override
  String get saveRoute => 'Guardar ruta';

  @override
  String get routeSaved => 'Ruta guardada para usar sin conexión.';

  @override
  String get clearRecentTrips => 'Borrar viajes recientes';

  @override
  String get deleteItem => 'Eliminar';

  @override
  String get savePlace => 'Guardar lugar';

  @override
  String get nearestStationButton => 'Estación más cercana';

  @override
  String get nearestStationsTitle => 'Estaciones cercanas';

  @override
  String get modeAll => 'Todas';

  @override
  String get locationServicesDisabled =>
      'Activa la ubicación o elige un punto en el mapa.';

  @override
  String get locationPositionUnavailable =>
      'No se pudo obtener tu ubicación. Elige un punto en el mapa.';

  @override
  String get manualLocationTitle => 'Elegir una ubicación en el mapa';

  @override
  String get manualLocationHint =>
      'Toca el mapa para fijar el punto de partida.';

  @override
  String get noNearbyStations => 'Ninguna estación coincide con este filtro.';

  @override
  String distanceEstimate(int meters) {
    return 'Aproximadamente $meters m en línea recta';
  }

  @override
  String walkingDuration(int minutes) {
    return 'Unos $minutes min a pie';
  }

  @override
  String get outsideWalkingRange =>
      'Más lejos de tu distancia preferida para caminar';

  @override
  String arrivalNotification(String station) {
    return 'Has llegado a $station.';
  }

  @override
  String get startWalking => 'Caminar hasta la estación';

  @override
  String get stopWalking => 'Detener el seguimiento a pie';

  @override
  String get startTripFromStation => 'Iniciar un viaje desde aquí';

  @override
  String get showStationOnMap => 'Ver en el mapa';

  @override
  String get stationRegionUnavailable =>
      'No se conoce la zona de la estación; elige el inicio manualmente.';

  @override
  String get mapTilesUnavailable =>
      'El mapa no está disponible sin conexión, pero se muestran estaciones y líneas.';

  @override
  String get aiModelComparisonTitle => 'Comparación WAPE de modelos';

  @override
  String get aiDashboardTitle => 'Análisis de IA';

  @override
  String get aiArrivalReportButton => 'El tren llegó';

  @override
  String get aiChatWelcome =>
      'Pregunta brevemente, por ejemplo: «Maghagha a Matay» o «estación más cercana a mí».';

  @override
  String get aiChatNeedRoute =>
      '¿Desde dónde sales y adónde quieres ir? Indica ambos lugares.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'Tomaré $place como destino. ¿Desde dónde sales?';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'Entendido, tu punto de partida es $place. ¿Adónde quieres ir?';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'Entendido, tu punto de partida es $place. Indica tu destino.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'Salida: $origin · Destino: $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'No hay datos verificados de líneas y transbordos para esta ruta.';

  @override
  String get aiChatClarifyFareOrTime =>
      '¿Te refieres a la tarifa o a la hora de llegada?';

  @override
  String get aiChatNearestLocationRequired =>
      'Para encontrar la estación realmente más cercana, activa el permiso de ubicación para que la aplicación use tu ubicación actual.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'Estación más cercana según los datos de la aplicación: $station, a unos $distance m en línea recta.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'No hay suficientes datos de estaciones para identificar la más cercana ahora.';

  @override
  String get aiChatLineStatusUnavailable =>
      'No hay datos verificados en tiempo real sobre la línea; no puedo confirmar el servicio ni recomendar una alternativa sin datos fiables.';

  @override
  String get aiArrivalReportSuccess =>
      'Gracias, se envió tu informe de llegada real.';

  @override
  String get aiArrivalReportFailure =>
      'No se pudo enviar el informe. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get aiDelayReportButton => 'Informar de un retraso';

  @override
  String get aiDelayReportTitle => 'Informar del retraso del tren';

  @override
  String get aiDelayMinutesLabel => 'Retraso en minutos';

  @override
  String get aiDelayReportSuccess =>
      'Gracias, se envió tu informe del retraso.';

  @override
  String get aiReportSubmit => 'Enviar informe';

  @override
  String aiBestModel(String model) {
    return 'Menor WAPE para este periodo: $model';
  }

  @override
  String get aiTestPeriod => 'Prueba';

  @override
  String get aiValidationPeriod => 'Validación';

  @override
  String get aiForecastCapacityTitle => 'Demanda prevista frente a capacidad';

  @override
  String get aiForecastUnavailable =>
      'No se proporcionó un archivo de previsión horaria o capacidad.';

  @override
  String aiForecastRunId(String runId) {
    return 'Ejecución: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Modelo: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Generado: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Predicciones';

  @override
  String aiForecastLine(String lineId) {
    return 'Línea: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Hora objetivo: $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'Horizonte: $hours horas';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'Pasajeros previstos: $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'Aglomeración relativa: $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'Confianza: $value';
  }

  @override
  String get aiForecastRealBadge => 'Datos reales';

  @override
  String get aiForecastDisclaimer =>
      'Los niveles de congestión son estimaciones relativas, no mediciones de ocupación real.';

  @override
  String get aiForecastCongestionLow => 'Bajo';

  @override
  String get aiForecastCongestionMedium => 'Medio';

  @override
  String get aiForecastCongestionHigh => 'Alto';

  @override
  String get aiHeatmapTitle => 'Mapa de calor horario de demanda';

  @override
  String get aiHourlyUnavailable =>
      'Aún no hay previsiones por línea y por hora.';

  @override
  String get aiRouteFilter => 'Línea';

  @override
  String get aiPeriodFilter => 'Periodo de evaluación';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'Periodo de entrenamiento: $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers pasajeros';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'Promedio por hora: $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'Máximo en una hora: $value';
  }

  @override
  String get comparisonTitle => 'Tradicional vs TransitSync';

  @override
  String get transparencyTitle => 'Transparencia de datos';

  @override
  String get sourceBreakdownTitle => 'Registros de transporte por fuente';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count registros · $percent %';
  }

  @override
  String get sourceBreakdownNote =>
      'Los porcentajes cuentan el campo source de estaciones, líneas y rutas; no representan datos de pasajeros.';

  @override
  String get sourceLicenseTitle => 'Fuentes y licencias';

  @override
  String get sourceAttribution => 'Atribución';

  @override
  String get shareTrip => 'Compartir viaje';

  @override
  String shareOrigin(String place) {
    return 'Desde: $place';
  }

  @override
  String shareDestination(String place) {
    return 'Hasta: $place';
  }

  @override
  String shareModes(String modes) {
    return 'Medios: $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'Duración: $minutes min';
  }

  @override
  String shareImportCode(String code) {
    return 'Código de importación: $code';
  }

  @override
  String get importRoute => 'Importar código de ruta';

  @override
  String get routeCodeHint => 'Pega un código de ruta de TransitSync.';

  @override
  String get invalidRouteCode =>
      'El código de ruta no es válido o no es compatible.';

  @override
  String get routeImported =>
      'Ruta importada y guardada para usar sin conexión.';

  @override
  String get routeAlreadySaved => 'Esta ruta ya está guardada.';

  @override
  String get pasteRouteCode => 'Pegar desde el portapapeles';

  @override
  String get pitchTitle => 'TransitSync en breve';

  @override
  String get pitchProblemTitle => 'El problema';

  @override
  String get pitchProblemBody =>
      'Los datos de transporte están fragmentados y el conjunto actual no incluye horarios completos.';

  @override
  String get pitchSolutionTitle => 'La solución';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Mejor línea base: $model · WAPE $wape%';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Mejor modelo evaluado: $model · WAPE $wape%';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Reducción relativa de WAPE frente a la mejor línea base: $percent%';
  }

  @override
  String get pitchNoComparison =>
      'No hay filas de prueba comparables en los archivos de resultados.';

  @override
  String get pitchViewAi => 'Ver análisis de IA';

  @override
  String get navPitch => 'Presentación';

  @override
  String get sourceUnknown => 'Fuente no disponible';

  @override
  String get navMore => 'Más';

  @override
  String get carbonTitle => 'Mi impacto ecológico';

  @override
  String get carbonStraightLineEstimate => 'Aproximado (en línea recta)';

  @override
  String get carbonEstimateDisclaimer =>
      'El ahorro usa los valores reales que introduces después del viaje.';

  @override
  String get carbonUnavailable =>
      'Introduce los datos reales del viaje para calcular su impacto.';

  @override
  String carbonSavings(String amount) {
    return 'Ahorraste $amount kg de CO2';
  }

  @override
  String carbonAdded(String amount) {
    return 'Emisiones adicionales estimadas frente a un coche privado: $amount kg CO2e';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'Aproximadamente $count años de absorción de CO2 de un árbol urbano';
  }

  @override
  String get carbonRecordTitle => 'Registrar un viaje completado';

  @override
  String get carbonRecordConfirmation =>
      'Introduce la distancia y duración reales, el billete pagado y el coste de coche o taxi para la misma distancia.';

  @override
  String get carbonRecordTrip => 'Completé este viaje';

  @override
  String get carbonActualValuesHint =>
      'Al terminar el viaje, introduce los valores reales. No se estiman los datos que falten.';

  @override
  String get carbonActualDistance => 'Distancia real recorrida (km)';

  @override
  String get carbonActualDuration => 'Duración real del viaje (minutos)';

  @override
  String get carbonTicketFare => 'Precio del billete pagado (EGP)';

  @override
  String get carbonAlternativeFareInput =>
      'Coste de coche o taxi para la misma distancia (EGP)';

  @override
  String get carbonSaveCompletedTrip => 'Guardar impacto del viaje';

  @override
  String carbonMoneySaved(String amount) {
    return 'Ahorro frente a coche o taxi: $amount EGP';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return 'Pagaste $amount EGP más que con coche o taxi';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'CO2 ahorrado: $amount kg';
  }

  @override
  String get carbonCo2Unavailable =>
      'No se puede calcular el ahorro de CO2 para este medio porque no hay un factor de emisiones verificado.';

  @override
  String carbonTripDuration(String minutes) {
    return 'Duración del viaje: $minutes minutos';
  }

  @override
  String carbonTicketPaid(String amount) {
    return 'Billete pagado: $amount EGP';
  }

  @override
  String carbonAlternativeFare(String amount) {
    return 'Comparación con coche o taxi: $amount EGP';
  }

  @override
  String get carbonPositiveValueRequired =>
      'Introduce un número mayor que cero.';

  @override
  String get carbonFareValueRequired =>
      'Introduce un precio válido de cero o más.';

  @override
  String get carbonDurationValueRequired =>
      'Introduce un número entero de minutos.';

  @override
  String get carbonRecordSuccess =>
      'Viaje añadido a tu impacto ecológico local.';

  @override
  String get carbonAlreadyRecorded => 'Este viaje ya se había registrado.';

  @override
  String get carbonRecordFailure =>
      'No se pudo guardar el viaje localmente. Comprueba el almacenamiento del dispositivo e inténtalo de nuevo.';

  @override
  String get carbonLedgerError =>
      'No se pudieron leer los datos locales de tu impacto ecológico.';

  @override
  String get carbonHowCalculated => 'Cómo se estima';

  @override
  String get carbonFormula =>
      'Ahorro = coste de coche/taxi − precio del billete. CO2 ahorrado = distancia real × (factor del coche − factor del transporte).';

  @override
  String get carbonFactorsSource =>
      'La estimación de CO2 usa factores por pasajero-kilómetro de UK DESNZ / DEFRA 2024.';

  @override
  String get carbonImpactTitle => 'Mi impacto ecológico';

  @override
  String get myImpactTitle => 'Mi impacto';

  @override
  String get communityImpactTitle => 'Nuestro impacto';

  @override
  String get myImpactCo2Saved => 'CO2 ahorrado';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg de CO2';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count viajes registrados';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'Distancia total: $amount km';
  }

  @override
  String carbonShareText(String amount) {
    return 'Ahorré $amount kg de CO2 con TransitSync';
  }

  @override
  String get carbonShareAction => 'Compartir tu impacto';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'He ahorrado $savedEgp EGP, he completado $tripCount viajes y he ahorrado $co2Saved kg de CO2 con TransitSync';
  }

  @override
  String carbonTotal(String amount) {
    return 'Impacto neto estimado registrado: $amount kg CO2e';
  }

  @override
  String get carbonImpactEmpty => 'Aún no se han registrado viajes.';

  @override
  String get cityCarbonTitle => 'Impacto ecológico de la ciudad';

  @override
  String get backendPendingNotice =>
      'Esta función aún no está implementada en el servidor; se espera que el equipo backend la añada pronto.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'La estación de transporte más cercana está a $distance km, fuera del rango de cobertura de 10 km. Los datos de estaciones pueden estar incompletos.';
  }

  @override
  String get chooseStationManually => 'Elegir una estación manualmente';

  @override
  String get helpAddYourStation => 'Ayúdanos a añadir tu estación';

  @override
  String get helpAddStationOpenFailed =>
      'No se pudo abrir OpenStreetMap. Inténtalo de nuevo más tarde.';

  @override
  String get fakeCallMenuTitle => 'Llamada falsa';

  @override
  String get fakeCallMenuSubtitle => 'Toca para iniciar una llamada falsa';

  @override
  String get fakeCallEmergencyButton => 'Llamada falsa de emergencia';

  @override
  String get safetyTitle => 'Seguridad';

  @override
  String get fakeCallButton => 'Programar llamada';

  @override
  String get fakeCallSetupTitle => 'Configurar una llamada programada';

  @override
  String get fakeCallSetupHint =>
      'Elige el nombre de quien llama y el tiempo. Los ajustes permanecen en este dispositivo.';

  @override
  String get fakeCallCallerName => 'Nombre de quien llama';

  @override
  String get fakeCallDelay => 'Demora en segundos';

  @override
  String get fakeCallDelayRangeHint => 'Elige entre 1 y 3600 segundos.';

  @override
  String get fakeCallStart => 'Iniciar cuenta atrás';

  @override
  String fakeCallCountdown(int seconds) {
    return 'La llamada comienza en $seconds segundo(s).';
  }

  @override
  String get fakeCallIncoming => 'Llamada entrante';

  @override
  String get fakeCallAnswer => 'Responder';

  @override
  String get fakeCallDecline => 'Rechazar';

  @override
  String get fakeCallEnd => 'Finalizar llamada';

  @override
  String fakeCallDuration(String time) {
    return 'Duración de la llamada: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'El temporizador de la llamada programada terminó en segundo plano. No se envió ninguna notificación del sistema.';

  @override
  String get fakeCallNameRequired => 'Escribe el nombre de quien llama.';

  @override
  String get fakeCallDefaultName => 'Llamada entrante';

  @override
  String get fakeCallDelayInvalid => 'Escribe una demora de 1 a 3600 segundos.';

  @override
  String get fakeCallSaveError =>
      'No se pudieron guardar los ajustes de llamada en este dispositivo.';

  @override
  String get meetingPointTitle => 'Punto de encuentro';

  @override
  String get meetingPointIntro =>
      'Define los dos puntos de partida y la hora de salida. Las estimaciones son aproximadas y solo calculan caminatas en línea recta.';

  @override
  String get meetingPointFirst => 'Primer punto';

  @override
  String get meetingPointSecond => 'Segundo punto';

  @override
  String get meetingPointLocationNotSet =>
      'No se ha seleccionado ninguna ubicación.';

  @override
  String get meetingPointMyLocation => 'Usar mi ubicación actual';

  @override
  String get meetingPointSelectMap => 'Elegir en el mapa';

  @override
  String get meetingPointCodeLabel => 'Código de ubicación para compartir';

  @override
  String get meetingPointCodeHint =>
      'Introduce el código compartido por la otra persona';

  @override
  String get meetingPointCodeApply => 'Usar código';

  @override
  String get meetingPointCodeShare =>
      'Compartir el código de ubicación seleccionado';

  @override
  String get meetingPointCodeCopied => 'Código de ubicación copiado.';

  @override
  String get meetingPointCodeInvalid =>
      'El código de ubicación no es válido. Revísalo e inténtalo de nuevo.';

  @override
  String get meetingPointMissingFirst =>
      'Elige el primer punto para continuar.';

  @override
  String get meetingPointMissingBoth =>
      'Elige ambos puntos antes de calcular sugerencias.';

  @override
  String get meetingPointDeparture => 'Hora de salida';

  @override
  String get meetingPointChooseDeparture => 'Cambiar la hora de salida';

  @override
  String get meetingPointFind => 'Buscar los mejores puntos de encuentro';

  @override
  String get meetingPointNoStations =>
      'No hay estaciones con coordenadas verificadas cerca de estas ubicaciones; no se puede calcular una sugerencia.';

  @override
  String get meetingPointStationsUnavailable =>
      'No se pudieron cargar las estaciones del punto de encuentro.';

  @override
  String get meetingPointApproximate =>
      'Estimación aproximada de caminata en línea recta';

  @override
  String get meetingPointWalkOnly =>
      'Los datos de viaje no ofrecen horarios de transporte; solo se muestran tiempos aproximados a pie.';

  @override
  String get meetingPointMapFirst => 'Primer punto';

  @override
  String get meetingPointMapSecond => 'Segundo punto';

  @override
  String get meetingPointMapStation => 'Estación de encuentro';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'Llegada del primer punto: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Llegada del segundo punto: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Diferencia de espera estimada: $minutes min';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Última llegada prevista: $time';
  }

  @override
  String get meetingPointShareSuggestion => 'Compartir sugerencia por WhatsApp';

  @override
  String get meetingPointCopySuggestion => 'Copiar mensaje';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'No se pudo abrir WhatsApp. Puedes copiar y compartir el mensaje manualmente.';

  @override
  String get meetingPointCopySuccess => 'Mensaje copiado.';

  @override
  String get meetingPointCopyFailure => 'No se pudo copiar el mensaje.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'Punto de encuentro sugerido: $station\nLlegada prevista: $arrival\nEsta estimación es aproximada y solo contempla caminar.';
  }

  @override
  String get safeTripMode => 'Ordenar trayectos por seguridad estimada';

  @override
  String get safeTripModeHint =>
      'Orden aproximado según caminata, hora de salida y fuente de la estación; no garantiza la seguridad.';

  @override
  String safetyScoreLabel(int score) {
    return 'Seguridad estimada: $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'Confianza alta';

  @override
  String get safetyConfidenceMedium => 'Confianza media';

  @override
  String get safetyConfidenceLow => 'Confianza baja';

  @override
  String get safetyDisclaimer =>
      'Esta estimación usa los datos disponibles y no garantiza la seguridad.';

  @override
  String get safetyUnavailableDetails =>
      'Las valoraciones de conductores y la iluminación en tiempo real no están disponibles sin datos verificados del servidor.';

  @override
  String get safetyFactorWalking => 'Caminata hasta la estación más cercana';

  @override
  String get safetyFactorTime => 'Hora de salida';

  @override
  String get safetyFactorStation => 'Fuente de las estaciones seleccionadas';

  @override
  String get safetyFactorLighting =>
      'Iluminación de las estaciones seleccionadas';

  @override
  String get safetyUnknown => 'Desconocido';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Día';

  @override
  String get safetyNight => 'Noche';

  @override
  String get safetyLit => 'Indicado como iluminado en los datos';

  @override
  String get safetyUnlit => 'Indicado como no iluminado en los datos';

  @override
  String get safetyStationSources => 'Fuentes de datos de estaciones';

  @override
  String get feedbackTitle => 'Valorar un viaje reciente';

  @override
  String get feedbackMenuTitle => 'Comentarios';

  @override
  String get feedbackOpenForm => 'Valorar un viaje';

  @override
  String get feedbackLatestTrip => 'Último viaje';

  @override
  String get feedbackAdminTitle => 'Comentarios de pasajeros';

  @override
  String get feedbackIntro =>
      'El comentario se guarda primero en este dispositivo y actualmente no se envía a ningún servidor.';

  @override
  String get feedbackChooseTrip => 'Elegir un viaje del historial';

  @override
  String get feedbackNoRecentTrips => 'No hay viajes recientes para valorar.';

  @override
  String get feedbackTripUnavailable =>
      'Los datos de estaciones de este viaje no están disponibles.';

  @override
  String get feedbackRating => 'Valora el viaje de una a cinco estrellas';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Valoración: $rating de 5';
  }

  @override
  String get feedbackDriverQuestion => '¿El conductor fue bueno?';

  @override
  String get feedbackDriverGood => 'Sí';

  @override
  String get feedbackDriverNo => 'No';

  @override
  String get feedbackDriverNotApplicable => 'No aplica';

  @override
  String get feedbackIssueQuestion => '¿Hubo algún problema?';

  @override
  String get feedbackIssueCrowded => 'Aglomeración';

  @override
  String get feedbackIssueReckless => 'Conducción imprudente';

  @override
  String get feedbackIssueAirConditioning => 'Aire acondicionado';

  @override
  String get feedbackIssueDarkStation => 'Estación oscura';

  @override
  String get feedbackIssueNewRoute => 'Sugerir una ruta nueva';

  @override
  String get feedbackAffectedStation =>
      'Estación relacionada con el comentario';

  @override
  String get feedbackLineOptional => 'Línea (opcional)';

  @override
  String get feedbackLineUnknown => 'Sin especificar';

  @override
  String get feedbackNote => 'Nota breve (opcional)';

  @override
  String get feedbackNoteHint =>
      'Añade detalles breves sin información personal.';

  @override
  String get feedbackSubmit => 'Guardar comentario';

  @override
  String get feedbackLocalNotice =>
      'Si no se puede enviar, el comentario se guardará en este dispositivo y se enviará al recuperar la conexión.';

  @override
  String get feedbackSavedWaiting =>
      'Tu comentario se guardó y se enviará cuando el servicio esté disponible.';

  @override
  String get feedbackSaveFailure =>
      'No se pudo guardar el comentario en este dispositivo.';

  @override
  String get feedbackSubmitted => 'Tu comentario se envió correctamente.';

  @override
  String get adminRatingsTitle => 'Valoraciones de viajes';

  @override
  String get adminRatingsEmpty =>
      'Aún no se han enviado valoraciones de viajes.';

  @override
  String get feedbackUserLabel => 'ID de usuario';

  @override
  String get feedbackFilters => 'Filtrar comentarios';

  @override
  String get feedbackFilterAll => 'Todos';

  @override
  String get feedbackFilterIssue => 'Problema';

  @override
  String get feedbackFilterRegion => 'Región';

  @override
  String get feedbackFilterLine => 'Línea';

  @override
  String get feedbackNoMatches =>
      'Ningún comentario coincide con estos filtros.';

  @override
  String get feedbackNoMapCoordinates =>
      'No hay coordenadas verificadas de estaciones para ubicar estos comentarios en el mapa.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return '$issue repetido en $count comentarios';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Región: $region · Línea: $line';
  }

  @override
  String get trustedContactsTitle => 'Contactos de confianza';

  @override
  String get trustedContactsLocalNotice =>
      'Los nombres y números se guardan solo en este dispositivo y no se envían a ningún servidor.';

  @override
  String get trustedContactsConsentNeeded =>
      'Se requiere consentimiento explícito antes de añadir un contacto.';

  @override
  String get trustedContactsConsentGranted =>
      'El consentimiento está activo; los datos permanecen en este dispositivo.';

  @override
  String get trustedContactsConsentTitle =>
      'Consentimiento para guardar contactos';

  @override
  String get trustedContactsConsentDescription =>
      'Si aceptas, los nombres y números se guardarán en este dispositivo para abrir WhatsApp. No se envía ningún mensaje automáticamente. Puedes retirar el consentimiento para borrar los datos guardados.';

  @override
  String get trustedContactsConsentAgree => 'Acepto';

  @override
  String get trustedContactsAdd => 'Añadir contacto';

  @override
  String get trustedContactsEmpty => 'Aún no hay contactos.';

  @override
  String get trustedContactsRevoke => 'Retirar consentimiento y borrar datos';

  @override
  String get trustedContactsRevokeTitle => '¿Retirar el consentimiento?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'Se borrarán todos los contactos guardados en este dispositivo.';

  @override
  String get trustedContactsName => 'Nombre';

  @override
  String get trustedContactsPhone => 'Número de teléfono';

  @override
  String get trustedContactsNameRequired => 'Introduce un nombre.';

  @override
  String get trustedContactsPhoneInvalid =>
      'Introduce un número internacional de 8 a 15 dígitos.';

  @override
  String get trustedContactsDuplicate => 'Este número ya está guardado.';

  @override
  String get trustedContactsEdit => 'Editar';

  @override
  String get trustedContactsDelete => 'Eliminar';

  @override
  String get trustedContactsDeleteTitle => '¿Eliminar el contacto?';

  @override
  String get trustedContactsDeleteConfirmation =>
      'El nombre y el número guardados se eliminarán de este dispositivo.';

  @override
  String get trustedContactsSave => 'Guardar';

  @override
  String get trustedContactsSaveError =>
      'No se pudieron guardar los contactos en este dispositivo.';

  @override
  String get safeTripTitle => 'Aviso de llegada segura';

  @override
  String get safeTripLocalLocationNotice =>
      'La ubicación se comprueba solo en este dispositivo mientras esta pantalla está abierta.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp abre un mensaje preparado. La persona pasajera debe pulsar Enviar; no se envía nada automáticamente.';

  @override
  String get safeTripDestinationUnavailable =>
      'Los datos de estaciones no contienen coordenadas fiables para el destino.';

  @override
  String get safeTripStartTracking => 'Iniciar seguimiento de llegada';

  @override
  String get safeTripStopTracking => 'Detener seguimiento';

  @override
  String safeTripTracking(int minutes) {
    return 'Seguimiento iniciado. Duración prevista: $minutes minutos; aparece un aviso tras 15 minutos adicionales.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'Llegada a $destination. Puedes abrir un mensaje para avisar.';
  }

  @override
  String get safeTripLatePrompt =>
      'Ha pasado la duración prevista más 15 minutos. ¿Quieres abrir un mensaje?';

  @override
  String get safeTripRecipient => 'Destinatario del mensaje';

  @override
  String get safeTripNoNumber => 'Elegir destinatario en WhatsApp';

  @override
  String get safeTripOpenWhatsApp => 'Abrir WhatsApp';

  @override
  String get safeTripWhatsAppUnavailable =>
      'No se pudo abrir WhatsApp. Puedes copiar el mensaje y enviarlo manualmente.';

  @override
  String get safeTripCopyMessage => 'Copiar mensaje';

  @override
  String get safeTripMessageCopied => 'Mensaje copiado.';

  @override
  String get safeTripCopyFailure => 'No se pudo copiar el mensaje.';

  @override
  String get safeTripLocationUnavailable =>
      'La ubicación no está disponible. Comprueba el permiso y el servicio de ubicación e inténtalo de nuevo.';

  @override
  String get safeTripArrivalMessage => 'Llegué bien y sin problemas ✅';

  @override
  String get safeTripLateMessage => 'Sigo en camino; todo está bien.';

  @override
  String get adminStationsLabel => 'Estaciones';

  @override
  String get adminUsersLabel => 'Usuarios';

  @override
  String get adminSettingsTitle => 'Configuración de administración';

  @override
  String get adminCairoMetroStations => 'Estaciones del metro de El Cairo';

  @override
  String get adminAddRealStation => 'Añadir estación real';

  @override
  String get adminEditStation => 'Editar estación';

  @override
  String get adminDeleteStationTitle => '¿Eliminar estación?';

  @override
  String get adminRealStationName => 'Nombre real de la estación';

  @override
  String get adminEnterStationName => 'Introduce el nombre de una estación';

  @override
  String get adminMetroLine => 'Línea de metro';

  @override
  String get adminNoStations => 'Todavía no hay estaciones.';

  @override
  String get adminRealStationsLabel => 'Estaciones reales';

  @override
  String get adminMetroLinesLabel => 'Líneas de metro';

  @override
  String get adminNoUsers =>
      'Aún no hay usuarios. Las cuentas aparecerán cuando se conecte el servidor.';

  @override
  String get adminServerAdminToken =>
      'Token de acceso de administración del servidor';

  @override
  String get adminServerAdminTokenHelp =>
      'Introduce el token configurado como TRANSITSYNC_ADMIN_TOKEN en el servidor.';

  @override
  String get adminInvalidCredentials =>
      'Las credenciales de administración no son válidas';

  @override
  String get adminServerUnavailable =>
      'No se pudo acceder al servidor de administración. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get adminLiveEventsTitle => 'Actualizaciones en directo';

  @override
  String get adminLiveFeedUnavailable =>
      'Las actualizaciones en directo no están disponibles. Comprueba el token del servidor y la conexión.';

  @override
  String get adminLiveFeedEmpty => 'No hay actualizaciones recientes.';

  @override
  String get adminNewEventBadge => 'NUEVO';

  @override
  String get adminAiReportsTitle => 'Informes de viajes y retrasos';

  @override
  String get adminAiReportDelay => 'Retraso comunicado';

  @override
  String get adminAiReportArrival => 'Llegada real';

  @override
  String get adminAiReportNoNote => 'Sin nota';

  @override
  String get adminMinuteSingular => 'minuto';

  @override
  String get adminMinuteDual => 'minutos';

  @override
  String get adminMinutePlural => 'minutos';

  @override
  String get adminEventNewRating => 'Nueva valoración';

  @override
  String get adminEventNewTripReport => 'Nuevo informe de viaje';

  @override
  String get adminEventNewCrowdReport => 'Nuevo informe de afluencia';

  @override
  String get adminEventNewJourney => 'Nuevo viaje';

  @override
  String get adminEventNewUpdate => 'Nueva actualización';

  @override
  String get adminCouldNotLoadStations =>
      'No se pudieron cargar las estaciones. Inténtalo de nuevo.';

  @override
  String get adminCouldNotLoadStationData =>
      'No se pudieron cargar los datos de las estaciones. Inténtalo de nuevo.';

  @override
  String get adminCairoMetroThreeLines => 'Metro de El Cairo · 3 líneas';

  @override
  String adminStationCount(int count) {
    return '$count estaciones';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count estaciones reales';
  }

  @override
  String get adminLineOne => 'Línea 1';

  @override
  String get adminLineTwo => 'Línea 2';

  @override
  String get adminLineThree => 'Línea 3';

  @override
  String get homeDelayCarbonEstimate =>
      'Estimación de retraso e impacto de carbono';

  @override
  String get homeConsultVerifiedTrip => 'Consultar un viaje verificado';

  @override
  String get homeCanCatchTrainYes => 'Sí, deberías llegar a tiempo.';

  @override
  String get homeCanCatchTrainNo => 'No, puede que pierdas el tren.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'Alternativa: el siguiente tren sale a las $time.';
  }

  @override
  String get homeAddDistanceToEstimate => 'Añade la distancia para calcular';

  @override
  String get homeEstimateSource => 'Fuente: DEFRA 2024, IPCC';

  @override
  String get homeShowDetails => 'Mostrar detalles';

  @override
  String get homeHideDetails => 'Ocultar detalles';

  @override
  String get mapNeedInternet => 'El mapa necesita conexión a internet.';

  @override
  String get mapMyLocation => 'Mi ubicación';

  @override
  String mapLineLabel(String line) {
    return 'Línea: $line';
  }

  @override
  String get mapNearestTripSearching =>
      'Buscando el viaje registrado más cercano...';

  @override
  String get mapScheduleUnavailable =>
      'Los horarios de los viajes no están disponibles ahora.';

  @override
  String get mapNoNearbyTrip =>
      'No hay ningún viaje registrado cercano disponible.';

  @override
  String get mapStartHere => 'Empezar aquí';

  @override
  String get mapGoThere => 'Ir allí';

  @override
  String get mapOpenSearchFailure =>
      'No se pudo abrir la búsqueda de esta estación.';

  @override
  String get mapOpenExternalMapsFailure =>
      'No se pudo abrir la aplicación de mapas.';

  @override
  String get mapPartialRouteUnavailable =>
      'Una parte de la ruta no está disponible en los datos actuales de estaciones.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'Viaje registrado más cercano: $time hacia $destination';
  }

  @override
  String get mapTimeUnspecified => 'Hora no especificada';

  @override
  String get historicalScheduleNotice =>
      'Estos horarios son históricos y pueden diferir de los de hoy.';

  @override
  String get aiChatStartRequired => 'Escribe la ciudad de salida y el destino.';

  @override
  String get aiChatTitle => 'Asistente de viajes';

  @override
  String get aiChatFromHint => 'Ciudad de salida';

  @override
  String get aiChatToHint => 'Ciudad de destino';

  @override
  String get aiChatRouteButton => 'Mostrar la ruta';

  @override
  String get aiChatQuestionHint => 'Escribe tu pregunta sobre el viaje';

  @override
  String get aiChatSendQuestion => 'Enviar pregunta';

  @override
  String aiChatStationsCount(int count) {
    return 'Estaciones: $count';
  }

  @override
  String aiChatDurationLabel(int minutes) {
    return 'Duración: $minutes min';
  }

  @override
  String aiChatTransfersLabel(int count) {
    return 'Transbordos: $count';
  }

  @override
  String aiChatLineLabel(String line) {
    return 'Línea $line';
  }

  @override
  String aiChatRouteLeg(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String aiChatStationsOnLeg(int count) {
    return '$count estaciones';
  }

  @override
  String get notificationsSettingsTitle => 'Notificaciones de viajes';

  @override
  String get notificationsEnabled => 'Activar notificaciones';

  @override
  String get notificationsEnabledSubtitle =>
      'Recordatorios locales diarios según la hora de salida guardada. Pueden funcionar con la aplicación cerrada.';

  @override
  String get notificationReminderBeforeTrip => 'Avisar antes del viaje';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'No se pudo actualizar la configuración de notificaciones.';

  @override
  String get notificationReminderSaveFailed =>
      'No se pudo guardar la hora del recordatorio.';

  @override
  String get notificationScheduleDisclaimer =>
      'Los horarios guardados son históricos y pueden diferir de los de hoy. Solo se envían avisos de afluencia tras repetidos informes locales en una línea favorita. Actualmente no hay una fuente fiable de retrasos, cambios de línea o afluencia en tiempo real, por lo que no se envían avisos especulativos. En móviles Xiaomi quizá debas activar el inicio automático y excluir la aplicación del ahorro de batería.';

  @override
  String get meetingPointShareAction => 'Compartir ubicación';

  @override
  String get meetingPointLinkCopied => 'Enlace del punto de encuentro copiado.';

  @override
  String get searchNearestMetroFailure =>
      'No se pudo cargar la estación de metro más cercana.';

  @override
  String get searchSharedTransportChooseTwo =>
      'Elige dos estaciones para compartir transporte.';

  @override
  String get searchMetroStationCodesFailure =>
      'No se pudieron preparar los datos de las estaciones para este viaje.';

  @override
  String get settingsNotificationsTitle => 'Notificaciones de viajes';

  @override
  String get settingsNotificationsSubtitle =>
      'Gestiona los recordatorios de tus viajes favoritos';

  @override
  String get settingsAiAssistantTitle => 'Asistente de viajes';

  @override
  String get settingsMeetingPointTitle => 'Punto de encuentro';

  @override
  String get settingsGreenImpactTitle => 'Mi impacto ambiental';

  @override
  String get tripFavoriteAdd => 'Añadir a favoritos';

  @override
  String get tripFavoriteRemove => 'Quitar de favoritos';

  @override
  String tripDepartureTime(String time) {
    return 'Hora de salida: $time';
  }

  @override
  String get tripShowOnMap => 'Mostrar en el mapa';

  @override
  String get resultsSchedulesAdmin => 'El administrador añadirá los horarios.';

  @override
  String get resultsOsmStations => 'Estaciones de OSM';

  @override
  String get approximateTrainRoute => 'Viaje aproximado en tren';

  @override
  String get approximateDirectTrainRoute => 'Viaje directo aproximado';

  @override
  String get approximateOneTransferTrainRoute =>
      'Viaje aproximado con un transbordo';

  @override
  String approximateFromStation(String station) {
    return 'Desde: $station';
  }

  @override
  String approximateToStation(String station) {
    return 'Hasta: $station';
  }

  @override
  String get approximateScheduleWarning =>
      'Horarios aproximados; comprueba en la estación.';

  @override
  String get approximateDurationUnavailable =>
      'No se puede estimar la duración porque faltan las coordenadas de las estaciones.';

  @override
  String approximateDurationLabel(String duration) {
    return 'Duración estimada: $duration';
  }

  @override
  String approximateTransferAt(String station) {
    return 'Transbordo en $station';
  }

  @override
  String approximateLegLabel(int index, String from, String to) {
    return 'Tramo $index: de $from a $to';
  }

  @override
  String get savedExampleStationMaghagheh => 'Estación de Maghagheh';

  @override
  String get savedExampleStationIshnin => 'Parada de Ishnin';

  @override
  String get savedExampleLineOne => 'Línea 1';

  @override
  String get savedExampleLineRoute => 'Dahlaou - New Market';

  @override
  String get savedExampleSavedRoute => 'Maghagheh → Ishnin Halt';

  @override
  String get savedExampleSavedRouteSubtitle => 'Ruta guardada';

  @override
  String get homeOperationalPressureUnavailable =>
      'La previsión no está disponible hasta que haya horarios verificados e informes reales recientes.';

  @override
  String get homeDelayScenarioTitle =>
      '¿Qué pasa si el tren se retrasa 15 minutos?';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'Si el tren se retrasa $minutes minutos, sal de casa a las $time.';
  }

  @override
  String get homeCarbonEstimateTitle => 'Estimación de carbono';

  @override
  String get homeCarbonEstimateDescription =>
      'Estimación basada en factores de DEFRA';

  @override
  String get homeOsmCoverageTitle =>
      'El 7,4 % de las gobernaciones tiene menos de 5 estaciones en OpenStreetMap';

  @override
  String get homeOsmCoverageDescription =>
      'Por eso usamos informes de pasajeros y datos locales, no solo mapas.';

  @override
  String get resultsNoStations => 'No hay estaciones disponibles.';

  @override
  String get aiChatServerResponseUnreadable =>
      'No se pudo entender la respuesta del servidor. Inténtalo de nuevo.';

  @override
  String get aiChatShowRouteOnMap => 'Mostrar la ruta en el mapa';

  @override
  String get exploreStations => 'Explorar estaciones';

  @override
  String get notificationPermissionNotice =>
      'Permite las notificaciones de la aplicación y las alertas precisas para activar los recordatorios.';

  @override
  String get adminAiDashboardDisclosure =>
      'Se basa en el promedio de retrasos reales comunicados por usuarios durante los últimos 7 días. No muestra previsiones hasta que haya un horario verificado e informes recientes para la ruta.';

  @override
  String get adminPricesTitle => 'Precios de billetes';

  @override
  String get adminAddPrice => 'Añadir precio';

  @override
  String get adminEditPrice => 'Editar precio';

  @override
  String get adminFrom => 'Desde';

  @override
  String get adminTo => 'Hasta';

  @override
  String get adminTransportMode => 'Medio de transporte';

  @override
  String get adminGrade => 'Clase / tipo';

  @override
  String get adminPrice => 'Precio';

  @override
  String get adminFareDate => 'Fecha de vigencia';

  @override
  String get adminPriceSource => 'Fuente oficial del precio (URL)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'Confirmo que el precio es actual y procede de una fuente oficial';

  @override
  String get adminNoPrices => 'No hay precios registrados.';

  @override
  String get adminDeletePrice => 'Eliminar precio';

  @override
  String get adminDeletePriceConfirm => '¿Eliminar este precio?';

  @override
  String get adminArabicName => 'Nombre en árabe';

  @override
  String get adminEnglishName => 'Nombre en inglés';

  @override
  String get adminCity => 'Ciudad';

  @override
  String get adminGovernorate => 'Gobernación';

  @override
  String get adminSelectGovernorate => 'Selecciona una gobernación';

  @override
  String get adminTransportTypes => 'Medios de transporte';

  @override
  String get adminSelectTransportType =>
      'Selecciona al menos un medio de transporte';

  @override
  String get adminHideStation => 'Ocultar estación';

  @override
  String get adminHideStationConfirm =>
      'La estación se ocultará a los pasajeros. ¿Continuar?';

  @override
  String get adminRequiredField => 'Este campo es obligatorio';

  @override
  String get adminFareInvalid =>
      'Comprueba el precio, la fecha, la URL oficial y la confirmación de vigencia.';

  @override
  String get adminFareSameGovernorate =>
      'Selecciona dos gobernaciones distintas.';

  @override
  String get adminPriceUpdatedLive => 'Actualizado en directo';

  @override
  String get adminFaresLabel => 'Tarifas';

  @override
  String get adminSchedulesLabel => 'Horarios';

  @override
  String get adminMinStations => 'Mínimo de estaciones';

  @override
  String get adminMaxStations => 'Máximo de estaciones';

  @override
  String get adminSource => 'Fuente';

  @override
  String get adminFirstTrip => 'Primer viaje';

  @override
  String get adminLastTrip => 'Último viaje';

  @override
  String get adminPeakFrequency => 'Frecuencia en hora punta (min)';

  @override
  String get adminOffpeakFrequency => 'Frecuencia fuera de hora punta (min)';

  @override
  String get adminNotes => 'Notas';

  @override
  String get adminLineLabel => 'Línea';

  @override
  String get adminTransferStation => 'Estación de transbordo';

  @override
  String get adminStationArabicName => 'Nombre de estación en árabe';

  @override
  String get adminStationEnglishName => 'Nombre de estación en inglés';

  @override
  String get adminNoSchedules => 'No se han añadido horarios.';

  @override
  String get adminAddSchedule => 'Añadir horario';

  @override
  String get adminEditSchedule => 'Editar horario';

  @override
  String get adminDeleteSchedule => 'Eliminar horario';

  @override
  String get adminDeleteScheduleConfirm => '¿Eliminar este horario?';

  @override
  String get adminBackendTokenRequired =>
      'Inicia sesión con el token de administrador del backend para editar estos datos.';

  @override
  String get modeMonorail => 'Monorraíl';

  @override
  String get modeElectricTrain => 'Tren eléctrico';

  @override
  String get modeBrt => 'Autobús de tránsito rápido';
}

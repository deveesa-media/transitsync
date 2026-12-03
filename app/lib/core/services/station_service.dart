import '../models/transit_data.dart';
import 'api_service.dart';

class StationService {
  StationService({TransitDataSource? source})
    : _source =
          source ??
          AssetTransitDataSource(path: 'assets/data/transit_data.json');

  final TransitDataSource _source;
  Future<TransitDataset>? _dataset;

  Future<TransitDataset> load() => _dataset ??= _load();

  Future<TransitDataset> _load() async {
    try {
      return await _source.load();
    } catch (_) {
      _dataset = null;
      rethrow;
    }
  }
}

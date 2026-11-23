enum CrowdLevel { low, medium, high }

enum CrowdSource { live, predicted }

enum TransitMode { metro, train, bus, microbus, walk }

enum LineHealth { normal, delayed }

CrowdLevel crowdLevelFromLoad(int loadPercent) {
  if (loadPercent >= 80) return CrowdLevel.high;
  if (loadPercent >= 50) return CrowdLevel.medium;
  return CrowdLevel.low;
}

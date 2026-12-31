/// The ranking preference used by the Explore feed.
///
/// The same value is shared by the settings screen, the desktop filter menu
/// and the mobile filter sheet so every entry point edits one preference.
enum ExploreAlgorithm {
  personalized('personalized', '个性化'),
  top('top', '热门'),
  latest('latest', '最新');

  const ExploreAlgorithm(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static ExploreAlgorithm fromStorage(Object? value) {
    return switch (value) {
      'top' => ExploreAlgorithm.top,
      'latest' => ExploreAlgorithm.latest,
      _ => ExploreAlgorithm.personalized,
    };
  }
}

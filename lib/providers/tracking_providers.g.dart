// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracking_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$completionsForHabitHash() =>
    r'bb0261e97db5ed821d4a25353209552885f77bac';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [completionsForHabit].
@ProviderFor(completionsForHabit)
const completionsForHabitProvider = CompletionsForHabitFamily();

/// See also [completionsForHabit].
class CompletionsForHabitFamily extends Family<List<CompletionRecord>> {
  /// See also [completionsForHabit].
  const CompletionsForHabitFamily();

  /// See also [completionsForHabit].
  CompletionsForHabitProvider call(
    String habitId,
  ) {
    return CompletionsForHabitProvider(
      habitId,
    );
  }

  @override
  CompletionsForHabitProvider getProviderOverride(
    covariant CompletionsForHabitProvider provider,
  ) {
    return call(
      provider.habitId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'completionsForHabitProvider';
}

/// See also [completionsForHabit].
class CompletionsForHabitProvider
    extends AutoDisposeProvider<List<CompletionRecord>> {
  /// See also [completionsForHabit].
  CompletionsForHabitProvider(
    String habitId,
  ) : this._internal(
          (ref) => completionsForHabit(
            ref as CompletionsForHabitRef,
            habitId,
          ),
          from: completionsForHabitProvider,
          name: r'completionsForHabitProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$completionsForHabitHash,
          dependencies: CompletionsForHabitFamily._dependencies,
          allTransitiveDependencies:
              CompletionsForHabitFamily._allTransitiveDependencies,
          habitId: habitId,
        );

  CompletionsForHabitProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.habitId,
  }) : super.internal();

  final String habitId;

  @override
  Override overrideWith(
    List<CompletionRecord> Function(CompletionsForHabitRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CompletionsForHabitProvider._internal(
        (ref) => create(ref as CompletionsForHabitRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        habitId: habitId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<List<CompletionRecord>> createElement() {
    return _CompletionsForHabitProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CompletionsForHabitProvider && other.habitId == habitId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, habitId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CompletionsForHabitRef on AutoDisposeProviderRef<List<CompletionRecord>> {
  /// The parameter `habitId` of this provider.
  String get habitId;
}

class _CompletionsForHabitProviderElement
    extends AutoDisposeProviderElement<List<CompletionRecord>>
    with CompletionsForHabitRef {
  _CompletionsForHabitProviderElement(super.provider);

  @override
  String get habitId => (origin as CompletionsForHabitProvider).habitId;
}

String _$currentStreakHash() => r'6e503f231e9a875f687f4115276dbf41b8b4ebf5';

/// See also [currentStreak].
@ProviderFor(currentStreak)
const currentStreakProvider = CurrentStreakFamily();

/// See also [currentStreak].
class CurrentStreakFamily extends Family<int> {
  /// See also [currentStreak].
  const CurrentStreakFamily();

  /// See also [currentStreak].
  CurrentStreakProvider call(
    String habitId,
  ) {
    return CurrentStreakProvider(
      habitId,
    );
  }

  @override
  CurrentStreakProvider getProviderOverride(
    covariant CurrentStreakProvider provider,
  ) {
    return call(
      provider.habitId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'currentStreakProvider';
}

/// See also [currentStreak].
class CurrentStreakProvider extends AutoDisposeProvider<int> {
  /// See also [currentStreak].
  CurrentStreakProvider(
    String habitId,
  ) : this._internal(
          (ref) => currentStreak(
            ref as CurrentStreakRef,
            habitId,
          ),
          from: currentStreakProvider,
          name: r'currentStreakProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$currentStreakHash,
          dependencies: CurrentStreakFamily._dependencies,
          allTransitiveDependencies:
              CurrentStreakFamily._allTransitiveDependencies,
          habitId: habitId,
        );

  CurrentStreakProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.habitId,
  }) : super.internal();

  final String habitId;

  @override
  Override overrideWith(
    int Function(CurrentStreakRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CurrentStreakProvider._internal(
        (ref) => create(ref as CurrentStreakRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        habitId: habitId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<int> createElement() {
    return _CurrentStreakProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CurrentStreakProvider && other.habitId == habitId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, habitId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CurrentStreakRef on AutoDisposeProviderRef<int> {
  /// The parameter `habitId` of this provider.
  String get habitId;
}

class _CurrentStreakProviderElement extends AutoDisposeProviderElement<int>
    with CurrentStreakRef {
  _CurrentStreakProviderElement(super.provider);

  @override
  String get habitId => (origin as CurrentStreakProvider).habitId;
}

String _$longestStreakHash() => r'da1f3fbc04b92569fb678dc085a09f85dffbba9f';

/// See also [longestStreak].
@ProviderFor(longestStreak)
const longestStreakProvider = LongestStreakFamily();

/// See also [longestStreak].
class LongestStreakFamily extends Family<int> {
  /// See also [longestStreak].
  const LongestStreakFamily();

  /// See also [longestStreak].
  LongestStreakProvider call(
    String habitId,
  ) {
    return LongestStreakProvider(
      habitId,
    );
  }

  @override
  LongestStreakProvider getProviderOverride(
    covariant LongestStreakProvider provider,
  ) {
    return call(
      provider.habitId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'longestStreakProvider';
}

/// See also [longestStreak].
class LongestStreakProvider extends AutoDisposeProvider<int> {
  /// See also [longestStreak].
  LongestStreakProvider(
    String habitId,
  ) : this._internal(
          (ref) => longestStreak(
            ref as LongestStreakRef,
            habitId,
          ),
          from: longestStreakProvider,
          name: r'longestStreakProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$longestStreakHash,
          dependencies: LongestStreakFamily._dependencies,
          allTransitiveDependencies:
              LongestStreakFamily._allTransitiveDependencies,
          habitId: habitId,
        );

  LongestStreakProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.habitId,
  }) : super.internal();

  final String habitId;

  @override
  Override overrideWith(
    int Function(LongestStreakRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LongestStreakProvider._internal(
        (ref) => create(ref as LongestStreakRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        habitId: habitId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<int> createElement() {
    return _LongestStreakProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LongestStreakProvider && other.habitId == habitId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, habitId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin LongestStreakRef on AutoDisposeProviderRef<int> {
  /// The parameter `habitId` of this provider.
  String get habitId;
}

class _LongestStreakProviderElement extends AutoDisposeProviderElement<int>
    with LongestStreakRef {
  _LongestStreakProviderElement(super.provider);

  @override
  String get habitId => (origin as LongestStreakProvider).habitId;
}

String _$isCompletedTodayHash() => r'67ab3ee5786060284283cf7471404c0e53dfbfb3';

/// See also [isCompletedToday].
@ProviderFor(isCompletedToday)
const isCompletedTodayProvider = IsCompletedTodayFamily();

/// See also [isCompletedToday].
class IsCompletedTodayFamily extends Family<bool> {
  /// See also [isCompletedToday].
  const IsCompletedTodayFamily();

  /// See also [isCompletedToday].
  IsCompletedTodayProvider call(
    String habitId,
  ) {
    return IsCompletedTodayProvider(
      habitId,
    );
  }

  @override
  IsCompletedTodayProvider getProviderOverride(
    covariant IsCompletedTodayProvider provider,
  ) {
    return call(
      provider.habitId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'isCompletedTodayProvider';
}

/// See also [isCompletedToday].
class IsCompletedTodayProvider extends AutoDisposeProvider<bool> {
  /// See also [isCompletedToday].
  IsCompletedTodayProvider(
    String habitId,
  ) : this._internal(
          (ref) => isCompletedToday(
            ref as IsCompletedTodayRef,
            habitId,
          ),
          from: isCompletedTodayProvider,
          name: r'isCompletedTodayProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$isCompletedTodayHash,
          dependencies: IsCompletedTodayFamily._dependencies,
          allTransitiveDependencies:
              IsCompletedTodayFamily._allTransitiveDependencies,
          habitId: habitId,
        );

  IsCompletedTodayProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.habitId,
  }) : super.internal();

  final String habitId;

  @override
  Override overrideWith(
    bool Function(IsCompletedTodayRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: IsCompletedTodayProvider._internal(
        (ref) => create(ref as IsCompletedTodayRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        habitId: habitId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<bool> createElement() {
    return _IsCompletedTodayProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IsCompletedTodayProvider && other.habitId == habitId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, habitId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin IsCompletedTodayRef on AutoDisposeProviderRef<bool> {
  /// The parameter `habitId` of this provider.
  String get habitId;
}

class _IsCompletedTodayProviderElement extends AutoDisposeProviderElement<bool>
    with IsCompletedTodayRef {
  _IsCompletedTodayProviderElement(super.provider);

  @override
  String get habitId => (origin as IsCompletedTodayProvider).habitId;
}

String _$todayCompletedIdsHash() => r'64f1f21e9492b03699ee8e82a11af03bae00d1c6';

/// See also [todayCompletedIds].
@ProviderFor(todayCompletedIds)
final todayCompletedIdsProvider = AutoDisposeProvider<Set<String>>.internal(
  todayCompletedIds,
  name: r'todayCompletedIdsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayCompletedIdsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TodayCompletedIdsRef = AutoDisposeProviderRef<Set<String>>;
String _$weeklyStatsHash() => r'93855ad6d192145a5441fa32e06893fca4d10219';

/// Stats for each day of the current Mon–Sun week.
///
/// Copied from [weeklyStats].
@ProviderFor(weeklyStats)
final weeklyStatsProvider = AutoDisposeProvider<List<DayStat>>.internal(
  weeklyStats,
  name: r'weeklyStatsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$weeklyStatsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef WeeklyStatsRef = AutoDisposeProviderRef<List<DayStat>>;
String _$last30DaysHash() => r'a07b1146b38315125374ee005a2cf759494262d5';

/// Stats for each of the last 30 days (oldest key first).
///
/// Copied from [last30Days].
@ProviderFor(last30Days)
final last30DaysProvider = AutoDisposeProvider<Map<DateTime, DayStat>>.internal(
  last30Days,
  name: r'last30DaysProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$last30DaysHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef Last30DaysRef = AutoDisposeProviderRef<Map<DateTime, DayStat>>;
String _$bestCurrentStreakHash() => r'89379d3641e6f1adc0ad6057be693b615f5ce255';

/// Highest current streak across all active habits.
///
/// Copied from [bestCurrentStreak].
@ProviderFor(bestCurrentStreak)
final bestCurrentStreakProvider = AutoDisposeProvider<int>.internal(
  bestCurrentStreak,
  name: r'bestCurrentStreakProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bestCurrentStreakHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef BestCurrentStreakRef = AutoDisposeProviderRef<int>;
String _$bestEverStreakHash() => r'719b5c7f08d61c922e1c4b4ebb4088a4c576884f';

/// Highest all-time longest streak across all active habits.
///
/// Copied from [bestEverStreak].
@ProviderFor(bestEverStreak)
final bestEverStreakProvider = AutoDisposeProvider<int>.internal(
  bestEverStreak,
  name: r'bestEverStreakProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bestEverStreakHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef BestEverStreakRef = AutoDisposeProviderRef<int>;
String _$last30DaysCompletionRateHash() =>
    r'02442001667791dec4bdccaba1171291cc5a1aa3';

/// Overall completion rate across all habits for the last 30 days (0.0–1.0).
///
/// Copied from [last30DaysCompletionRate].
@ProviderFor(last30DaysCompletionRate)
final last30DaysCompletionRateProvider = AutoDisposeProvider<double>.internal(
  last30DaysCompletionRate,
  name: r'last30DaysCompletionRateProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$last30DaysCompletionRateHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef Last30DaysCompletionRateRef = AutoDisposeProviderRef<double>;
String _$habitLast30DaysRateHash() =>
    r'c0fd3b6e4789d979ce8a95c3768092fe51c64a67';

/// Completion rate for a single habit over the last 30 days (0.0–1.0).
///
/// Copied from [habitLast30DaysRate].
@ProviderFor(habitLast30DaysRate)
const habitLast30DaysRateProvider = HabitLast30DaysRateFamily();

/// Completion rate for a single habit over the last 30 days (0.0–1.0).
///
/// Copied from [habitLast30DaysRate].
class HabitLast30DaysRateFamily extends Family<double> {
  /// Completion rate for a single habit over the last 30 days (0.0–1.0).
  ///
  /// Copied from [habitLast30DaysRate].
  const HabitLast30DaysRateFamily();

  /// Completion rate for a single habit over the last 30 days (0.0–1.0).
  ///
  /// Copied from [habitLast30DaysRate].
  HabitLast30DaysRateProvider call(
    String habitId,
  ) {
    return HabitLast30DaysRateProvider(
      habitId,
    );
  }

  @override
  HabitLast30DaysRateProvider getProviderOverride(
    covariant HabitLast30DaysRateProvider provider,
  ) {
    return call(
      provider.habitId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'habitLast30DaysRateProvider';
}

/// Completion rate for a single habit over the last 30 days (0.0–1.0).
///
/// Copied from [habitLast30DaysRate].
class HabitLast30DaysRateProvider extends AutoDisposeProvider<double> {
  /// Completion rate for a single habit over the last 30 days (0.0–1.0).
  ///
  /// Copied from [habitLast30DaysRate].
  HabitLast30DaysRateProvider(
    String habitId,
  ) : this._internal(
          (ref) => habitLast30DaysRate(
            ref as HabitLast30DaysRateRef,
            habitId,
          ),
          from: habitLast30DaysRateProvider,
          name: r'habitLast30DaysRateProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$habitLast30DaysRateHash,
          dependencies: HabitLast30DaysRateFamily._dependencies,
          allTransitiveDependencies:
              HabitLast30DaysRateFamily._allTransitiveDependencies,
          habitId: habitId,
        );

  HabitLast30DaysRateProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.habitId,
  }) : super.internal();

  final String habitId;

  @override
  Override overrideWith(
    double Function(HabitLast30DaysRateRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HabitLast30DaysRateProvider._internal(
        (ref) => create(ref as HabitLast30DaysRateRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        habitId: habitId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<double> createElement() {
    return _HabitLast30DaysRateProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitLast30DaysRateProvider && other.habitId == habitId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, habitId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin HabitLast30DaysRateRef on AutoDisposeProviderRef<double> {
  /// The parameter `habitId` of this provider.
  String get habitId;
}

class _HabitLast30DaysRateProviderElement
    extends AutoDisposeProviderElement<double> with HabitLast30DaysRateRef {
  _HabitLast30DaysRateProviderElement(super.provider);

  @override
  String get habitId => (origin as HabitLast30DaysRateProvider).habitId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

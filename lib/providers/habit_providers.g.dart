// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$habitsHash() => r'211c6010e9f5de2718354533bb7fb1b62df8bb75';

/// See also [habits].
@ProviderFor(habits)
final habitsProvider = AutoDisposeProvider<List<HabitModel>>.internal(
  habits,
  name: r'habitsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$habitsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef HabitsRef = AutoDisposeProviderRef<List<HabitModel>>;
String _$habitByIdHash() => r'c86f0a1c7f6feada2752699666c0c291fb634660';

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

/// See also [habitById].
@ProviderFor(habitById)
const habitByIdProvider = HabitByIdFamily();

/// See also [habitById].
class HabitByIdFamily extends Family<HabitModel?> {
  /// See also [habitById].
  const HabitByIdFamily();

  /// See also [habitById].
  HabitByIdProvider call(
    String id,
  ) {
    return HabitByIdProvider(
      id,
    );
  }

  @override
  HabitByIdProvider getProviderOverride(
    covariant HabitByIdProvider provider,
  ) {
    return call(
      provider.id,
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
  String? get name => r'habitByIdProvider';
}

/// See also [habitById].
class HabitByIdProvider extends AutoDisposeProvider<HabitModel?> {
  /// See also [habitById].
  HabitByIdProvider(
    String id,
  ) : this._internal(
          (ref) => habitById(
            ref as HabitByIdRef,
            id,
          ),
          from: habitByIdProvider,
          name: r'habitByIdProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$habitByIdHash,
          dependencies: HabitByIdFamily._dependencies,
          allTransitiveDependencies: HabitByIdFamily._allTransitiveDependencies,
          id: id,
        );

  HabitByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    HabitModel? Function(HabitByIdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HabitByIdProvider._internal(
        (ref) => create(ref as HabitByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<HabitModel?> createElement() {
    return _HabitByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitByIdProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin HabitByIdRef on AutoDisposeProviderRef<HabitModel?> {
  /// The parameter `id` of this provider.
  String get id;
}

class _HabitByIdProviderElement extends AutoDisposeProviderElement<HabitModel?>
    with HabitByIdRef {
  _HabitByIdProviderElement(super.provider);

  @override
  String get id => (origin as HabitByIdProvider).id;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

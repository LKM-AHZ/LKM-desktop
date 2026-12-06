// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sticker_sheet.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider to fetch sticker pack by prefix

@ProviderFor(stickerPackByPrefix)
final stickerPackByPrefixProvider = StickerPackByPrefixFamily._();

/// Provider to fetch sticker pack by prefix

final class StickerPackByPrefixProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnStickerPack?>,
          SnStickerPack?,
          FutureOr<SnStickerPack?>
        >
    with $FutureModifier<SnStickerPack?>, $FutureProvider<SnStickerPack?> {
  /// Provider to fetch sticker pack by prefix
  StickerPackByPrefixProvider._({
    required StickerPackByPrefixFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stickerPackByPrefixProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stickerPackByPrefixHash();

  @override
  String toString() {
    return r'stickerPackByPrefixProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnStickerPack?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnStickerPack?> create(Ref ref) {
    final argument = this.argument as String;
    return stickerPackByPrefix(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StickerPackByPrefixProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stickerPackByPrefixHash() =>
    r'38618e9e7aa7c7e30e4376bce20b158e624c7350';

/// Provider to fetch sticker pack by prefix

final class StickerPackByPrefixFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SnStickerPack?>, String> {
  StickerPackByPrefixFamily._()
    : super(
        retry: null,
        name: r'stickerPackByPrefixProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider to fetch sticker pack by prefix

  StickerPackByPrefixProvider call(String prefix) =>
      StickerPackByPrefixProvider._(argument: prefix, from: this);

  @override
  String toString() => r'stickerPackByPrefixProvider';
}

/// Provider to fetch stickers in a pack

@ProviderFor(stickerPackContent)
final stickerPackContentProvider = StickerPackContentFamily._();

/// Provider to fetch stickers in a pack

final class StickerPackContentProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnSticker>>,
          List<SnSticker>,
          FutureOr<List<SnSticker>>
        >
    with $FutureModifier<List<SnSticker>>, $FutureProvider<List<SnSticker>> {
  /// Provider to fetch stickers in a pack
  StickerPackContentProvider._({
    required StickerPackContentFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stickerPackContentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stickerPackContentHash();

  @override
  String toString() {
    return r'stickerPackContentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SnSticker>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnSticker>> create(Ref ref) {
    final argument = this.argument as String;
    return stickerPackContent(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StickerPackContentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stickerPackContentHash() =>
    r'145cada8a5dbeb7e7524c28a49ef3590294dc091';

/// Provider to fetch stickers in a pack

final class StickerPackContentFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<SnSticker>>, String> {
  StickerPackContentFamily._()
    : super(
        retry: null,
        name: r'stickerPackContentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider to fetch stickers in a pack

  StickerPackContentProvider call(String packId) =>
      StickerPackContentProvider._(argument: packId, from: this);

  @override
  String toString() => r'stickerPackContentProvider';
}

/// Provider to check if user owns the sticker pack

@ProviderFor(stickerPackOwnership)
final stickerPackOwnershipProvider = StickerPackOwnershipFamily._();

/// Provider to check if user owns the sticker pack

final class StickerPackOwnershipProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Provider to check if user owns the sticker pack
  StickerPackOwnershipProvider._({
    required StickerPackOwnershipFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stickerPackOwnershipProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stickerPackOwnershipHash();

  @override
  String toString() {
    return r'stickerPackOwnershipProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as String;
    return stickerPackOwnership(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StickerPackOwnershipProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stickerPackOwnershipHash() =>
    r'd266cdf1a604ad8cbcc6efbb015186315d82c21d';

/// Provider to check if user owns the sticker pack

final class StickerPackOwnershipFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, String> {
  StickerPackOwnershipFamily._()
    : super(
        retry: null,
        name: r'stickerPackOwnershipProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider to check if user owns the sticker pack

  StickerPackOwnershipProvider call(String packId) =>
      StickerPackOwnershipProvider._(argument: packId, from: this);

  @override
  String toString() => r'stickerPackOwnershipProvider';
}

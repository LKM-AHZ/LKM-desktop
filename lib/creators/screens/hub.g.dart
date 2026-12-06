// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hub.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(publisherStats)
final publisherStatsProvider = PublisherStatsFamily._();

final class PublisherStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherStats?>,
          SnPublisherStats?,
          FutureOr<SnPublisherStats?>
        >
    with
        $FutureModifier<SnPublisherStats?>,
        $FutureProvider<SnPublisherStats?> {
  PublisherStatsProvider._({
    required PublisherStatsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'publisherStatsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherStatsHash();

  @override
  String toString() {
    return r'publisherStatsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherStats?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherStats?> create(Ref ref) {
    final argument = this.argument as String?;
    return publisherStats(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherStatsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherStatsHash() => r'57152f25dd7281da555191012f76a3a484c442b3';

final class PublisherStatsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SnPublisherStats?>, String?> {
  PublisherStatsFamily._()
    : super(
        retry: null,
        name: r'publisherStatsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherStatsProvider call(String? uname) =>
      PublisherStatsProvider._(argument: uname, from: this);

  @override
  String toString() => r'publisherStatsProvider';
}

@ProviderFor(publisherHeatmap)
final publisherHeatmapProvider = PublisherHeatmapFamily._();

final class PublisherHeatmapProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnHeatmap?>,
          SnHeatmap?,
          FutureOr<SnHeatmap?>
        >
    with $FutureModifier<SnHeatmap?>, $FutureProvider<SnHeatmap?> {
  PublisherHeatmapProvider._({
    required PublisherHeatmapFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'publisherHeatmapProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherHeatmapHash();

  @override
  String toString() {
    return r'publisherHeatmapProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnHeatmap?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SnHeatmap?> create(Ref ref) {
    final argument = this.argument as String?;
    return publisherHeatmap(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherHeatmapProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherHeatmapHash() => r'42610502ddb47cf0387800e47de7430380635e57';

final class PublisherHeatmapFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SnHeatmap?>, String?> {
  PublisherHeatmapFamily._()
    : super(
        retry: null,
        name: r'publisherHeatmapProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherHeatmapProvider call(String? uname) =>
      PublisherHeatmapProvider._(argument: uname, from: this);

  @override
  String toString() => r'publisherHeatmapProvider';
}

@ProviderFor(publisherRatingOverview)
final publisherRatingOverviewProvider = PublisherRatingOverviewFamily._();

final class PublisherRatingOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherRatingOverview?>,
          SnPublisherRatingOverview?,
          FutureOr<SnPublisherRatingOverview?>
        >
    with
        $FutureModifier<SnPublisherRatingOverview?>,
        $FutureProvider<SnPublisherRatingOverview?> {
  PublisherRatingOverviewProvider._({
    required PublisherRatingOverviewFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'publisherRatingOverviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherRatingOverviewHash();

  @override
  String toString() {
    return r'publisherRatingOverviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherRatingOverview?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherRatingOverview?> create(Ref ref) {
    final argument = this.argument as String?;
    return publisherRatingOverview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherRatingOverviewProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherRatingOverviewHash() =>
    r'f6404b3e3b230a690edf3c542156f544c23f4056';

final class PublisherRatingOverviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<SnPublisherRatingOverview?>,
          String?
        > {
  PublisherRatingOverviewFamily._()
    : super(
        retry: null,
        name: r'publisherRatingOverviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherRatingOverviewProvider call(String? uname) =>
      PublisherRatingOverviewProvider._(argument: uname, from: this);

  @override
  String toString() => r'publisherRatingOverviewProvider';
}

@ProviderFor(publisherIdentity)
final publisherIdentityProvider = PublisherIdentityFamily._();

final class PublisherIdentityProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherMember?>,
          SnPublisherMember?,
          FutureOr<SnPublisherMember?>
        >
    with
        $FutureModifier<SnPublisherMember?>,
        $FutureProvider<SnPublisherMember?> {
  PublisherIdentityProvider._({
    required PublisherIdentityFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publisherIdentityProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherIdentityHash();

  @override
  String toString() {
    return r'publisherIdentityProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherMember?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherMember?> create(Ref ref) {
    final argument = this.argument as String;
    return publisherIdentity(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherIdentityProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherIdentityHash() => r'b5bdd9dabcaf9cf2d265f8eef48a8ba1391d47dc';

final class PublisherIdentityFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SnPublisherMember?>, String> {
  PublisherIdentityFamily._()
    : super(
        retry: null,
        name: r'publisherIdentityProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherIdentityProvider call(String uname) =>
      PublisherIdentityProvider._(argument: uname, from: this);

  @override
  String toString() => r'publisherIdentityProvider';
}

@ProviderFor(publisherFeatures)
final publisherFeaturesProvider = PublisherFeaturesFamily._();

final class PublisherFeaturesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, bool>>,
          Map<String, bool>,
          FutureOr<Map<String, bool>>
        >
    with
        $FutureModifier<Map<String, bool>>,
        $FutureProvider<Map<String, bool>> {
  PublisherFeaturesProvider._({
    required PublisherFeaturesFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'publisherFeaturesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherFeaturesHash();

  @override
  String toString() {
    return r'publisherFeaturesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, bool>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, bool>> create(Ref ref) {
    final argument = this.argument as String?;
    return publisherFeatures(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherFeaturesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherFeaturesHash() => r'16744b25835164371d8f6f0fdeeb166ffec6a5ee';

final class PublisherFeaturesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, bool>>, String?> {
  PublisherFeaturesFamily._()
    : super(
        retry: null,
        name: r'publisherFeaturesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherFeaturesProvider call(String? uname) =>
      PublisherFeaturesProvider._(argument: uname, from: this);

  @override
  String toString() => r'publisherFeaturesProvider';
}

@ProviderFor(publisherQuotaInfo)
final publisherQuotaInfoProvider = PublisherQuotaInfoProvider._();

final class PublisherQuotaInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<PublisherQuotaInfo>,
          PublisherQuotaInfo,
          FutureOr<PublisherQuotaInfo>
        >
    with
        $FutureModifier<PublisherQuotaInfo>,
        $FutureProvider<PublisherQuotaInfo> {
  PublisherQuotaInfoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publisherQuotaInfoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publisherQuotaInfoHash();

  @$internal
  @override
  $FutureProviderElement<PublisherQuotaInfo> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PublisherQuotaInfo> create(Ref ref) {
    return publisherQuotaInfo(ref);
  }
}

String _$publisherQuotaInfoHash() =>
    r'05ddd893c162d881ac2612a6c15275346b377752';

@ProviderFor(publisherInvites)
final publisherInvitesProvider = PublisherInvitesProvider._();

final class PublisherInvitesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnPublisherMember>>,
          List<SnPublisherMember>,
          FutureOr<List<SnPublisherMember>>
        >
    with
        $FutureModifier<List<SnPublisherMember>>,
        $FutureProvider<List<SnPublisherMember>> {
  PublisherInvitesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publisherInvitesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publisherInvitesHash();

  @$internal
  @override
  $FutureProviderElement<List<SnPublisherMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnPublisherMember>> create(Ref ref) {
    return publisherInvites(ref);
  }
}

String _$publisherInvitesHash() => r'a318946039698359c02bc3736bc154aab15566c2';

@ProviderFor(publisherFollow)
final publisherFollowProvider = PublisherFollowFamily._();

final class PublisherFollowProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherSubscriptionStatus>,
          SnPublisherSubscriptionStatus,
          FutureOr<SnPublisherSubscriptionStatus>
        >
    with
        $FutureModifier<SnPublisherSubscriptionStatus>,
        $FutureProvider<SnPublisherSubscriptionStatus> {
  PublisherFollowProvider._({
    required PublisherFollowFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publisherFollowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherFollowHash();

  @override
  String toString() {
    return r'publisherFollowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherSubscriptionStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherSubscriptionStatus> create(Ref ref) {
    final argument = this.argument as String;
    return publisherFollow(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherFollowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherFollowHash() => r'984a4e02c28339415a263135c962740001b02295';

final class PublisherFollowFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<SnPublisherSubscriptionStatus>,
          String
        > {
  PublisherFollowFamily._()
    : super(
        retry: null,
        name: r'publisherFollowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherFollowProvider call(String publisherName) =>
      PublisherFollowProvider._(argument: publisherName, from: this);

  @override
  String toString() => r'publisherFollowProvider';
}

@ProviderFor(publisherUnfollow)
final publisherUnfollowProvider = PublisherUnfollowFamily._();

final class PublisherUnfollowProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherSubscriptionStatus>,
          SnPublisherSubscriptionStatus,
          FutureOr<SnPublisherSubscriptionStatus>
        >
    with
        $FutureModifier<SnPublisherSubscriptionStatus>,
        $FutureProvider<SnPublisherSubscriptionStatus> {
  PublisherUnfollowProvider._({
    required PublisherUnfollowFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publisherUnfollowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherUnfollowHash();

  @override
  String toString() {
    return r'publisherUnfollowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherSubscriptionStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherSubscriptionStatus> create(Ref ref) {
    final argument = this.argument as String;
    return publisherUnfollow(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherUnfollowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherUnfollowHash() => r'05dd1df5f1758aa00844fa8b63e97a0f0c2ee1b4';

final class PublisherUnfollowFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<SnPublisherSubscriptionStatus>,
          String
        > {
  PublisherUnfollowFamily._()
    : super(
        retry: null,
        name: r'publisherUnfollowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherUnfollowProvider call(String publisherName) =>
      PublisherUnfollowProvider._(argument: publisherName, from: this);

  @override
  String toString() => r'publisherUnfollowProvider';
}

@ProviderFor(publisherFollowRequest)
final publisherFollowRequestProvider = PublisherFollowRequestFamily._();

final class PublisherFollowRequestProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublisherSubscriptionStatus?>,
          SnPublisherSubscriptionStatus?,
          FutureOr<SnPublisherSubscriptionStatus?>
        >
    with
        $FutureModifier<SnPublisherSubscriptionStatus?>,
        $FutureProvider<SnPublisherSubscriptionStatus?> {
  PublisherFollowRequestProvider._({
    required PublisherFollowRequestFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publisherFollowRequestProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherFollowRequestHash();

  @override
  String toString() {
    return r'publisherFollowRequestProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SnPublisherSubscriptionStatus?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublisherSubscriptionStatus?> create(Ref ref) {
    final argument = this.argument as String;
    return publisherFollowRequest(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherFollowRequestProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherFollowRequestHash() =>
    r'1e82be8fe38699694cb22d2257244f5b737933a4';

final class PublisherFollowRequestFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<SnPublisherSubscriptionStatus?>,
          String
        > {
  PublisherFollowRequestFamily._()
    : super(
        retry: null,
        name: r'publisherFollowRequestProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherFollowRequestProvider call(String publisherName) =>
      PublisherFollowRequestProvider._(argument: publisherName, from: this);

  @override
  String toString() => r'publisherFollowRequestProvider';
}

@ProviderFor(publisherFollowRequests)
final publisherFollowRequestsProvider = PublisherFollowRequestsFamily._();

final class PublisherFollowRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnPublisherSubscription>>,
          List<SnPublisherSubscription>,
          FutureOr<List<SnPublisherSubscription>>
        >
    with
        $FutureModifier<List<SnPublisherSubscription>>,
        $FutureProvider<List<SnPublisherSubscription>> {
  PublisherFollowRequestsProvider._({
    required PublisherFollowRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publisherFollowRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherFollowRequestsHash();

  @override
  String toString() {
    return r'publisherFollowRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SnPublisherSubscription>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnPublisherSubscription>> create(Ref ref) {
    final argument = this.argument as String;
    return publisherFollowRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherFollowRequestsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherFollowRequestsHash() =>
    r'7438033172cdfa162b0e0f4cf8504b04d53374de';

final class PublisherFollowRequestsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<SnPublisherSubscription>>,
          String
        > {
  PublisherFollowRequestsFamily._()
    : super(
        retry: null,
        name: r'publisherFollowRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherFollowRequestsProvider call(String publisherName) =>
      PublisherFollowRequestsProvider._(argument: publisherName, from: this);

  @override
  String toString() => r'publisherFollowRequestsProvider';
}

@ProviderFor(publisherApproveFollow)
final publisherApproveFollowProvider = PublisherApproveFollowFamily._();

final class PublisherApproveFollowProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  PublisherApproveFollowProvider._({
    required PublisherApproveFollowFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'publisherApproveFollowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherApproveFollowHash();

  @override
  String toString() {
    return r'publisherApproveFollowProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (String, String);
    return publisherApproveFollow(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherApproveFollowProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherApproveFollowHash() =>
    r'844c3b910bf6388c14c07bc0c3048a44825405b7';

final class PublisherApproveFollowFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, (String, String)> {
  PublisherApproveFollowFamily._()
    : super(
        retry: null,
        name: r'publisherApproveFollowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherApproveFollowProvider call(String publisherName, String requestId) =>
      PublisherApproveFollowProvider._(
        argument: (publisherName, requestId),
        from: this,
      );

  @override
  String toString() => r'publisherApproveFollowProvider';
}

@ProviderFor(publisherRejectFollow)
final publisherRejectFollowProvider = PublisherRejectFollowFamily._();

final class PublisherRejectFollowProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  PublisherRejectFollowProvider._({
    required PublisherRejectFollowFamily super.from,
    required (String, String, {String? reason}) super.argument,
  }) : super(
         retry: null,
         name: r'publisherRejectFollowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherRejectFollowHash();

  @override
  String toString() {
    return r'publisherRejectFollowProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (String, String, {String? reason});
    return publisherRejectFollow(
      ref,
      argument.$1,
      argument.$2,
      reason: argument.reason,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherRejectFollowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherRejectFollowHash() =>
    r'189684faa0324fa2228cadbd944443589a5b7f1d';

final class PublisherRejectFollowFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          (String, String, {String? reason})
        > {
  PublisherRejectFollowFamily._()
    : super(
        retry: null,
        name: r'publisherRejectFollowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherRejectFollowProvider call(
    String publisherName,
    String requestId, {
    String? reason,
  }) => PublisherRejectFollowProvider._(
    argument: (publisherName, requestId, reason: reason),
    from: this,
  );

  @override
  String toString() => r'publisherRejectFollowProvider';
}

@ProviderFor(publisherAddSubscriber)
final publisherAddSubscriberProvider = PublisherAddSubscriberFamily._();

final class PublisherAddSubscriberProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  PublisherAddSubscriberProvider._({
    required PublisherAddSubscriberFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'publisherAddSubscriberProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherAddSubscriberHash();

  @override
  String toString() {
    return r'publisherAddSubscriberProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (String, String);
    return publisherAddSubscriber(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherAddSubscriberProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherAddSubscriberHash() =>
    r'e823be3ae16ca0cf2e7fa411b013f8396babd3e6';

final class PublisherAddSubscriberFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, (String, String)> {
  PublisherAddSubscriberFamily._()
    : super(
        retry: null,
        name: r'publisherAddSubscriberProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherAddSubscriberProvider call(String publisherName, String accountId) =>
      PublisherAddSubscriberProvider._(
        argument: (publisherName, accountId),
        from: this,
      );

  @override
  String toString() => r'publisherAddSubscriberProvider';
}

@ProviderFor(publisherRemoveSubscriber)
final publisherRemoveSubscriberProvider = PublisherRemoveSubscriberFamily._();

final class PublisherRemoveSubscriberProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  PublisherRemoveSubscriberProvider._({
    required PublisherRemoveSubscriberFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'publisherRemoveSubscriberProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publisherRemoveSubscriberHash();

  @override
  String toString() {
    return r'publisherRemoveSubscriberProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (String, String);
    return publisherRemoveSubscriber(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PublisherRemoveSubscriberProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publisherRemoveSubscriberHash() =>
    r'a02c5b4f01be831945d427f37da9f22e379f93bc';

final class PublisherRemoveSubscriberFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, (String, String)> {
  PublisherRemoveSubscriberFamily._()
    : super(
        retry: null,
        name: r'publisherRemoveSubscriberProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublisherRemoveSubscriberProvider call(
    String publisherName,
    String accountId,
  ) => PublisherRemoveSubscriberProvider._(
    argument: (publisherName, accountId),
    from: this,
  );

  @override
  String toString() => r'publisherRemoveSubscriberProvider';
}

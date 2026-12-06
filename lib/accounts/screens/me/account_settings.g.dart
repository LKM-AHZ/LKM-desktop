// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SnPhysicalPassport _$SnPhysicalPassportFromJson(Map<String, dynamic> json) =>
    _SnPhysicalPassport(
      id: json['id'] as String,
      label: json['label'] as String?,
      isActive: json['is_active'] as bool,
      isLocked: json['is_locked'] as bool,
      isEncrypted: json['is_encrypted'] as bool,
      lastSeenAt: json['last_seen_at'] == null
          ? null
          : DateTime.parse(json['last_seen_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      uid: json['uid'] as String?,
    );

Map<String, dynamic> _$SnPhysicalPassportToJson(_SnPhysicalPassport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'is_active': instance.isActive,
      'is_locked': instance.isLocked,
      'is_encrypted': instance.isEncrypted,
      'last_seen_at': instance.lastSeenAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'uid': instance.uid,
    };

_SnScanResult _$SnScanResultFromJson(Map<String, dynamic> json) =>
    _SnScanResult(
      id: json['id'] as String,
      account: json['account'] == null
          ? null
          : SnAccount.fromJson(json['account'] as Map<String, dynamic>),
      isFriend: json['is_friend'] as bool? ?? false,
      isClaimed: json['is_claimed'] as bool? ?? false,
      actions:
          (json['actions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$SnScanResultToJson(_SnScanResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'account': instance.account?.toJson(),
      'is_friend': instance.isFriend,
      'is_claimed': instance.isClaimed,
      'actions': instance.actions,
    };

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(authFactors)
final authFactorsProvider = AuthFactorsProvider._();

final class AuthFactorsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnAuthFactor>>,
          List<SnAuthFactor>,
          FutureOr<List<SnAuthFactor>>
        >
    with
        $FutureModifier<List<SnAuthFactor>>,
        $FutureProvider<List<SnAuthFactor>> {
  AuthFactorsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authFactorsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authFactorsHash();

  @$internal
  @override
  $FutureProviderElement<List<SnAuthFactor>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnAuthFactor>> create(Ref ref) {
    return authFactors(ref);
  }
}

String _$authFactorsHash() => r'3882d31687c327743f2dc6b8b246355551cb2031';

@ProviderFor(contactMethods)
final contactMethodsProvider = ContactMethodsProvider._();

final class ContactMethodsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnContactMethod>>,
          List<SnContactMethod>,
          FutureOr<List<SnContactMethod>>
        >
    with
        $FutureModifier<List<SnContactMethod>>,
        $FutureProvider<List<SnContactMethod>> {
  ContactMethodsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactMethodsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactMethodsHash();

  @$internal
  @override
  $FutureProviderElement<List<SnContactMethod>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnContactMethod>> create(Ref ref) {
    return contactMethods(ref);
  }
}

String _$contactMethodsHash() => r'e868046780acaa5f0b0ddb9bb413075103459b83';

@ProviderFor(accountConnections)
final accountConnectionsProvider = AccountConnectionsProvider._();

final class AccountConnectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnAccountConnection>>,
          List<SnAccountConnection>,
          FutureOr<List<SnAccountConnection>>
        >
    with
        $FutureModifier<List<SnAccountConnection>>,
        $FutureProvider<List<SnAccountConnection>> {
  AccountConnectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountConnectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountConnectionsHash();

  @$internal
  @override
  $FutureProviderElement<List<SnAccountConnection>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnAccountConnection>> create(Ref ref) {
    return accountConnections(ref);
  }
}

String _$accountConnectionsHash() =>
    r'c1e2816e0b1c705797ee668d37acb2f4190f189c';

@ProviderFor(publishingSettings)
final publishingSettingsProvider = PublishingSettingsProvider._();

final class PublishingSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SnPublishingSettings>,
          SnPublishingSettings,
          FutureOr<SnPublishingSettings>
        >
    with
        $FutureModifier<SnPublishingSettings>,
        $FutureProvider<SnPublishingSettings> {
  PublishingSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publishingSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publishingSettingsHash();

  @$internal
  @override
  $FutureProviderElement<SnPublishingSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SnPublishingSettings> create(Ref ref) {
    return publishingSettings(ref);
  }
}

String _$publishingSettingsHash() =>
    r'dea5c24b33860a0c7aaffdec39ee7e75dda44cdf';

@ProviderFor(notificationTopics)
final notificationTopicsProvider = NotificationTopicsProvider._();

final class NotificationTopicsProvider
    extends
        $FunctionalProvider<
          List<SnNotificationTopic>,
          List<SnNotificationTopic>,
          List<SnNotificationTopic>
        >
    with $Provider<List<SnNotificationTopic>> {
  NotificationTopicsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationTopicsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationTopicsHash();

  @$internal
  @override
  $ProviderElement<List<SnNotificationTopic>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SnNotificationTopic> create(Ref ref) {
    return notificationTopics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SnNotificationTopic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SnNotificationTopic>>(value),
    );
  }
}

String _$notificationTopicsHash() =>
    r'01c37ea9027162c4317f98c2e12578e7c2abb2df';

@ProviderFor(notificationPreferences)
final notificationPreferencesProvider = NotificationPreferencesProvider._();

final class NotificationPreferencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, SnNotificationPreferenceLevel>>,
          Map<String, SnNotificationPreferenceLevel>,
          FutureOr<Map<String, SnNotificationPreferenceLevel>>
        >
    with
        $FutureModifier<Map<String, SnNotificationPreferenceLevel>>,
        $FutureProvider<Map<String, SnNotificationPreferenceLevel>> {
  NotificationPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPreferencesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPreferencesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, SnNotificationPreferenceLevel>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, SnNotificationPreferenceLevel>> create(Ref ref) {
    return notificationPreferences(ref);
  }
}

String _$notificationPreferencesHash() =>
    r'fe6fd1e8f8947127fbbf3c18033375f4dccf3409';

@ProviderFor(notificationSubscriptions)
final notificationSubscriptionsProvider = NotificationSubscriptionsProvider._();

final class NotificationSubscriptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SnNotificationPushSubscription>>,
          List<SnNotificationPushSubscription>,
          FutureOr<List<SnNotificationPushSubscription>>
        >
    with
        $FutureModifier<List<SnNotificationPushSubscription>>,
        $FutureProvider<List<SnNotificationPushSubscription>> {
  NotificationSubscriptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSubscriptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSubscriptionsHash();

  @$internal
  @override
  $FutureProviderElement<List<SnNotificationPushSubscription>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SnNotificationPushSubscription>> create(Ref ref) {
    return notificationSubscriptions(ref);
  }
}

String _$notificationSubscriptionsHash() =>
    r'f0cdc4325e00bcdc44e78b725b808ab7a03a458f';

@ProviderFor(securityPreferencesMode)
final securityPreferencesModeProvider = SecurityPreferencesModeProvider._();

final class SecurityPreferencesModeProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  SecurityPreferencesModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'securityPreferencesModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$securityPreferencesModeHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return securityPreferencesMode(ref);
  }
}

String _$securityPreferencesModeHash() =>
    r'cf1e64da33e86fccae9fae21cf850c2689f8a778';

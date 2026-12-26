// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i75;
import 'package:flutter/foundation.dart' as _i79;
import 'package:island/accounts/screens/account_screen.dart' as _i4;
import 'package:island/accounts/screens/action_logs.dart' as _i8;
import 'package:island/accounts/screens/affiliation_detail.dart' as _i10;
import 'package:island/accounts/screens/affiliations.dart' as _i11;
import 'package:island/accounts/screens/calendar_event_detail_screen.dart'
    as _i17;
import 'package:island/accounts/screens/event_hub_screen.dart' as _i39;
import 'package:island/accounts/screens/leveling.dart' as _i47;
import 'package:island/accounts/screens/me/account_activation.dart' as _i2;
import 'package:island/accounts/screens/me/account_qr.dart' as _i6;
import 'package:island/accounts/screens/me/account_settings.dart' as _i7;
import 'package:island/accounts/screens/me/board_edit.dart' as _i3;
import 'package:island/accounts/screens/me/pulsar_manage.dart' as _i60;
import 'package:island/accounts/screens/profile.dart' as _i5;
import 'package:island/accounts/screens/progress.dart' as _i58;
import 'package:island/accounts/screens/punishments.dart' as _i61;
import 'package:island/accounts/screens/relationship.dart' as _i64;
import 'package:island/admin/screens/admin_screen.dart' as _i9;
import 'package:island/auth/captcha.dart' as _i19;
import 'package:island/auth/screens/authorize_screen.dart' as _i13;
import 'package:island/auth/screens/login.dart' as _i49;
import 'package:island/auth/screens/onboarding_screen.dart' as _i53;
import 'package:island/auth/screens/recovery_screen.dart' as _i62;
import 'package:island/auth/screens/register_screen.dart' as _i63;
import 'package:island/chat/screens/call_screen.dart' as _i18;
import 'package:island/chat/screens/chat_detail_screen.dart' as _i21;
import 'package:island/chat/screens/chat_list_screen.dart' as _i22;
import 'package:island/chat/screens/chat_room_screen.dart' as _i23;
import 'package:island/chat/screens/chat_room_storage_screen.dart' as _i24;
import 'package:island/chat/screens/chat_search_screen.dart' as _i65;
import 'package:island/chat/widgets/chat_room_form.dart' as _i37;
import 'package:island/community/screens/my_content_screen.dart' as _i50;
import 'package:island/community/screens/my_follow_screen.dart' as _i51;
import 'package:island/core/api/exam_api.dart' as _i80;
import 'package:island/core/navigation/tabs_screen.dart' as _i73;
import 'package:island/core/screens/not_found.dart' as _i52;
import 'package:island/creators/screens/domains/domain_manage.dart' as _i27;
import 'package:island/creators/screens/hub.dart' as _i28;
import 'package:island/creators/screens/posts/post_collections_manage.dart'
    as _i29;
import 'package:island/creators/screens/posts/post_manage_list.dart' as _i30;
import 'package:island/creators/screens/posts/tag_manage.dart' as _i34;
import 'package:island/creators/screens/publishers_form.dart' as _i38;
import 'package:island/creators/screens/stickers/pack_detail_screen.dart'
    as _i32;
import 'package:island/creators/screens/stickers/stickers.dart' as _i31;
import 'package:island/creators/screens/survey/survey_list.dart' as _i33;
import 'package:island/dashboard/screens/dash.dart' as _i35;
import 'package:island/discovery/screens/explore.dart' as _i44;
import 'package:island/discovery/screens/search.dart' as _i74;
import 'package:island/editor/screens/series_editor_screen.dart' as _i66;
import 'package:island/exam/screens/exam_attempt_screen.dart' as _i40;
import 'package:island/exam/screens/exam_result_screen.dart' as _i42;
import 'package:island/exam/screens/exam_screen.dart' as _i41;
import 'package:island/exam/screens/exam_trial_screen.dart' as _i43;
import 'package:island/files/screens/file_detail.dart' as _i45;
import 'package:island/files/screens/library_screen.dart' as _i48;
import 'package:island/hub/screens/hub_detail_screen.dart' as _i25;
import 'package:island/hub/screens/hub_screen.dart' as _i15;
import 'package:island/posts/models/compose.dart' as _i78;
import 'package:island/posts/screens/bookmarks.dart' as _i16;
import 'package:island/posts/screens/compose_article.dart' as _i12;
import 'package:island/posts/screens/compose_blog.dart' as _i14;
import 'package:island/posts/screens/compose_post.dart' as _i56;
import 'package:island/posts/screens/draft_box.dart' as _i36;
import 'package:island/posts/screens/post_categories_list.dart' as _i54;
import 'package:island/posts/screens/post_category_detail.dart' as _i55;
import 'package:island/posts/screens/post_detail.dart' as _i26;
import 'package:island/posts/screens/publisher_profile.dart' as _i59;
import 'package:island/posts/widgets/compose/post_shuffle.dart' as _i57;
import 'package:island/settings/screens/about.dart' as _i1;
import 'package:island/settings/screens/cf_ip_speed_test_screen.dart' as _i20;
import 'package:island/settings/screens/legal_document.dart' as _i46;
import 'package:island/settings/screens/settings.dart' as _i67;
import 'package:island/stickers/screens/pack_detail.dart' as _i68;
import 'package:island/stickers/screens/sticker_marketplace.dart' as _i69;
import 'package:island/surveys/screens/survey_editor.dart' as _i70;
import 'package:island/surveys/widgets/survey_feedback.dart' as _i71;
import 'package:island/surveys/widgets/survey_submit_page.dart' as _i72;
import 'package:material_ui/material_ui.dart' as _i76;
import 'package:solar_network_sdk/solar_network_sdk.dart' as _i77;

/// generated route for
/// [_i1.AboutScreen]
class AboutRoute extends _i75.PageRouteInfo<void> {
  const AboutRoute({List<_i75.PageRouteInfo>? children})
    : super(AboutRoute.name, initialChildren: children);

  static const String name = 'AboutRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i1.AboutScreen();
    },
  );
}

/// generated route for
/// [_i2.AccountActivationScreen]
class AccountActivationRoute extends _i75.PageRouteInfo<void> {
  const AccountActivationRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountActivationRoute.name, initialChildren: children);

  static const String name = 'AccountActivationRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i2.AccountActivationScreen();
    },
  );
}

/// generated route for
/// [_i3.AccountBoardEditScreen]
class AccountBoardEditRoute extends _i75.PageRouteInfo<void> {
  const AccountBoardEditRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountBoardEditRoute.name, initialChildren: children);

  static const String name = 'AccountBoardEditRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i3.AccountBoardEditScreen();
    },
  );
}

/// generated route for
/// [_i4.AccountListScreen]
class AccountListRoute extends _i75.PageRouteInfo<void> {
  const AccountListRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountListRoute.name, initialChildren: children);

  static const String name = 'AccountListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i4.AccountListScreen();
    },
  );
}

/// generated route for
/// [_i5.AccountProfileScreen]
class AccountProfileRoute extends _i75.PageRouteInfo<AccountProfileRouteArgs> {
  AccountProfileRoute({
    _i76.Key? key,
    required String name,
    String? id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         AccountProfileRoute.name,
         args: AccountProfileRouteArgs(key: key, name: name, id: id),
         rawPathParams: {'name': name},
         rawQueryParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'AccountProfileRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AccountProfileRouteArgs>(
        orElse: () => AccountProfileRouteArgs(
          name: pathParams.getString('name'),
          id: queryParams.optString('id'),
        ),
      );
      return _i5.AccountProfileScreen(
        key: args.key,
        name: args.name,
        id: args.id,
      );
    },
  );
}

class AccountProfileRouteArgs {
  const AccountProfileRouteArgs({this.key, required this.name, this.id});

  final _i76.Key? key;

  final String name;

  final String? id;

  @override
  String toString() {
    return 'AccountProfileRouteArgs{key: $key, name: $name, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AccountProfileRouteArgs) return false;
    return key == other.key && name == other.name && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ name.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i6.AccountQrScreen]
class AccountQrRoute extends _i75.PageRouteInfo<void> {
  const AccountQrRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountQrRoute.name, initialChildren: children);

  static const String name = 'AccountQrRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i6.AccountQrScreen();
    },
  );
}

/// generated route for
/// [_i4.AccountScreen]
class AccountRoute extends _i75.PageRouteInfo<void> {
  const AccountRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountRoute.name, initialChildren: children);

  static const String name = 'AccountRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i4.AccountScreen();
    },
  );
}

/// generated route for
/// [_i7.AccountSettingsScreen]
class AccountSettingsRoute extends _i75.PageRouteInfo<void> {
  const AccountSettingsRoute({List<_i75.PageRouteInfo>? children})
    : super(AccountSettingsRoute.name, initialChildren: children);

  static const String name = 'AccountSettingsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i7.AccountSettingsScreen();
    },
  );
}

/// generated route for
/// [_i8.ActionLogsScreen]
class ActionLogsRoute extends _i75.PageRouteInfo<void> {
  const ActionLogsRoute({List<_i75.PageRouteInfo>? children})
    : super(ActionLogsRoute.name, initialChildren: children);

  static const String name = 'ActionLogsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i8.ActionLogsScreen();
    },
  );
}

/// generated route for
/// [_i9.AdminScreen]
class AdminRoute extends _i75.PageRouteInfo<void> {
  const AdminRoute({List<_i75.PageRouteInfo>? children})
    : super(AdminRoute.name, initialChildren: children);

  static const String name = 'AdminRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i9.AdminScreen();
    },
  );
}

/// generated route for
/// [_i10.AffiliationDetailScreen]
class AffiliationDetailRoute
    extends _i75.PageRouteInfo<AffiliationDetailRouteArgs> {
  AffiliationDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         AffiliationDetailRoute.name,
         args: AffiliationDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'AffiliationDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AffiliationDetailRouteArgs>(
        orElse: () =>
            AffiliationDetailRouteArgs(id: pathParams.getString('id')),
      );
      return _i10.AffiliationDetailScreen(key: args.key, id: args.id);
    },
  );
}

class AffiliationDetailRouteArgs {
  const AffiliationDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'AffiliationDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AffiliationDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i11.AffiliationScreen]
class AffiliationRoute extends _i75.PageRouteInfo<void> {
  const AffiliationRoute({List<_i75.PageRouteInfo>? children})
    : super(AffiliationRoute.name, initialChildren: children);

  static const String name = 'AffiliationRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i11.AffiliationScreen();
    },
  );
}

/// generated route for
/// [_i12.ArticleComposeScreen]
class ArticleComposeRoute extends _i75.PageRouteInfo<ArticleComposeRouteArgs> {
  ArticleComposeRoute({
    _i76.Key? key,
    _i77.SnPost? originalPost,
    _i78.PostComposeInitialState? initialState,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ArticleComposeRoute.name,
         args: ArticleComposeRouteArgs(
           key: key,
           originalPost: originalPost,
           initialState: initialState,
         ),
         initialChildren: children,
       );

  static const String name = 'ArticleComposeRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ArticleComposeRouteArgs>(
        orElse: () => const ArticleComposeRouteArgs(),
      );
      return _i12.ArticleComposeScreen(
        key: args.key,
        originalPost: args.originalPost,
        initialState: args.initialState,
      );
    },
  );
}

class ArticleComposeRouteArgs {
  const ArticleComposeRouteArgs({
    this.key,
    this.originalPost,
    this.initialState,
  });

  final _i76.Key? key;

  final _i77.SnPost? originalPost;

  final _i78.PostComposeInitialState? initialState;

  @override
  String toString() {
    return 'ArticleComposeRouteArgs{key: $key, originalPost: $originalPost, initialState: $initialState}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ArticleComposeRouteArgs) return false;
    return key == other.key &&
        originalPost == other.originalPost &&
        initialState == other.initialState;
  }

  @override
  int get hashCode =>
      key.hashCode ^ originalPost.hashCode ^ initialState.hashCode;
}

/// generated route for
/// [_i12.ArticleEditScreen]
class ArticleEditRoute extends _i75.PageRouteInfo<ArticleEditRouteArgs> {
  ArticleEditRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ArticleEditRoute.name,
         args: ArticleEditRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'ArticleEditRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ArticleEditRouteArgs>(
        orElse: () => ArticleEditRouteArgs(id: pathParams.getString('id')),
      );
      return _i12.ArticleEditScreen(key: args.key, id: args.id);
    },
  );
}

class ArticleEditRouteArgs {
  const ArticleEditRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'ArticleEditRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ArticleEditRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i13.AuthorizeScreen]
class AuthorizeRoute extends _i75.PageRouteInfo<AuthorizeRouteArgs> {
  AuthorizeRoute({
    _i76.Key? key,
    String? clientId,
    String? redirectUri,
    String? scope,
    String? state,
    String? responseType,
    String? codeChallenge,
    String? codeChallengeMethod,
    String? userCode,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         AuthorizeRoute.name,
         args: AuthorizeRouteArgs(
           key: key,
           clientId: clientId,
           redirectUri: redirectUri,
           scope: scope,
           state: state,
           responseType: responseType,
           codeChallenge: codeChallenge,
           codeChallengeMethod: codeChallengeMethod,
           userCode: userCode,
         ),
         initialChildren: children,
       );

  static const String name = 'AuthorizeRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AuthorizeRouteArgs>(
        orElse: () => const AuthorizeRouteArgs(),
      );
      return _i13.AuthorizeScreen(
        key: args.key,
        clientId: args.clientId,
        redirectUri: args.redirectUri,
        scope: args.scope,
        state: args.state,
        responseType: args.responseType,
        codeChallenge: args.codeChallenge,
        codeChallengeMethod: args.codeChallengeMethod,
        userCode: args.userCode,
      );
    },
  );
}

class AuthorizeRouteArgs {
  const AuthorizeRouteArgs({
    this.key,
    this.clientId,
    this.redirectUri,
    this.scope,
    this.state,
    this.responseType,
    this.codeChallenge,
    this.codeChallengeMethod,
    this.userCode,
  });

  final _i76.Key? key;

  final String? clientId;

  final String? redirectUri;

  final String? scope;

  final String? state;

  final String? responseType;

  final String? codeChallenge;

  final String? codeChallengeMethod;

  final String? userCode;

  @override
  String toString() {
    return 'AuthorizeRouteArgs{key: $key, clientId: $clientId, redirectUri: $redirectUri, scope: $scope, state: $state, responseType: $responseType, codeChallenge: $codeChallenge, codeChallengeMethod: $codeChallengeMethod, userCode: $userCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AuthorizeRouteArgs) return false;
    return key == other.key &&
        clientId == other.clientId &&
        redirectUri == other.redirectUri &&
        scope == other.scope &&
        state == other.state &&
        responseType == other.responseType &&
        codeChallenge == other.codeChallenge &&
        codeChallengeMethod == other.codeChallengeMethod &&
        userCode == other.userCode;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      clientId.hashCode ^
      redirectUri.hashCode ^
      scope.hashCode ^
      state.hashCode ^
      responseType.hashCode ^
      codeChallenge.hashCode ^
      codeChallengeMethod.hashCode ^
      userCode.hashCode;
}

/// generated route for
/// [_i14.BlogComposeScreen]
class BlogComposeRoute extends _i75.PageRouteInfo<BlogComposeRouteArgs> {
  BlogComposeRoute({
    _i76.Key? key,
    _i77.SnPost? originalPost,
    _i78.PostComposeInitialState? initialState,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         BlogComposeRoute.name,
         args: BlogComposeRouteArgs(
           key: key,
           originalPost: originalPost,
           initialState: initialState,
         ),
         initialChildren: children,
       );

  static const String name = 'BlogComposeRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BlogComposeRouteArgs>(
        orElse: () => const BlogComposeRouteArgs(),
      );
      return _i14.BlogComposeScreen(
        key: args.key,
        originalPost: args.originalPost,
        initialState: args.initialState,
      );
    },
  );
}

class BlogComposeRouteArgs {
  const BlogComposeRouteArgs({this.key, this.originalPost, this.initialState});

  final _i76.Key? key;

  final _i77.SnPost? originalPost;

  final _i78.PostComposeInitialState? initialState;

  @override
  String toString() {
    return 'BlogComposeRouteArgs{key: $key, originalPost: $originalPost, initialState: $initialState}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BlogComposeRouteArgs) return false;
    return key == other.key &&
        originalPost == other.originalPost &&
        initialState == other.initialState;
  }

  @override
  int get hashCode =>
      key.hashCode ^ originalPost.hashCode ^ initialState.hashCode;
}

/// generated route for
/// [_i14.BlogEditScreen]
class BlogEditRoute extends _i75.PageRouteInfo<BlogEditRouteArgs> {
  BlogEditRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         BlogEditRoute.name,
         args: BlogEditRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'BlogEditRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<BlogEditRouteArgs>(
        orElse: () => BlogEditRouteArgs(id: pathParams.getString('id')),
      );
      return _i14.BlogEditScreen(key: args.key, id: args.id);
    },
  );
}

class BlogEditRouteArgs {
  const BlogEditRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'BlogEditRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BlogEditRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i15.BoardDetailScreen]
class BoardDetailRoute extends _i75.PageRouteInfo<BoardDetailRouteArgs> {
  BoardDetailRoute({
    _i76.Key? key,
    required String id,
    String? title = '',
    List<_i75.PageRouteInfo>? children,
  }) : super(
         BoardDetailRoute.name,
         args: BoardDetailRouteArgs(key: key, id: id, title: title),
         initialChildren: children,
       );

  static const String name = 'BoardDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BoardDetailRouteArgs>();
      return _i15.BoardDetailScreen(
        key: args.key,
        id: args.id,
        title: args.title,
      );
    },
  );
}

class BoardDetailRouteArgs {
  const BoardDetailRouteArgs({this.key, required this.id, this.title = ''});

  final _i76.Key? key;

  final String id;

  final String? title;

  @override
  String toString() {
    return 'BoardDetailRouteArgs{key: $key, id: $id, title: $title}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BoardDetailRouteArgs) return false;
    return key == other.key && id == other.id && title == other.title;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode ^ title.hashCode;
}

/// generated route for
/// [_i16.BookmarksScreen]
class BookmarksRoute extends _i75.PageRouteInfo<void> {
  const BookmarksRoute({List<_i75.PageRouteInfo>? children})
    : super(BookmarksRoute.name, initialChildren: children);

  static const String name = 'BookmarksRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i16.BookmarksScreen();
    },
  );
}

/// generated route for
/// [_i17.CalendarEventDetailScreen]
class CalendarEventDetailRoute
    extends _i75.PageRouteInfo<CalendarEventDetailRouteArgs> {
  CalendarEventDetailRoute({
    _i76.Key? key,
    required String username,
    required String eventId,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CalendarEventDetailRoute.name,
         args: CalendarEventDetailRouteArgs(
           key: key,
           username: username,
           eventId: eventId,
         ),
         rawPathParams: {'name': username, 'id': eventId},
         initialChildren: children,
       );

  static const String name = 'CalendarEventDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CalendarEventDetailRouteArgs>(
        orElse: () => CalendarEventDetailRouteArgs(
          username: pathParams.getString('name'),
          eventId: pathParams.getString('id'),
        ),
      );
      return _i17.CalendarEventDetailScreen(
        key: args.key,
        username: args.username,
        eventId: args.eventId,
      );
    },
  );
}

class CalendarEventDetailRouteArgs {
  const CalendarEventDetailRouteArgs({
    this.key,
    required this.username,
    required this.eventId,
  });

  final _i76.Key? key;

  final String username;

  final String eventId;

  @override
  String toString() {
    return 'CalendarEventDetailRouteArgs{key: $key, username: $username, eventId: $eventId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CalendarEventDetailRouteArgs) return false;
    return key == other.key &&
        username == other.username &&
        eventId == other.eventId;
  }

  @override
  int get hashCode => key.hashCode ^ username.hashCode ^ eventId.hashCode;
}

/// generated route for
/// [_i18.CallScreen]
class CallRoute extends _i75.PageRouteInfo<CallRouteArgs> {
  CallRoute({
    _i76.Key? key,
    required _i77.SnChatRoom room,
    bool cameraEnabled = false,
    bool microphoneEnabled = true,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CallRoute.name,
         args: CallRouteArgs(
           key: key,
           room: room,
           cameraEnabled: cameraEnabled,
           microphoneEnabled: microphoneEnabled,
         ),
         initialChildren: children,
       );

  static const String name = 'CallRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CallRouteArgs>();
      return _i18.CallScreen(
        key: args.key,
        room: args.room,
        cameraEnabled: args.cameraEnabled,
        microphoneEnabled: args.microphoneEnabled,
      );
    },
  );
}

class CallRouteArgs {
  const CallRouteArgs({
    this.key,
    required this.room,
    this.cameraEnabled = false,
    this.microphoneEnabled = true,
  });

  final _i76.Key? key;

  final _i77.SnChatRoom room;

  final bool cameraEnabled;

  final bool microphoneEnabled;

  @override
  String toString() {
    return 'CallRouteArgs{key: $key, room: $room, cameraEnabled: $cameraEnabled, microphoneEnabled: $microphoneEnabled}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CallRouteArgs) return false;
    return key == other.key &&
        room == other.room &&
        cameraEnabled == other.cameraEnabled &&
        microphoneEnabled == other.microphoneEnabled;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      room.hashCode ^
      cameraEnabled.hashCode ^
      microphoneEnabled.hashCode;
}

/// generated route for
/// [_i19.CaptchaScreen]
class CaptchaRoute extends _i75.PageRouteInfo<void> {
  const CaptchaRoute({List<_i75.PageRouteInfo>? children})
    : super(CaptchaRoute.name, initialChildren: children);

  static const String name = 'CaptchaRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i19.CaptchaScreen();
    },
  );
}

/// generated route for
/// [_i20.CfIpSpeedTestScreen]
class CfIpSpeedTestRoute extends _i75.PageRouteInfo<void> {
  const CfIpSpeedTestRoute({List<_i75.PageRouteInfo>? children})
    : super(CfIpSpeedTestRoute.name, initialChildren: children);

  static const String name = 'CfIpSpeedTestRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i20.CfIpSpeedTestScreen();
    },
  );
}

/// generated route for
/// [_i21.ChatDetailScreen]
class ChatDetailRoute extends _i75.PageRouteInfo<ChatDetailRouteArgs> {
  ChatDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ChatDetailRoute.name,
         args: ChatDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'ChatDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ChatDetailRouteArgs>(
        orElse: () => ChatDetailRouteArgs(id: pathParams.getString('id')),
      );
      return _i21.ChatDetailScreen(key: args.key, id: args.id);
    },
  );
}

class ChatDetailRouteArgs {
  const ChatDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'ChatDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ChatDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i22.ChatListScreen]
class ChatListRoute extends _i75.PageRouteInfo<void> {
  const ChatListRoute({List<_i75.PageRouteInfo>? children})
    : super(ChatListRoute.name, initialChildren: children);

  static const String name = 'ChatListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i22.ChatListScreen();
    },
  );
}

/// generated route for
/// [_i23.ChatRoomScreen]
class ChatRoomRoute extends _i75.PageRouteInfo<ChatRoomRouteArgs> {
  ChatRoomRoute({
    _i79.Key? key,
    required String id,
    String? initialMessageId,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ChatRoomRoute.name,
         args: ChatRoomRouteArgs(
           key: key,
           id: id,
           initialMessageId: initialMessageId,
         ),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'ChatRoomRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ChatRoomRouteArgs>(
        orElse: () => ChatRoomRouteArgs(id: pathParams.getString('id')),
      );
      return _i23.ChatRoomScreen(
        key: args.key,
        id: args.id,
        initialMessageId: args.initialMessageId,
      );
    },
  );
}

class ChatRoomRouteArgs {
  const ChatRoomRouteArgs({this.key, required this.id, this.initialMessageId});

  final _i79.Key? key;

  final String id;

  final String? initialMessageId;

  @override
  String toString() {
    return 'ChatRoomRouteArgs{key: $key, id: $id, initialMessageId: $initialMessageId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ChatRoomRouteArgs) return false;
    return key == other.key &&
        id == other.id &&
        initialMessageId == other.initialMessageId;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode ^ initialMessageId.hashCode;
}

/// generated route for
/// [_i24.ChatRoomStorageScreen]
class ChatRoomStorageRoute extends _i75.PageRouteInfo<void> {
  const ChatRoomStorageRoute({List<_i75.PageRouteInfo>? children})
    : super(ChatRoomStorageRoute.name, initialChildren: children);

  static const String name = 'ChatRoomStorageRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i24.ChatRoomStorageScreen();
    },
  );
}

/// generated route for
/// [_i22.ChatScreen]
class ChatRoute extends _i75.PageRouteInfo<void> {
  const ChatRoute({List<_i75.PageRouteInfo>? children})
    : super(ChatRoute.name, initialChildren: children);

  static const String name = 'ChatRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i22.ChatScreen();
    },
  );
}

/// generated route for
/// [_i25.ColumnDetailScreen]
class ColumnDetailRoute extends _i75.PageRouteInfo<ColumnDetailRouteArgs> {
  ColumnDetailRoute({
    _i76.Key? key,
    required String id,
    String? title,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ColumnDetailRoute.name,
         args: ColumnDetailRouteArgs(key: key, id: id, title: title),
         initialChildren: children,
       );

  static const String name = 'ColumnDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ColumnDetailRouteArgs>();
      return _i25.ColumnDetailScreen(
        key: args.key,
        id: args.id,
        title: args.title,
      );
    },
  );
}

class ColumnDetailRouteArgs {
  const ColumnDetailRouteArgs({this.key, required this.id, this.title});

  final _i76.Key? key;

  final String id;

  final String? title;

  @override
  String toString() {
    return 'ColumnDetailRouteArgs{key: $key, id: $id, title: $title}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ColumnDetailRouteArgs) return false;
    return key == other.key && id == other.id && title == other.title;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode ^ title.hashCode;
}

/// generated route for
/// [_i26.ContentDetailScreen]
class ContentDetailRoute extends _i75.PageRouteInfo<ContentDetailRouteArgs> {
  ContentDetailRoute({
    _i79.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ContentDetailRoute.name,
         args: ContentDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'ContentDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ContentDetailRouteArgs>(
        orElse: () => ContentDetailRouteArgs(id: pathParams.getString('id')),
      );
      return _i26.ContentDetailScreen(key: args.key, id: args.id);
    },
  );
}

class ContentDetailRouteArgs {
  const ContentDetailRouteArgs({this.key, required this.id});

  final _i79.Key? key;

  final String id;

  @override
  String toString() {
    return 'ContentDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ContentDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i27.CreatorDomainManageScreen]
class CreatorDomainManageRoute
    extends _i75.PageRouteInfo<CreatorDomainManageRouteArgs> {
  CreatorDomainManageRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorDomainManageRoute.name,
         args: CreatorDomainManageRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorDomainManageRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorDomainManageRouteArgs>(
        orElse: () => CreatorDomainManageRouteArgs(
          pubName: pathParams.getString('pubName'),
        ),
      );
      return _i27.CreatorDomainManageScreen(
        key: args.key,
        pubName: args.pubName,
      );
    },
  );
}

class CreatorDomainManageRouteArgs {
  const CreatorDomainManageRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorDomainManageRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorDomainManageRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i28.CreatorHubListScreen]
class CreatorHubListRoute extends _i75.PageRouteInfo<void> {
  const CreatorHubListRoute({List<_i75.PageRouteInfo>? children})
    : super(CreatorHubListRoute.name, initialChildren: children);

  static const String name = 'CreatorHubListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i28.CreatorHubListScreen();
    },
  );
}

/// generated route for
/// [_i28.CreatorHubScreen]
class CreatorHubRoute extends _i75.PageRouteInfo<void> {
  const CreatorHubRoute({List<_i75.PageRouteInfo>? children})
    : super(CreatorHubRoute.name, initialChildren: children);

  static const String name = 'CreatorHubRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i28.CreatorHubScreen();
    },
  );
}

/// generated route for
/// [_i29.CreatorPostCollectionsScreen]
class CreatorPostCollectionsRoute
    extends _i75.PageRouteInfo<CreatorPostCollectionsRouteArgs> {
  CreatorPostCollectionsRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorPostCollectionsRoute.name,
         args: CreatorPostCollectionsRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorPostCollectionsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorPostCollectionsRouteArgs>(
        orElse: () => CreatorPostCollectionsRouteArgs(
          pubName: pathParams.getString('pubName'),
        ),
      );
      return _i29.CreatorPostCollectionsScreen(
        key: args.key,
        pubName: args.pubName,
      );
    },
  );
}

class CreatorPostCollectionsRouteArgs {
  const CreatorPostCollectionsRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorPostCollectionsRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorPostCollectionsRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i30.CreatorPostListScreen]
class CreatorPostListRoute
    extends _i75.PageRouteInfo<CreatorPostListRouteArgs> {
  CreatorPostListRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorPostListRoute.name,
         args: CreatorPostListRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorPostListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorPostListRouteArgs>(
        orElse: () =>
            CreatorPostListRouteArgs(pubName: pathParams.getString('pubName')),
      );
      return _i30.CreatorPostListScreen(key: args.key, pubName: args.pubName);
    },
  );
}

class CreatorPostListRouteArgs {
  const CreatorPostListRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorPostListRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorPostListRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i30.CreatorPostManageDetailScreen]
class CreatorPostManageDetailRoute
    extends _i75.PageRouteInfo<CreatorPostManageDetailRouteArgs> {
  CreatorPostManageDetailRoute({
    _i76.Key? key,
    required String pubName,
    required String postId,
    _i77.SnPost? initialPost,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorPostManageDetailRoute.name,
         args: CreatorPostManageDetailRouteArgs(
           key: key,
           pubName: pubName,
           postId: postId,
           initialPost: initialPost,
         ),
         rawPathParams: {'pubName': pubName, 'postId': postId},
         initialChildren: children,
       );

  static const String name = 'CreatorPostManageDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorPostManageDetailRouteArgs>(
        orElse: () => CreatorPostManageDetailRouteArgs(
          pubName: pathParams.getString('pubName'),
          postId: pathParams.getString('postId'),
        ),
      );
      return _i30.CreatorPostManageDetailScreen(
        key: args.key,
        pubName: args.pubName,
        postId: args.postId,
        initialPost: args.initialPost,
      );
    },
  );
}

class CreatorPostManageDetailRouteArgs {
  const CreatorPostManageDetailRouteArgs({
    this.key,
    required this.pubName,
    required this.postId,
    this.initialPost,
  });

  final _i76.Key? key;

  final String pubName;

  final String postId;

  final _i77.SnPost? initialPost;

  @override
  String toString() {
    return 'CreatorPostManageDetailRouteArgs{key: $key, pubName: $pubName, postId: $postId, initialPost: $initialPost}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorPostManageDetailRouteArgs) return false;
    return key == other.key &&
        pubName == other.pubName &&
        postId == other.postId &&
        initialPost == other.initialPost;
  }

  @override
  int get hashCode =>
      key.hashCode ^ pubName.hashCode ^ postId.hashCode ^ initialPost.hashCode;
}

/// generated route for
/// [_i31.CreatorStickerListScreen]
class CreatorStickerListRoute
    extends _i75.PageRouteInfo<CreatorStickerListRouteArgs> {
  CreatorStickerListRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorStickerListRoute.name,
         args: CreatorStickerListRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorStickerListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorStickerListRouteArgs>(
        orElse: () => CreatorStickerListRouteArgs(
          pubName: pathParams.getString('pubName'),
        ),
      );
      return _i31.CreatorStickerListScreen(
        key: args.key,
        pubName: args.pubName,
      );
    },
  );
}

class CreatorStickerListRouteArgs {
  const CreatorStickerListRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorStickerListRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorStickerListRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i32.CreatorStickerPackDetailScreen]
class CreatorStickerPackDetailRoute
    extends _i75.PageRouteInfo<CreatorStickerPackDetailRouteArgs> {
  CreatorStickerPackDetailRoute({
    _i76.Key? key,
    required String packId,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorStickerPackDetailRoute.name,
         args: CreatorStickerPackDetailRouteArgs(
           key: key,
           packId: packId,
           pubName: pubName,
         ),
         rawPathParams: {'packId': packId, 'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorStickerPackDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorStickerPackDetailRouteArgs>(
        orElse: () => CreatorStickerPackDetailRouteArgs(
          packId: pathParams.getString('packId'),
          pubName: pathParams.getString('pubName'),
        ),
      );
      return _i32.CreatorStickerPackDetailScreen(
        key: args.key,
        packId: args.packId,
        pubName: args.pubName,
      );
    },
  );
}

class CreatorStickerPackDetailRouteArgs {
  const CreatorStickerPackDetailRouteArgs({
    this.key,
    required this.packId,
    required this.pubName,
  });

  final _i76.Key? key;

  final String packId;

  final String pubName;

  @override
  String toString() {
    return 'CreatorStickerPackDetailRouteArgs{key: $key, packId: $packId, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorStickerPackDetailRouteArgs) return false;
    return key == other.key &&
        packId == other.packId &&
        pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ packId.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i33.CreatorSurveyListScreen]
class CreatorSurveyListRoute
    extends _i75.PageRouteInfo<CreatorSurveyListRouteArgs> {
  CreatorSurveyListRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorSurveyListRoute.name,
         args: CreatorSurveyListRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorSurveyListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorSurveyListRouteArgs>(
        orElse: () => CreatorSurveyListRouteArgs(
          pubName: pathParams.getString('pubName'),
        ),
      );
      return _i33.CreatorSurveyListScreen(key: args.key, pubName: args.pubName);
    },
  );
}

class CreatorSurveyListRouteArgs {
  const CreatorSurveyListRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorSurveyListRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorSurveyListRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i34.CreatorTagManageScreen]
class CreatorTagManageRoute
    extends _i75.PageRouteInfo<CreatorTagManageRouteArgs> {
  CreatorTagManageRoute({
    _i76.Key? key,
    required String pubName,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         CreatorTagManageRoute.name,
         args: CreatorTagManageRouteArgs(key: key, pubName: pubName),
         rawPathParams: {'pubName': pubName},
         initialChildren: children,
       );

  static const String name = 'CreatorTagManageRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<CreatorTagManageRouteArgs>(
        orElse: () =>
            CreatorTagManageRouteArgs(pubName: pathParams.getString('pubName')),
      );
      return _i34.CreatorTagManageScreen(key: args.key, pubName: args.pubName);
    },
  );
}

class CreatorTagManageRouteArgs {
  const CreatorTagManageRouteArgs({this.key, required this.pubName});

  final _i76.Key? key;

  final String pubName;

  @override
  String toString() {
    return 'CreatorTagManageRouteArgs{key: $key, pubName: $pubName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatorTagManageRouteArgs) return false;
    return key == other.key && pubName == other.pubName;
  }

  @override
  int get hashCode => key.hashCode ^ pubName.hashCode;
}

/// generated route for
/// [_i35.DashboardScreen]
class DashboardRoute extends _i75.PageRouteInfo<void> {
  const DashboardRoute({List<_i75.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i35.DashboardScreen();
    },
  );
}

/// generated route for
/// [_i36.DraftBoxScreen]
class DraftBoxRoute extends _i75.PageRouteInfo<void> {
  const DraftBoxRoute({List<_i75.PageRouteInfo>? children})
    : super(DraftBoxRoute.name, initialChildren: children);

  static const String name = 'DraftBoxRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i36.DraftBoxScreen();
    },
  );
}

/// generated route for
/// [_i37.EditChatScreen]
class EditChatRoute extends _i75.PageRouteInfo<EditChatRouteArgs> {
  EditChatRoute({_i76.Key? key, String? id, List<_i75.PageRouteInfo>? children})
    : super(
        EditChatRoute.name,
        args: EditChatRouteArgs(key: key, id: id),
        initialChildren: children,
      );

  static const String name = 'EditChatRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EditChatRouteArgs>(
        orElse: () => const EditChatRouteArgs(),
      );
      return _i37.EditChatScreen(key: args.key, id: args.id);
    },
  );
}

class EditChatRouteArgs {
  const EditChatRouteArgs({this.key, this.id});

  final _i76.Key? key;

  final String? id;

  @override
  String toString() {
    return 'EditChatRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditChatRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i38.EditPublisherScreen]
class EditPublisherRoute extends _i75.PageRouteInfo<EditPublisherRouteArgs> {
  EditPublisherRoute({
    _i76.Key? key,
    String? name,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         EditPublisherRoute.name,
         args: EditPublisherRouteArgs(key: key, name: name),
         initialChildren: children,
       );

  static const String name = 'EditPublisherRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EditPublisherRouteArgs>(
        orElse: () => const EditPublisherRouteArgs(),
      );
      return _i38.EditPublisherScreen(key: args.key, name: args.name);
    },
  );
}

class EditPublisherRouteArgs {
  const EditPublisherRouteArgs({this.key, this.name});

  final _i76.Key? key;

  final String? name;

  @override
  String toString() {
    return 'EditPublisherRouteArgs{key: $key, name: $name}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditPublisherRouteArgs) return false;
    return key == other.key && name == other.name;
  }

  @override
  int get hashCode => key.hashCode ^ name.hashCode;
}

/// generated route for
/// [_i39.EventHubScreen]
class EventHubRoute extends _i75.PageRouteInfo<EventHubRouteArgs> {
  EventHubRoute({
    _i76.Key? key,
    required String name,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         EventHubRoute.name,
         args: EventHubRouteArgs(key: key, name: name),
         rawPathParams: {'name': name},
         initialChildren: children,
       );

  static const String name = 'EventHubRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EventHubRouteArgs>(
        orElse: () => EventHubRouteArgs(name: pathParams.getString('name')),
      );
      return _i39.EventHubScreen(key: args.key, name: args.name);
    },
  );
}

class EventHubRouteArgs {
  const EventHubRouteArgs({this.key, required this.name});

  final _i76.Key? key;

  final String name;

  @override
  String toString() {
    return 'EventHubRouteArgs{key: $key, name: $name}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventHubRouteArgs) return false;
    return key == other.key && name == other.name;
  }

  @override
  int get hashCode => key.hashCode ^ name.hashCode;
}

/// generated route for
/// [_i40.ExamAttemptScreen]
class ExamAttemptRoute extends _i75.PageRouteInfo<ExamAttemptRouteArgs> {
  ExamAttemptRoute({
    _i76.Key? key,
    required _i80.ExamAttempt attempt,
    String? title,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ExamAttemptRoute.name,
         args: ExamAttemptRouteArgs(key: key, attempt: attempt, title: title),
         initialChildren: children,
       );

  static const String name = 'ExamAttemptRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ExamAttemptRouteArgs>();
      return _i40.ExamAttemptScreen(
        key: args.key,
        attempt: args.attempt,
        title: args.title,
      );
    },
  );
}

class ExamAttemptRouteArgs {
  const ExamAttemptRouteArgs({this.key, required this.attempt, this.title});

  final _i76.Key? key;

  final _i80.ExamAttempt attempt;

  final String? title;

  @override
  String toString() {
    return 'ExamAttemptRouteArgs{key: $key, attempt: $attempt, title: $title}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExamAttemptRouteArgs) return false;
    return key == other.key && attempt == other.attempt && title == other.title;
  }

  @override
  int get hashCode => key.hashCode ^ attempt.hashCode ^ title.hashCode;
}

/// generated route for
/// [_i41.ExamDetailScreen]
class ExamDetailRoute extends _i75.PageRouteInfo<ExamDetailRouteArgs> {
  ExamDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ExamDetailRoute.name,
         args: ExamDetailRouteArgs(key: key, id: id),
         initialChildren: children,
       );

  static const String name = 'ExamDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ExamDetailRouteArgs>();
      return _i41.ExamDetailScreen(key: args.key, id: args.id);
    },
  );
}

class ExamDetailRouteArgs {
  const ExamDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'ExamDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExamDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i41.ExamHallScreen]
class ExamHallRoute extends _i75.PageRouteInfo<void> {
  const ExamHallRoute({List<_i75.PageRouteInfo>? children})
    : super(ExamHallRoute.name, initialChildren: children);

  static const String name = 'ExamHallRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i41.ExamHallScreen();
    },
  );
}

/// generated route for
/// [_i42.ExamResultScreen]
class ExamResultRoute extends _i75.PageRouteInfo<ExamResultRouteArgs> {
  ExamResultRoute({
    _i76.Key? key,
    required String attemptId,
    _i80.ExamResult? summary,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ExamResultRoute.name,
         args: ExamResultRouteArgs(
           key: key,
           attemptId: attemptId,
           summary: summary,
         ),
         initialChildren: children,
       );

  static const String name = 'ExamResultRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ExamResultRouteArgs>();
      return _i42.ExamResultScreen(
        key: args.key,
        attemptId: args.attemptId,
        summary: args.summary,
      );
    },
  );
}

class ExamResultRouteArgs {
  const ExamResultRouteArgs({this.key, required this.attemptId, this.summary});

  final _i76.Key? key;

  final String attemptId;

  final _i80.ExamResult? summary;

  @override
  String toString() {
    return 'ExamResultRouteArgs{key: $key, attemptId: $attemptId, summary: $summary}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExamResultRouteArgs) return false;
    return key == other.key &&
        attemptId == other.attemptId &&
        summary == other.summary;
  }

  @override
  int get hashCode => key.hashCode ^ attemptId.hashCode ^ summary.hashCode;
}

/// generated route for
/// [_i43.ExamTrialScreen]
class ExamTrialRoute extends _i75.PageRouteInfo<ExamTrialRouteArgs> {
  ExamTrialRoute({
    _i76.Key? key,
    required String trialKey,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ExamTrialRoute.name,
         args: ExamTrialRouteArgs(key: key, trialKey: trialKey),
         initialChildren: children,
       );

  static const String name = 'ExamTrialRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ExamTrialRouteArgs>();
      return _i43.ExamTrialScreen(key: args.key, trialKey: args.trialKey);
    },
  );
}

class ExamTrialRouteArgs {
  const ExamTrialRouteArgs({this.key, required this.trialKey});

  final _i76.Key? key;

  final String trialKey;

  @override
  String toString() {
    return 'ExamTrialRouteArgs{key: $key, trialKey: $trialKey}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExamTrialRouteArgs) return false;
    return key == other.key && trialKey == other.trialKey;
  }

  @override
  int get hashCode => key.hashCode ^ trialKey.hashCode;
}

/// generated route for
/// [_i44.ExploreScreen]
class ExploreRoute extends _i75.PageRouteInfo<void> {
  const ExploreRoute({List<_i75.PageRouteInfo>? children})
    : super(ExploreRoute.name, initialChildren: children);

  static const String name = 'ExploreRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i44.ExploreScreen();
    },
  );
}

/// generated route for
/// [_i45.FileDetailScreen]
class FileDetailRoute extends _i75.PageRouteInfo<FileDetailRouteArgs> {
  FileDetailRoute({
    _i76.Key? key,
    required String id,
    String? heroTag,
    _i77.SnPost? sourcePost,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         FileDetailRoute.name,
         args: FileDetailRouteArgs(
           key: key,
           id: id,
           heroTag: heroTag,
           sourcePost: sourcePost,
         ),
         initialChildren: children,
       );

  static const String name = 'FileDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FileDetailRouteArgs>();
      return _i45.FileDetailScreen(
        key: args.key,
        id: args.id,
        heroTag: args.heroTag,
        sourcePost: args.sourcePost,
      );
    },
  );
}

class FileDetailRouteArgs {
  const FileDetailRouteArgs({
    this.key,
    required this.id,
    this.heroTag,
    this.sourcePost,
  });

  final _i76.Key? key;

  final String id;

  final String? heroTag;

  final _i77.SnPost? sourcePost;

  @override
  String toString() {
    return 'FileDetailRouteArgs{key: $key, id: $id, heroTag: $heroTag, sourcePost: $sourcePost}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FileDetailRouteArgs) return false;
    return key == other.key &&
        id == other.id &&
        heroTag == other.heroTag &&
        sourcePost == other.sourcePost;
  }

  @override
  int get hashCode =>
      key.hashCode ^ id.hashCode ^ heroTag.hashCode ^ sourcePost.hashCode;
}

/// generated route for
/// [_i15.HubScreen]
class HubRoute extends _i75.PageRouteInfo<HubRouteArgs> {
  HubRoute({
    _i76.Key? key,
    int initialTab = 0,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         HubRoute.name,
         args: HubRouteArgs(key: key, initialTab: initialTab),
         rawQueryParams: {'tab': initialTab},
         initialChildren: children,
       );

  static const String name = 'HubRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<HubRouteArgs>(
        orElse: () => HubRouteArgs(initialTab: queryParams.getInt('tab', 0)),
      );
      return _i15.HubScreen(key: args.key, initialTab: args.initialTab);
    },
  );
}

class HubRouteArgs {
  const HubRouteArgs({this.key, this.initialTab = 0});

  final _i76.Key? key;

  final int initialTab;

  @override
  String toString() {
    return 'HubRouteArgs{key: $key, initialTab: $initialTab}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HubRouteArgs) return false;
    return key == other.key && initialTab == other.initialTab;
  }

  @override
  int get hashCode => key.hashCode ^ initialTab.hashCode;
}

/// generated route for
/// [_i46.LegalDocumentScreen]
class LegalDocumentRoute extends _i75.PageRouteInfo<LegalDocumentRouteArgs> {
  LegalDocumentRoute({
    _i76.Key? key,
    required String document,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         LegalDocumentRoute.name,
         args: LegalDocumentRouteArgs(key: key, document: document),
         rawPathParams: {'document': document},
         initialChildren: children,
       );

  static const String name = 'LegalDocumentRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<LegalDocumentRouteArgs>(
        orElse: () =>
            LegalDocumentRouteArgs(document: pathParams.getString('document')),
      );
      return _i46.LegalDocumentScreen(key: args.key, document: args.document);
    },
  );
}

class LegalDocumentRouteArgs {
  const LegalDocumentRouteArgs({this.key, required this.document});

  final _i76.Key? key;

  final String document;

  @override
  String toString() {
    return 'LegalDocumentRouteArgs{key: $key, document: $document}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LegalDocumentRouteArgs) return false;
    return key == other.key && document == other.document;
  }

  @override
  int get hashCode => key.hashCode ^ document.hashCode;
}

/// generated route for
/// [_i47.LevelingScreen]
class LevelingRoute extends _i75.PageRouteInfo<void> {
  const LevelingRoute({List<_i75.PageRouteInfo>? children})
    : super(LevelingRoute.name, initialChildren: children);

  static const String name = 'LevelingRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i47.LevelingScreen();
    },
  );
}

/// generated route for
/// [_i48.LibraryScreen]
class LibraryRoute extends _i75.PageRouteInfo<void> {
  const LibraryRoute({List<_i75.PageRouteInfo>? children})
    : super(LibraryRoute.name, initialChildren: children);

  static const String name = 'LibraryRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i48.LibraryScreen();
    },
  );
}

/// generated route for
/// [_i49.LoginScreen]
class LoginRoute extends _i75.PageRouteInfo<LoginRouteArgs> {
  LoginRoute({
    _i76.Key? key,
    String? redirectUri,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         LoginRoute.name,
         args: LoginRouteArgs(key: key, redirectUri: redirectUri),
         initialChildren: children,
       );

  static const String name = 'LoginRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LoginRouteArgs>(
        orElse: () => const LoginRouteArgs(),
      );
      return _i49.LoginScreen(key: args.key, redirectUri: args.redirectUri);
    },
  );
}

class LoginRouteArgs {
  const LoginRouteArgs({this.key, this.redirectUri});

  final _i76.Key? key;

  final String? redirectUri;

  @override
  String toString() {
    return 'LoginRouteArgs{key: $key, redirectUri: $redirectUri}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LoginRouteArgs) return false;
    return key == other.key && redirectUri == other.redirectUri;
  }

  @override
  int get hashCode => key.hashCode ^ redirectUri.hashCode;
}

/// generated route for
/// [_i50.MyContentScreen]
class MyContentRoute extends _i75.PageRouteInfo<void> {
  const MyContentRoute({List<_i75.PageRouteInfo>? children})
    : super(MyContentRoute.name, initialChildren: children);

  static const String name = 'MyContentRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i50.MyContentScreen();
    },
  );
}

/// generated route for
/// [_i51.MyFollowScreen]
class MyFollowRoute extends _i75.PageRouteInfo<void> {
  const MyFollowRoute({List<_i75.PageRouteInfo>? children})
    : super(MyFollowRoute.name, initialChildren: children);

  static const String name = 'MyFollowRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i51.MyFollowScreen();
    },
  );
}

/// generated route for
/// [_i37.NewChatScreen]
class NewChatRoute extends _i75.PageRouteInfo<void> {
  const NewChatRoute({List<_i75.PageRouteInfo>? children})
    : super(NewChatRoute.name, initialChildren: children);

  static const String name = 'NewChatRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i37.NewChatScreen();
    },
  );
}

/// generated route for
/// [_i38.NewPublisherScreen]
class NewPublisherRoute extends _i75.PageRouteInfo<void> {
  const NewPublisherRoute({List<_i75.PageRouteInfo>? children})
    : super(NewPublisherRoute.name, initialChildren: children);

  static const String name = 'NewPublisherRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i38.NewPublisherScreen();
    },
  );
}

/// generated route for
/// [_i52.NotFoundScreen]
class NotFoundRoute extends _i75.PageRouteInfo<void> {
  const NotFoundRoute({List<_i75.PageRouteInfo>? children})
    : super(NotFoundRoute.name, initialChildren: children);

  static const String name = 'NotFoundRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i52.NotFoundScreen();
    },
  );
}

/// generated route for
/// [_i53.OnboardingScreen]
class OnboardingRoute extends _i75.PageRouteInfo<void> {
  const OnboardingRoute({List<_i75.PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i53.OnboardingScreen();
    },
  );
}

/// generated route for
/// [_i7.PhysicalPassportScreen]
class PhysicalPassportRoute extends _i75.PageRouteInfo<void> {
  const PhysicalPassportRoute({List<_i75.PageRouteInfo>? children})
    : super(PhysicalPassportRoute.name, initialChildren: children);

  static const String name = 'PhysicalPassportRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i7.PhysicalPassportScreen();
    },
  );
}

/// generated route for
/// [_i54.PostCategoriesListScreen]
class PostCategoriesListRoute extends _i75.PageRouteInfo<void> {
  const PostCategoriesListRoute({List<_i75.PageRouteInfo>? children})
    : super(PostCategoriesListRoute.name, initialChildren: children);

  static const String name = 'PostCategoriesListRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i54.PostCategoriesListScreen();
    },
  );
}

/// generated route for
/// [_i55.PostCategoryDetailScreen]
class PostCategoryDetailRoute
    extends _i75.PageRouteInfo<PostCategoryDetailRouteArgs> {
  PostCategoryDetailRoute({
    _i76.Key? key,
    required String slug,
    required bool isCategory,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         PostCategoryDetailRoute.name,
         args: PostCategoryDetailRouteArgs(
           key: key,
           slug: slug,
           isCategory: isCategory,
         ),
         initialChildren: children,
       );

  static const String name = 'PostCategoryDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PostCategoryDetailRouteArgs>();
      return _i55.PostCategoryDetailScreen(
        key: args.key,
        slug: args.slug,
        isCategory: args.isCategory,
      );
    },
  );
}

class PostCategoryDetailRouteArgs {
  const PostCategoryDetailRouteArgs({
    this.key,
    required this.slug,
    required this.isCategory,
  });

  final _i76.Key? key;

  final String slug;

  final bool isCategory;

  @override
  String toString() {
    return 'PostCategoryDetailRouteArgs{key: $key, slug: $slug, isCategory: $isCategory}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PostCategoryDetailRouteArgs) return false;
    return key == other.key &&
        slug == other.slug &&
        isCategory == other.isCategory;
  }

  @override
  int get hashCode => key.hashCode ^ slug.hashCode ^ isCategory.hashCode;
}

/// generated route for
/// [_i56.PostComposeScreen]
class PostComposeRoute extends _i75.PageRouteInfo<PostComposeRouteArgs> {
  PostComposeRoute({
    _i76.Key? key,
    _i77.SnPost? originalPost,
    _i78.PostComposeInitialState? initialState,
    _i77.SnPost? replyingTo,
    _i77.SnPost? forwardingTo,
    _i77.SnPost? chainingTo,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         PostComposeRoute.name,
         args: PostComposeRouteArgs(
           key: key,
           originalPost: originalPost,
           initialState: initialState,
           replyingTo: replyingTo,
           forwardingTo: forwardingTo,
           chainingTo: chainingTo,
         ),
         initialChildren: children,
       );

  static const String name = 'PostComposeRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PostComposeRouteArgs>(
        orElse: () => const PostComposeRouteArgs(),
      );
      return _i56.PostComposeScreen(
        key: args.key,
        originalPost: args.originalPost,
        initialState: args.initialState,
        replyingTo: args.replyingTo,
        forwardingTo: args.forwardingTo,
        chainingTo: args.chainingTo,
      );
    },
  );
}

class PostComposeRouteArgs {
  const PostComposeRouteArgs({
    this.key,
    this.originalPost,
    this.initialState,
    this.replyingTo,
    this.forwardingTo,
    this.chainingTo,
  });

  final _i76.Key? key;

  final _i77.SnPost? originalPost;

  final _i78.PostComposeInitialState? initialState;

  final _i77.SnPost? replyingTo;

  final _i77.SnPost? forwardingTo;

  final _i77.SnPost? chainingTo;

  @override
  String toString() {
    return 'PostComposeRouteArgs{key: $key, originalPost: $originalPost, initialState: $initialState, replyingTo: $replyingTo, forwardingTo: $forwardingTo, chainingTo: $chainingTo}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PostComposeRouteArgs) return false;
    return key == other.key &&
        originalPost == other.originalPost &&
        initialState == other.initialState &&
        replyingTo == other.replyingTo &&
        forwardingTo == other.forwardingTo &&
        chainingTo == other.chainingTo;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      originalPost.hashCode ^
      initialState.hashCode ^
      replyingTo.hashCode ^
      forwardingTo.hashCode ^
      chainingTo.hashCode;
}

/// generated route for
/// [_i57.PostShuffleScreen]
class PostShuffleRoute extends _i75.PageRouteInfo<void> {
  const PostShuffleRoute({List<_i75.PageRouteInfo>? children})
    : super(PostShuffleRoute.name, initialChildren: children);

  static const String name = 'PostShuffleRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i57.PostShuffleScreen();
    },
  );
}

/// generated route for
/// [_i58.ProgressScreen]
class ProgressRoute extends _i75.PageRouteInfo<ProgressRouteArgs> {
  ProgressRoute({
    _i76.Key? key,
    int initialTab = 0,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ProgressRoute.name,
         args: ProgressRouteArgs(key: key, initialTab: initialTab),
         initialChildren: children,
       );

  static const String name = 'ProgressRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProgressRouteArgs>(
        orElse: () => const ProgressRouteArgs(),
      );
      return _i58.ProgressScreen(key: args.key, initialTab: args.initialTab);
    },
  );
}

class ProgressRouteArgs {
  const ProgressRouteArgs({this.key, this.initialTab = 0});

  final _i76.Key? key;

  final int initialTab;

  @override
  String toString() {
    return 'ProgressRouteArgs{key: $key, initialTab: $initialTab}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProgressRouteArgs) return false;
    return key == other.key && initialTab == other.initialTab;
  }

  @override
  int get hashCode => key.hashCode ^ initialTab.hashCode;
}

/// generated route for
/// [_i25.ProjectDetailScreen]
class ProjectDetailRoute extends _i75.PageRouteInfo<ProjectDetailRouteArgs> {
  ProjectDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         ProjectDetailRoute.name,
         args: ProjectDetailRouteArgs(key: key, id: id),
         initialChildren: children,
       );

  static const String name = 'ProjectDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProjectDetailRouteArgs>();
      return _i25.ProjectDetailScreen(key: args.key, id: args.id);
    },
  );
}

class ProjectDetailRouteArgs {
  const ProjectDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'ProjectDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProjectDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i59.PublisherProfileScreen]
class PublisherProfileRoute
    extends _i75.PageRouteInfo<PublisherProfileRouteArgs> {
  PublisherProfileRoute({
    _i76.Key? key,
    required String name,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         PublisherProfileRoute.name,
         args: PublisherProfileRouteArgs(key: key, name: name),
         rawPathParams: {'name': name},
         initialChildren: children,
       );

  static const String name = 'PublisherProfileRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PublisherProfileRouteArgs>(
        orElse: () =>
            PublisherProfileRouteArgs(name: pathParams.getString('name')),
      );
      return _i59.PublisherProfileScreen(key: args.key, name: args.name);
    },
  );
}

class PublisherProfileRouteArgs {
  const PublisherProfileRouteArgs({this.key, required this.name});

  final _i76.Key? key;

  final String name;

  @override
  String toString() {
    return 'PublisherProfileRouteArgs{key: $key, name: $name}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PublisherProfileRouteArgs) return false;
    return key == other.key && name == other.name;
  }

  @override
  int get hashCode => key.hashCode ^ name.hashCode;
}

/// generated route for
/// [_i60.PulsarManageScreen]
class PulsarManageRoute extends _i75.PageRouteInfo<void> {
  const PulsarManageRoute({List<_i75.PageRouteInfo>? children})
    : super(PulsarManageRoute.name, initialChildren: children);

  static const String name = 'PulsarManageRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i60.PulsarManageScreen();
    },
  );
}

/// generated route for
/// [_i61.PunishmentsScreen]
class PunishmentsRoute extends _i75.PageRouteInfo<void> {
  const PunishmentsRoute({List<_i75.PageRouteInfo>? children})
    : super(PunishmentsRoute.name, initialChildren: children);

  static const String name = 'PunishmentsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i61.PunishmentsScreen();
    },
  );
}

/// generated route for
/// [_i25.QaDetailScreen]
class QaDetailRoute extends _i75.PageRouteInfo<QaDetailRouteArgs> {
  QaDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         QaDetailRoute.name,
         args: QaDetailRouteArgs(key: key, id: id),
         initialChildren: children,
       );

  static const String name = 'QaDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<QaDetailRouteArgs>();
      return _i25.QaDetailScreen(key: args.key, id: args.id);
    },
  );
}

class QaDetailRouteArgs {
  const QaDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'QaDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! QaDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i62.RecoveryScreen]
class RecoveryRoute extends _i75.PageRouteInfo<void> {
  const RecoveryRoute({List<_i75.PageRouteInfo>? children})
    : super(RecoveryRoute.name, initialChildren: children);

  static const String name = 'RecoveryRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i62.RecoveryScreen();
    },
  );
}

/// generated route for
/// [_i63.RegisterScreen]
class RegisterRoute extends _i75.PageRouteInfo<void> {
  const RegisterRoute({List<_i75.PageRouteInfo>? children})
    : super(RegisterRoute.name, initialChildren: children);

  static const String name = 'RegisterRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i63.RegisterScreen();
    },
  );
}

/// generated route for
/// [_i64.RelationshipScreen]
class RelationshipRoute extends _i75.PageRouteInfo<void> {
  const RelationshipRoute({List<_i75.PageRouteInfo>? children})
    : super(RelationshipRoute.name, initialChildren: children);

  static const String name = 'RelationshipRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i64.RelationshipScreen();
    },
  );
}

/// generated route for
/// [_i65.SearchMessagesScreen]
class SearchMessagesRoute extends _i75.PageRouteInfo<SearchMessagesRouteArgs> {
  SearchMessagesRoute({
    _i76.Key? key,
    required String roomId,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         SearchMessagesRoute.name,
         args: SearchMessagesRouteArgs(key: key, roomId: roomId),
         rawPathParams: {'id': roomId},
         initialChildren: children,
       );

  static const String name = 'SearchMessagesRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<SearchMessagesRouteArgs>(
        orElse: () =>
            SearchMessagesRouteArgs(roomId: pathParams.getString('id')),
      );
      return _i65.SearchMessagesScreen(key: args.key, roomId: args.roomId);
    },
  );
}

class SearchMessagesRouteArgs {
  const SearchMessagesRouteArgs({this.key, required this.roomId});

  final _i76.Key? key;

  final String roomId;

  @override
  String toString() {
    return 'SearchMessagesRouteArgs{key: $key, roomId: $roomId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchMessagesRouteArgs) return false;
    return key == other.key && roomId == other.roomId;
  }

  @override
  int get hashCode => key.hashCode ^ roomId.hashCode;
}

/// generated route for
/// [_i66.SeriesEditorScreen]
class SeriesEditorRoute extends _i75.PageRouteInfo<void> {
  const SeriesEditorRoute({List<_i75.PageRouteInfo>? children})
    : super(SeriesEditorRoute.name, initialChildren: children);

  static const String name = 'SeriesEditorRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i66.SeriesEditorScreen();
    },
  );
}

/// generated route for
/// [_i67.SettingsScreen]
class SettingsRoute extends _i75.PageRouteInfo<void> {
  const SettingsRoute({List<_i75.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i67.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i68.StickerMarketplacePackDetailScreen]
class StickerMarketplacePackDetailRoute
    extends _i75.PageRouteInfo<StickerMarketplacePackDetailRouteArgs> {
  StickerMarketplacePackDetailRoute({
    _i76.Key? key,
    required String id,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         StickerMarketplacePackDetailRoute.name,
         args: StickerMarketplacePackDetailRouteArgs(key: key, id: id),
         rawPathParams: {'id': id},
         initialChildren: children,
       );

  static const String name = 'StickerMarketplacePackDetailRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<StickerMarketplacePackDetailRouteArgs>(
        orElse: () => StickerMarketplacePackDetailRouteArgs(
          id: pathParams.getString('id'),
        ),
      );
      return _i68.StickerMarketplacePackDetailScreen(
        key: args.key,
        id: args.id,
      );
    },
  );
}

class StickerMarketplacePackDetailRouteArgs {
  const StickerMarketplacePackDetailRouteArgs({this.key, required this.id});

  final _i76.Key? key;

  final String id;

  @override
  String toString() {
    return 'StickerMarketplacePackDetailRouteArgs{key: $key, id: $id}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StickerMarketplacePackDetailRouteArgs) return false;
    return key == other.key && id == other.id;
  }

  @override
  int get hashCode => key.hashCode ^ id.hashCode;
}

/// generated route for
/// [_i69.StickerMarketplaceScreen]
class StickerMarketplaceRoute extends _i75.PageRouteInfo<void> {
  const StickerMarketplaceRoute({List<_i75.PageRouteInfo>? children})
    : super(StickerMarketplaceRoute.name, initialChildren: children);

  static const String name = 'StickerMarketplaceRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i69.StickerMarketplaceScreen();
    },
  );
}

/// generated route for
/// [_i70.SurveyEditorScreen]
class SurveyEditorRoute extends _i75.PageRouteInfo<SurveyEditorRouteArgs> {
  SurveyEditorRoute({
    _i79.Key? key,
    String? initialSurveyId,
    String? initialPublisher,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         SurveyEditorRoute.name,
         args: SurveyEditorRouteArgs(
           key: key,
           initialSurveyId: initialSurveyId,
           initialPublisher: initialPublisher,
         ),
         initialChildren: children,
       );

  static const String name = 'SurveyEditorRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SurveyEditorRouteArgs>(
        orElse: () => const SurveyEditorRouteArgs(),
      );
      return _i70.SurveyEditorScreen(
        key: args.key,
        initialSurveyId: args.initialSurveyId,
        initialPublisher: args.initialPublisher,
      );
    },
  );
}

class SurveyEditorRouteArgs {
  const SurveyEditorRouteArgs({
    this.key,
    this.initialSurveyId,
    this.initialPublisher,
  });

  final _i79.Key? key;

  final String? initialSurveyId;

  final String? initialPublisher;

  @override
  String toString() {
    return 'SurveyEditorRouteArgs{key: $key, initialSurveyId: $initialSurveyId, initialPublisher: $initialPublisher}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SurveyEditorRouteArgs) return false;
    return key == other.key &&
        initialSurveyId == other.initialSurveyId &&
        initialPublisher == other.initialPublisher;
  }

  @override
  int get hashCode =>
      key.hashCode ^ initialSurveyId.hashCode ^ initialPublisher.hashCode;
}

/// generated route for
/// [_i71.SurveyFeedbackPage]
class SurveyFeedbackRoute extends _i75.PageRouteInfo<SurveyFeedbackRouteArgs> {
  SurveyFeedbackRoute({
    _i76.Key? key,
    required String surveyId,
    String? title,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         SurveyFeedbackRoute.name,
         args: SurveyFeedbackRouteArgs(
           key: key,
           surveyId: surveyId,
           title: title,
         ),
         rawPathParams: {'id': surveyId},
         initialChildren: children,
       );

  static const String name = 'SurveyFeedbackRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<SurveyFeedbackRouteArgs>(
        orElse: () =>
            SurveyFeedbackRouteArgs(surveyId: pathParams.getString('id')),
      );
      return _i71.SurveyFeedbackPage(
        key: args.key,
        surveyId: args.surveyId,
        title: args.title,
      );
    },
  );
}

class SurveyFeedbackRouteArgs {
  const SurveyFeedbackRouteArgs({this.key, required this.surveyId, this.title});

  final _i76.Key? key;

  final String surveyId;

  final String? title;

  @override
  String toString() {
    return 'SurveyFeedbackRouteArgs{key: $key, surveyId: $surveyId, title: $title}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SurveyFeedbackRouteArgs) return false;
    return key == other.key &&
        surveyId == other.surveyId &&
        title == other.title;
  }

  @override
  int get hashCode => key.hashCode ^ surveyId.hashCode ^ title.hashCode;
}

/// generated route for
/// [_i72.SurveySubmitPage]
class SurveySubmitRoute extends _i75.PageRouteInfo<SurveySubmitRouteArgs> {
  SurveySubmitRoute({
    _i76.Key? key,
    required String surveyId,
    bool isReadonly = false,
    bool isInitiallyExpanded = true,
    List<_i75.PageRouteInfo>? children,
  }) : super(
         SurveySubmitRoute.name,
         args: SurveySubmitRouteArgs(
           key: key,
           surveyId: surveyId,
           isReadonly: isReadonly,
           isInitiallyExpanded: isInitiallyExpanded,
         ),
         rawPathParams: {'id': surveyId},
         initialChildren: children,
       );

  static const String name = 'SurveySubmitRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<SurveySubmitRouteArgs>(
        orElse: () =>
            SurveySubmitRouteArgs(surveyId: pathParams.getString('id')),
      );
      return _i72.SurveySubmitPage(
        key: args.key,
        surveyId: args.surveyId,
        isReadonly: args.isReadonly,
        isInitiallyExpanded: args.isInitiallyExpanded,
      );
    },
  );
}

class SurveySubmitRouteArgs {
  const SurveySubmitRouteArgs({
    this.key,
    required this.surveyId,
    this.isReadonly = false,
    this.isInitiallyExpanded = true,
  });

  final _i76.Key? key;

  final String surveyId;

  final bool isReadonly;

  final bool isInitiallyExpanded;

  @override
  String toString() {
    return 'SurveySubmitRouteArgs{key: $key, surveyId: $surveyId, isReadonly: $isReadonly, isInitiallyExpanded: $isInitiallyExpanded}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SurveySubmitRouteArgs) return false;
    return key == other.key &&
        surveyId == other.surveyId &&
        isReadonly == other.isReadonly &&
        isInitiallyExpanded == other.isInitiallyExpanded;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      surveyId.hashCode ^
      isReadonly.hashCode ^
      isInitiallyExpanded.hashCode;
}

/// generated route for
/// [_i73.TabsScreen]
class TabsRoute extends _i75.PageRouteInfo<void> {
  const TabsRoute({List<_i75.PageRouteInfo>? children})
    : super(TabsRoute.name, initialChildren: children);

  static const String name = 'TabsRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i73.TabsScreen();
    },
  );
}

/// generated route for
/// [_i74.UniversalSearchScreen]
class UniversalSearchRoute extends _i75.PageRouteInfo<void> {
  const UniversalSearchRoute({List<_i75.PageRouteInfo>? children})
    : super(UniversalSearchRoute.name, initialChildren: children);

  static const String name = 'UniversalSearchRoute';

  static _i75.PageInfo page = _i75.PageInfo(
    name,
    builder: (data) {
      return const _i74.UniversalSearchScreen();
    },
  );
}

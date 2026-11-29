import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/exceptions/firebase_auth_error_codes.dart';
import 'package:flutter_sample/src/core/exceptions/reauth_exception.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// エラーをSnackbarまたはDialogで表示する共通関数群
abstract final class ErrorHandler {
  /// 共通メッセージ変換
  static String message(BuildContext context, Object error) {
    final l10n = context.l10n;

    // DioException で包まれている場合は、中身の AppException を取り出す
    var actualError = error;
    if (error is DioException) {
      if (error.error case final Object err) {
        actualError = err;
      }
    }

    // AppException のエラー処理
    if (actualError is AppException) {
      final baseMessage = switch (actualError) {
        NetworkException(:final message) => message ?? l10n.errorNetwork,
        ServerException(:final message) => message ?? l10n.errorServer,
        BadRequestException(:final message) => message ?? l10n.errorBadRequest,
        UnauthenticatedException(:final message) =>
          message ?? l10n.errorUnauthenticated,
        UnauthorizedException(:final message) =>
          message ?? l10n.errorUnauthorized,
        TimeoutException(:final message) => message ?? l10n.errorTimeout,
        DataParseException(:final message) => message ?? l10n.errorDataParse,
        DatabaseException(:final message) => message ?? l10n.errorDatabase,
        CancelException(:final message) => message ?? l10n.errorUnknown,
        UnknownException(:final message) => message ?? l10n.errorUnknown,
      };

      // ステータスコードがあれば付与する (デバッグや詳細確認用)
      final statusCode = actualError.statusCode;
      return statusCode != null ? '$baseMessage ($statusCode)' : baseMessage;
    }

    // 再認証・アカウント削除フロー用エラーの処理
    if (actualError is ReauthException) {
      return _localizeReauthException(l10n, actualError);
    }

    // Firebase Authentication のエラー処理
    if (actualError is FirebaseAuthException) {
      return _localizeFirebaseAuthException(l10n, actualError);
    }

    // それ以外の一般エラー
    return l10n.errorUnknown;
  }

  /// ReauthExceptionの翻訳
  static String _localizeReauthException(
    AppLocalizations l10n,
    ReauthException error,
  ) {
    return switch (error) {
      ReauthRequiresRecentLoginException() => l10n.errorRequiresRecentLogin,
      ReauthWrongPasswordException() => l10n.errorWrongPassword,
      ReauthUserMismatchException() => l10n.errorUserMismatch,
      ReauthCancelledException() => l10n.errorReauthCancelled,
      ReauthTooManyRequestsException() => l10n.errorTooManyRequests,
      ReauthMissingEmailException() => l10n.errorMissingEmail,
      ReauthInvalidCredentialException() => l10n.errorReauthInvalidCredential,
    };
  }

  /// FirebaseAuthExceptionの翻訳
  static String _localizeFirebaseAuthException(
    AppLocalizations l10n,
    FirebaseAuthException error,
  ) {
    return switch (error.code) {
      FirebaseAuthErrorCodes.invalidEmail => l10n.errorInvalidEmail,
      FirebaseAuthErrorCodes.userDisabled => l10n.errorUserDisabled,
      FirebaseAuthErrorCodes.userNotFound ||
      FirebaseAuthErrorCodes.wrongPassword ||
      FirebaseAuthErrorCodes.invalidCredential => l10n.errorLoginFailed,
      FirebaseAuthErrorCodes.emailAlreadyInUse => l10n.errorEmailAlreadyInUse,
      FirebaseAuthErrorCodes.weakPassword => l10n.errorWeakPassword,
      FirebaseAuthErrorCodes.requiresRecentLogin =>
        l10n.errorRequiresRecentLogin,
      FirebaseAuthErrorCodes.userMismatch => l10n.errorUserMismatch,
      FirebaseAuthErrorCodes.tooManyRequests => l10n.errorTooManyRequests,
      _ => l10n.errorUnknown,
    };
  }

  /// Snackbarで表示（軽度なエラー向け）
  static void showSnackBar(BuildContext context, Object error) {
    final messageText = message(context, error);
    context.showErrorSnackBar(messageText);
  }

  /// Dialogで表示（重要なエラーや確認が必要な場合）
  static Future<void> showDialogError(
    BuildContext context,
    Object error,
  ) async {
    final messageText = message(context, error);
    final l10n = context.l10n;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.errorDialogTitle),
        content: Text(messageText),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

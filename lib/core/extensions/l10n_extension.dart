import 'package:flutter/widgets.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

extension LocalizationX on BuildContext {
  /// Access localized strings cleanly via `context.l10n.myStringKey`
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  String localizeErrorMessage(String message) {
    final normalized = message.replaceAll('Exception: ', '').trim();
    if (normalized.startsWith('Failed to create folder: ')) {
      return l10n.failedToCreateFolder(
        normalized.substring('Failed to create folder: '.length),
      );
    }
    if (normalized.startsWith('Failed to rename folder: ')) {
      return l10n.failedToRenameFolder(
        normalized.substring('Failed to rename folder: '.length),
      );
    }
    if (normalized.startsWith('Failed to delete folder: ')) {
      return l10n.failedToDeleteFolder(
        normalized.substring('Failed to delete folder: '.length),
      );
    }
    if (normalized.startsWith('Failed to save term to folder: ')) {
      return l10n.failedToSaveTermToFolder(
        normalized.substring('Failed to save term to folder: '.length),
      );
    }
    if (normalized.startsWith('Failed to remove term: ')) {
      return l10n.failedToRemoveTerm(
        normalized.substring('Failed to remove term: '.length),
      );
    }

    return switch (normalized) {
      'An unexpected error occurred. Please try again.' => l10n.errorUnexpected,
      'Server is waking up or unreachable. Please try again in a moment.' =>
        l10n.errorServerUnreachable,
      'Bad request. Please check your input.' => l10n.errorBadRequest,
      'Session expired or unauthorized. Please log in again.' =>
        l10n.errorUnauthorized,
      'Access forbidden.' => l10n.errorForbidden,
      'Resource not found.' => l10n.errorNotFound,
      'Conflict occurred. Resource already exists.' => l10n.errorConflict,
      'Server error. Please try again later.' => l10n.errorServer,
      'Failed to update profile.' => l10n.failedToUpdateProfile,
      _ => message,
    };
  }

  /// Check if active locale is Right-To-Left (e.g. Arabic, Hebrew, Farsi)
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

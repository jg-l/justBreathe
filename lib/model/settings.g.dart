// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppStateCWProxy {
  AppState isZenMode(bool isZenMode);

  AppState playSounds(bool playSounds);

  AppState isDarkMode(bool isDarkMode);

  AppState duration(Duration duration);

  AppState sideLength(Duration sideLength);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppState(...).copyWith(id: 12, name: "My name")
  /// ```
  AppState call({
    bool isZenMode,
    bool playSounds,
    bool isDarkMode,
    Duration duration,
    Duration sideLength,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppState.copyWith(...)` or call `instanceOfAppState.copyWith.fieldName(value)` for a single field.
class _$AppStateCWProxyImpl implements _$AppStateCWProxy {
  const _$AppStateCWProxyImpl(this._value);

  final AppState _value;

  @override
  AppState isZenMode(bool isZenMode) => call(isZenMode: isZenMode);

  @override
  AppState playSounds(bool playSounds) => call(playSounds: playSounds);

  @override
  AppState isDarkMode(bool isDarkMode) => call(isDarkMode: isDarkMode);

  @override
  AppState duration(Duration duration) => call(duration: duration);

  @override
  AppState sideLength(Duration sideLength) => call(sideLength: sideLength);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppState call({
    Object? isZenMode = const $CopyWithPlaceholder(),
    Object? playSounds = const $CopyWithPlaceholder(),
    Object? isDarkMode = const $CopyWithPlaceholder(),
    Object? duration = const $CopyWithPlaceholder(),
    Object? sideLength = const $CopyWithPlaceholder(),
  }) {
    return AppState(
      isZenMode: isZenMode == const $CopyWithPlaceholder() || isZenMode == null
          ? _value.isZenMode
          // ignore: cast_nullable_to_non_nullable
          : isZenMode as bool,
      playSounds:
          playSounds == const $CopyWithPlaceholder() || playSounds == null
          ? _value.playSounds
          // ignore: cast_nullable_to_non_nullable
          : playSounds as bool,
      isDarkMode:
          isDarkMode == const $CopyWithPlaceholder() || isDarkMode == null
          ? _value.isDarkMode
          // ignore: cast_nullable_to_non_nullable
          : isDarkMode as bool,
      duration: duration == const $CopyWithPlaceholder() || duration == null
          ? _value.duration
          // ignore: cast_nullable_to_non_nullable
          : duration as Duration,
      sideLength:
          sideLength == const $CopyWithPlaceholder() || sideLength == null
          ? _value.sideLength
          // ignore: cast_nullable_to_non_nullable
          : sideLength as Duration,
    );
  }
}

extension $AppStateCopyWith on AppState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppState.copyWith(...)` or `instanceOfAppState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppStateCWProxy get copyWith => _$AppStateCWProxyImpl(this);
}

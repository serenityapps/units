import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:units/l10n/app_localizations.dart';

import 'pseudo_core_localizations.g.dart';
import 'pseudo_localizations.g.dart';

/// Android-style pseudo-localization (D33): ASCII letters become accented
/// look-alikes, the text is bracketed, and padded by about 40 % so layouts
/// that only fit English show up in goldens.
String pseudo(String s) {
  final out = StringBuffer('[');
  for (final c in s.runes) {
    final ch = String.fromCharCode(c);
    out.write(_accents[ch] ?? ch);
  }
  final pad = (s.length * 0.4).ceil();
  if (pad > 0) out.write(' ${'·' * pad}');
  out.write(']');
  return out.toString();
}

// Latin-1 and Latin Extended-A only, which the golden test font has.
const _accents = {
  'a': 'á', 'c': 'ç', 'd': 'ď', 'e': 'é', 'g': 'ĝ', 'h': 'ĥ', 'i': 'î', //
  'j': 'ĵ', 'k': 'ķ', 'l': 'ļ', 'n': 'ñ', 'o': 'ö', 'r': 'ŕ', 's': 'š',
  't': 'ţ', 'u': 'û', 'w': 'ŵ', 'y': 'ý', 'z': 'ž', 'A': 'Å', 'C': 'Ç',
  'D': 'Ď', 'E': 'É', 'G': 'Ĝ', 'H': 'Ĥ', 'I': 'Î', 'J': 'Ĵ', 'K': 'Ķ',
  'L': 'Ļ', 'N': 'Ñ', 'O': 'Ö', 'R': 'Ŕ', 'S': 'Š', 'T': 'Ţ', 'U': 'Û',
  'W': 'Ŵ', 'Y': 'Ý', 'Z': 'Ž',
};

/// Delegates for the pseudo-locales: en-XA (accented, longer) and, with
/// [rtl], ar-XB (the same text laid out right to left). The app's strings
/// and core's shared ones are both pseudo.
List<LocalizationsDelegate<Object?>> pseudoDelegates({required bool rtl}) => [
  const _PseudoDelegate(),
  const _PseudoCoreDelegate(),
  if (rtl)
    const _RtlWidgetsDelegate()
  else
    DefaultWidgetsLocalizations.delegate,
];

class _PseudoDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _PseudoDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      PseudoAppLocalizations();

  @override
  bool shouldReload(_PseudoDelegate old) => false;
}

class _PseudoCoreDelegate extends LocalizationsDelegate<CoreLocalizations> {
  const _PseudoCoreDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CoreLocalizations> load(Locale locale) =>
      SynchronousFuture(PseudoCoreLocalizations(_english));

  @override
  bool shouldReload(_PseudoCoreDelegate old) => false;
}

/// Core's English strings, loaded once (core's delegate loads them
/// synchronously).
final CoreLocalizations _english = () {
  CoreLocalizations? en;
  unawaited(
    CoreLocalizations.delegate.load(const Locale('en')).then((l) => en = l),
  );
  return en!;
}();

/// The delegates for a `SERENITY_LOCALE` tag: the pseudo-locales en-XA and
/// ar-XB get [pseudoDelegates]; real locales get null (the app's own).
List<LocalizationsDelegate<Object?>>? delegatesForTag(String tag) =>
    switch (tag) {
      'en-XA' => pseudoDelegates(rtl: false),
      'ar-XB' => pseudoDelegates(rtl: true),
      _ => null,
    };

/// `en-XA` → `Locale('en', 'XA')`.
Locale localeOfTag(String tag) {
  final parts = tag.split('-');
  return parts.length > 1 ? Locale(parts[0], parts[1]) : Locale(parts[0]);
}

class _RtlWidgets extends DefaultWidgetsLocalizations {
  const _RtlWidgets();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

class _RtlWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const _RtlWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) async => const _RtlWidgets();

  @override
  bool shouldReload(_RtlWidgetsDelegate old) => false;
}

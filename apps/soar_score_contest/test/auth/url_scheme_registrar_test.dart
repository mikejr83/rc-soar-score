import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/auth/auth0_windows_session.dart';
import 'package:soar_score_contest/auth/auth_callback_listener.dart';
import 'package:soar_score_contest/auth/auth_config.dart';
import 'package:soar_score_contest/auth/auth_session.dart';
import 'package:soar_score_contest/auth/package_identity.dart';
import 'package:soar_score_contest/auth/registry_store.dart';
import 'package:soar_score_contest/auth/url_scheme_registrar.dart';
import 'package:win32/win32.dart';

class _FakeRegistry implements RegistryStore {
  final Map<String, String> values = {};
  int writes = 0;

  @override
  String? getString(String keyPath, String name) => values['$keyPath|$name'];

  @override
  void setString(String keyPath, String name, String value) {
    writes++;
    values['$keyPath|$name'] = value;
  }
}

class _StopBeforeBrowser implements AuthCallbackListener {
  @override
  Future<void> start() async => throw const AuthException('stop');

  @override
  Future<void> stop() async {}
}

const _schemeKey = r'Software\Classes\com.soarscore.contest';
const _commandKey =
    r'Software\Classes\com.soarscore.contest\shell\open\command';

UrlSchemeRegistrar _registrar(_FakeRegistry store, String exe) =>
    UrlSchemeRegistrar(
      store: store,
      scheme: 'com.soarscore.contest',
      executablePath: exe,
    );

void main() {
  const exe = r'C:\Apps\RC Soar Score\soar_score_contest.exe';

  test('registers the scheme when nothing is registered', () {
    final store = _FakeRegistry();

    expect(_registrar(store, exe).ensureRegistered(), isTrue);

    expect(store.values['$_schemeKey|URL Protocol'], '');
    expect(store.values['$_schemeKey|'], 'URL:RC Soar Score');
    expect(store.values['$_commandKey|'], '"$exe" "%1"');
  });

  test('does nothing when it already points at this executable', () {
    final store = _FakeRegistry();
    _registrar(store, exe).ensureRegistered();
    final writes = store.writes;

    expect(_registrar(store, exe).ensureRegistered(), isFalse);

    expect(store.writes, writes);
  });

  test('takes the scheme over from another copy of the app', () {
    final store = _FakeRegistry();
    _registrar(store, r'D:\old\soar_score_contest.exe').ensureRegistered();

    expect(_registrar(store, exe).ensureRegistered(), isTrue);

    expect(store.values['$_commandKey|'], '"$exe" "%1"');
  });

  test('rewrites a registration that lacks the URL Protocol marker', () {
    final store = _FakeRegistry()..values['$_commandKey|'] = '"$exe" "%1"';

    expect(_registrar(store, exe).ensureRegistered(), isTrue);

    expect(store.values['$_schemeKey|URL Protocol'], '');
  });

  // The registrar as sign-in uses it. The callback listener starts after the
  // registration and before the browser opens, so failing it there shows what
  // Windows would have had when the browser returned.
  Future<_FakeRegistry> signInFrom(String exe, {required int identity}) async {
    final store = _FakeRegistry();
    final session = Auth0WindowsSession(
      Auth0Config.windows(),
      urlSchemeRegistrar: urlSchemeRegistrarFor(
        packageIdentity: () => identity,
        store: store,
        scheme: 'com.soarscore.contest',
        executablePath: exe,
      ),
      callbackListener: _StopBeforeBrowser(),
    );
    await expectLater(session.signIn(), throwsA(isA<AuthException>()));
    return store;
  }

  test('a ZIP extracted under WindowsApps registers before sign-in', () async {
    const zipExe = r'D:\Tools\WindowsApps\RC Soar Score\soar_score_contest.exe';

    final store = await signInFrom(zipExe, identity: APPMODEL_ERROR_NO_PACKAGE);

    expect(store.values['$_commandKey|'], '"$zipExe" "%1"');
  });

  test('the packaged app signs in without writing the registry', () async {
    final store = await signInFrom(exe, identity: ERROR_INSUFFICIENT_BUFFER);

    expect(store.writes, 0);
  });

  test(
    'a test run has no package identity',
    () => expect(currentPackageIdentityResult(), APPMODEL_ERROR_NO_PACKAGE),
    skip: Platform.isWindows ? false : 'Windows only',
  );
}

"""Publish only fixed milestones and source locations from disposable wallet tests."""
import json
from pathlib import Path
from urllib.parse import urlparse
import re
import sys

STEPS = (
    "welcome", "wallet-selection", "direct-ucsn", "wallet-form", "reminder",
    "checked-only_way", "checked-write_down", "checked-never_share", "show-backup",
    "backup-page",
    "verification-page", "verification-complete", "empty-dashboard", "settings-from-home",
    "payment-reopened", "unchanged-wallet",
)
# Never forward raw app logs, finder values, screenshots, names or keys.
LOCATION = re.compile(
    r"\b(ucsn_onboarding_test|transfer_flow|base_robot|seed_verification_page_robot|"
    r"wallet_seed_page_robot|new_wallet_type_page_robot|home_page_robot|"
    r"new_wallet_page_robot|pre_seed_page_robot|restore_from_seed_or_key_robot)"
    r"\.dart:(\d{1,5}):(\d{1,4})\b"
)


# Only report stack frames mapped to source files in the local package index.
PACKAGE = re.compile(
    r"package:([A-Za-z0-9_]+)/([A-Za-z0-9_./-]+\.dart)(?::|['\"]:.*?line )(\d{1,5})"
)


def package_sources():
    config = Path('.dart_tool/package_config.json').resolve()
    if not config.exists():
        return {}
    roots = {}
    for pkg in json.loads(config.read_text())['packages']:
        uri = urlparse(pkg['rootUri'])
        if uri.scheme in ('file', ''):
            roots[pkg['name']] = config.parent / uri.path / pkg.get('packageUri', 'lib/')
    return roots


DIAGNOSTICS = (
    "Failed to connect", "No such file or directory", "No route to host",
    "Connection refused", "Connection reset", "DatabaseException", "SqliteException",
    "Bad file descriptor", "Remote error", "HandshakeException", "FormatException",
    "DBus", "NetworkManager", "ServiceUnknown", "org.freedesktop",
    "Invalid argument", "Timeout", "Overflow", "Failed host lookup", "HTTP",
    "!_expectingFrame", "is not true", "invariant", "null value", "MissingPlugin",
    "Permission denied", "Unexpected", "unavailable", "UnimplementedError",
    "Unhandled Exception", "HttpException", "Unsupported operation", "Platform",
    "WebSocket", "WalletConnect", "Cannot open", "is not a subtype", "Stack Overflow",
    "No method", "Error thrown", "Unknown error", "not registered", "LateInitialization",
    "failed to signal backgroundSyncComplete", "Channel error", "Failed to load",
    "Failed to establish", "Stream has already", "is not supported", "no such table",
    "must be initialized", "Unable to establish", "Unable to connect", "exception was thrown",
    "Lost connection to device", "Connection closed before test suite completed",
    "timed out", "Target kernel_snapshot_program failed", "Failed to load",
    "No space left on device", "Segmentation fault", "unhandled exception",
    "StateError", "RangeError", "TypeError", "TestFailure", "FlutterError",
    "FileSystemException", "MissingPluginException", "PlatformException",
    "AssertionError", "EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK",
    "Unable to load asset", "Bad state", "No element", "Some tests failed",
    "Multiple exceptions", "Failed assertion", "Widget not found",
    "TimeoutException", "RenderFlex overflowed", "was not laid out",
    "NoSuchMethodError", "Null check operator", "No widgets found",
    "Exception: No", "Failed to compile", "Unhandled background error",
    "Gesture hit test", "SocketException", "Test timed out", "Error loading",
    "not initialized", "ProcessException", "An error occurred",
    "Exception: Failed", "Invalid argument", "type mismatch", "No implementation",
)


def report(lines):
    reached = 0
    passed = False
    roots = package_sources()
    trace = []
    locations = set()
    signals = set()
    for raw in lines:
        line = raw.strip()
        if reached < len(STEPS) and line == 'WS02-E2E ' + STEPS[reached]:
            print('WS02-E2E', STEPS[reached], flush=True)
            reached += 1
        if line == 'WS02 PASS: A 0.89899500, fee 0.00000500, B 0.90100000':
            print('Local transfer balances verified', flush=True)
        if re.fullmatch(r'\d+:\d+ \+1: All tests passed!', line):
            passed = True
        if line in ('WS02 found-checkbox', 'WS02 visible-checkbox', 'WS02 tapped-checkbox',
                    'WS02 flutter-error'):
            print(line, flush=True)
        if line == 'WS02-E2E reminder':
            trace.clear()
            signals.clear()
        if len(trace) < 60:
            for pkg, path, number in PACKAGE.findall(line):
                if pkg not in roots or '..' in path or path.startswith('/'):
                    continue
                actual = roots[pkg] / path
                if actual.is_file():
                    point = (pkg, path, int(number))
                    if point not in trace:
                        trace.append(point)
        signals.update(kind for kind in DIAGNOSTICS if kind in line)
        if len(locations) < 20:
            locations.update(LOCATION.findall(line))
    if reached == len(STEPS) and passed:
        print('WS02 first-run test passed')
        return 0
    print('First incomplete check:', STEPS[reached] if reached < len(STEPS) else 'test exit')
    for pkg, path, number in trace:
        print(f'Source: {pkg}/{path}:{number}')
    for kind in sorted(signals):
        print('Diagnostic:', kind)
    for file, line, col in sorted(locations)[:20]:
        print(f'{file}.dart:{line}:{col}')
    return 1


if __name__ == '__main__':
    sys.exit(report(sys.stdin))

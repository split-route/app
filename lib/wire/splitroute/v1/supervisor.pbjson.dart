// This is a generated file - do not edit.
//
// Generated from splitroute/v1/supervisor.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use applyRequestDescriptor instead')
const ApplyRequest$json = {
  '1': 'ApplyRequest',
  '2': [
    {
      '1': 'snapshot',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.Snapshot',
      '10': 'snapshot'
    },
  ],
};

/// Descriptor for `ApplyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyRequestDescriptor = $convert.base64Decode(
    'CgxBcHBseVJlcXVlc3QSMwoIc25hcHNob3QYASABKAsyFy5zcGxpdHJvdXRlLnYxLlNuYXBzaG'
    '90UghzbmFwc2hvdA==');

@$core.Deprecated('Use applyResponseDescriptor instead')
const ApplyResponse$json = {
  '1': 'ApplyResponse',
};

/// Descriptor for `ApplyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyResponseDescriptor =
    $convert.base64Decode('Cg1BcHBseVJlc3BvbnNl');

@$core.Deprecated('Use snapshotDescriptor instead')
const Snapshot$json = {
  '1': 'Snapshot',
  '2': [
    {'1': 'vpn', '3': 1, '4': 1, '5': 8, '10': 'vpn'},
    {'1': 'lists_on', '3': 2, '4': 1, '5': 8, '10': 'listsOn'},
    {'1': 'selected', '3': 3, '4': 1, '5': 9, '10': 'selected'},
    {
      '1': 'final',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.FinalSpec',
      '10': 'final'
    },
    {'1': 'block_quic', '3': 5, '4': 1, '5': 8, '10': 'blockQuic'},
    {'1': 'block_stun', '3': 6, '4': 1, '5': 8, '10': 'blockStun'},
    {'1': 'stats', '3': 7, '4': 1, '5': 8, '10': 'stats'},
    {'1': 'block_ipv6', '3': 8, '4': 1, '5': 8, '10': 'blockIpv6'},
    {'1': 'tls_fingerprint', '3': 9, '4': 1, '5': 9, '10': 'tlsFingerprint'},
    {'1': 'retry', '3': 10, '4': 3, '5': 9, '10': 'retry'},
    {'1': 'load_all', '3': 11, '4': 1, '5': 8, '10': 'loadAll'},
    {
      '1': 'dns',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.DnsSpec',
      '10': 'dns'
    },
    {
      '1': 'tun',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TunSpec',
      '10': 'tun'
    },
    {'1': 'kill_switch', '3': 15, '4': 1, '5': 8, '10': 'killSwitch'},
    {'1': 'kill_switch_lan', '3': 16, '4': 1, '5': 8, '10': 'killSwitchLan'},
    {
      '1': 'kill_switch_always',
      '3': 27,
      '4': 1,
      '5': 8,
      '10': 'killSwitchAlways'
    },
    {'1': 'block_dns_bypass', '3': 29, '4': 1, '5': 8, '10': 'blockDnsBypass'},
    {'1': 'kill_switch_from', '3': 30, '4': 3, '5': 9, '10': 'killSwitchFrom'},
    {
      '1': 'tunnels',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.TunnelSpec',
      '10': 'tunnels'
    },
    {
      '1': 'lists',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.ListSpec',
      '10': 'lists'
    },
    {'1': 'tls_fragment', '3': 20, '4': 1, '5': 8, '10': 'tlsFragment'},
    {
      '1': 'tls_record_fragment',
      '3': 21,
      '4': 1,
      '5': 8,
      '10': 'tlsRecordFragment'
    },
    {
      '1': 'latency',
      '3': 23,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.LatencySpec',
      '10': 'latency'
    },
    {
      '1': 'auto',
      '3': 22,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.AutoSpec',
      '10': 'auto'
    },
    {
      '1': 'proxy',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.ProxySpec',
      '10': 'proxy'
    },
    {
      '1': 'warp',
      '3': 26,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.WarpSpec',
      '10': 'warp'
    },
    {'1': 'exclude_apps', '3': 25, '4': 3, '5': 9, '10': 'excludeApps'},
    {'1': 'usage', '3': 28, '4': 1, '5': 8, '10': 'usage'},
    {'1': 'ordered', '3': 24, '4': 1, '5': 8, '10': 'ordered'},
  ],
  '9': [
    {'1': 12, '2': 13},
  ],
  '10': ['bootstrap'],
};

/// Descriptor for `Snapshot`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List snapshotDescriptor = $convert.base64Decode(
    'CghTbmFwc2hvdBIQCgN2cG4YASABKAhSA3ZwbhIZCghsaXN0c19vbhgCIAEoCFIHbGlzdHNPbh'
    'IaCghzZWxlY3RlZBgDIAEoCVIIc2VsZWN0ZWQSLgoFZmluYWwYBCABKAsyGC5zcGxpdHJvdXRl'
    'LnYxLkZpbmFsU3BlY1IFZmluYWwSHQoKYmxvY2tfcXVpYxgFIAEoCFIJYmxvY2tRdWljEh0KCm'
    'Jsb2NrX3N0dW4YBiABKAhSCWJsb2NrU3R1bhIUCgVzdGF0cxgHIAEoCFIFc3RhdHMSHQoKYmxv'
    'Y2tfaXB2NhgIIAEoCFIJYmxvY2tJcHY2EicKD3Rsc19maW5nZXJwcmludBgJIAEoCVIOdGxzRm'
    'luZ2VycHJpbnQSFAoFcmV0cnkYCiADKAlSBXJldHJ5EhkKCGxvYWRfYWxsGAsgASgIUgdsb2Fk'
    'QWxsEigKA2RucxgNIAEoCzIWLnNwbGl0cm91dGUudjEuRG5zU3BlY1IDZG5zEigKA3R1bhgOIA'
    'EoCzIWLnNwbGl0cm91dGUudjEuVHVuU3BlY1IDdHVuEh8KC2tpbGxfc3dpdGNoGA8gASgIUgpr'
    'aWxsU3dpdGNoEiYKD2tpbGxfc3dpdGNoX2xhbhgQIAEoCFINa2lsbFN3aXRjaExhbhIsChJraW'
    'xsX3N3aXRjaF9hbHdheXMYGyABKAhSEGtpbGxTd2l0Y2hBbHdheXMSKAoQYmxvY2tfZG5zX2J5'
    'cGFzcxgdIAEoCFIOYmxvY2tEbnNCeXBhc3MSKAoQa2lsbF9zd2l0Y2hfZnJvbRgeIAMoCVIOa2'
    'lsbFN3aXRjaEZyb20SMwoHdHVubmVscxgRIAMoCzIZLnNwbGl0cm91dGUudjEuVHVubmVsU3Bl'
    'Y1IHdHVubmVscxItCgVsaXN0cxgSIAMoCzIXLnNwbGl0cm91dGUudjEuTGlzdFNwZWNSBWxpc3'
    'RzEiEKDHRsc19mcmFnbWVudBgUIAEoCFILdGxzRnJhZ21lbnQSLgoTdGxzX3JlY29yZF9mcmFn'
    'bWVudBgVIAEoCFIRdGxzUmVjb3JkRnJhZ21lbnQSNAoHbGF0ZW5jeRgXIAEoCzIaLnNwbGl0cm'
    '91dGUudjEuTGF0ZW5jeVNwZWNSB2xhdGVuY3kSKwoEYXV0bxgWIAEoCzIXLnNwbGl0cm91dGUu'
    'djEuQXV0b1NwZWNSBGF1dG8SLgoFcHJveHkYEyABKAsyGC5zcGxpdHJvdXRlLnYxLlByb3h5U3'
    'BlY1IFcHJveHkSKwoEd2FycBgaIAEoCzIXLnNwbGl0cm91dGUudjEuV2FycFNwZWNSBHdhcnAS'
    'IQoMZXhjbHVkZV9hcHBzGBkgAygJUgtleGNsdWRlQXBwcxIUCgV1c2FnZRgcIAEoCFIFdXNhZ2'
    'USGAoHb3JkZXJlZBgYIAEoCFIHb3JkZXJlZEoECAwQDVIJYm9vdHN0cmFw');

@$core.Deprecated('Use finalSpecDescriptor instead')
const FinalSpec$json = {
  '1': 'FinalSpec',
  '2': [
    {'1': 'action', '3': 1, '4': 1, '5': 9, '10': 'action'},
    {'1': 'tunnel', '3': 2, '4': 1, '5': 9, '10': 'tunnel'},
  ],
};

/// Descriptor for `FinalSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List finalSpecDescriptor = $convert.base64Decode(
    'CglGaW5hbFNwZWMSFgoGYWN0aW9uGAEgASgJUgZhY3Rpb24SFgoGdHVubmVsGAIgASgJUgZ0dW'
    '5uZWw=');

@$core.Deprecated('Use dnsSpecDescriptor instead')
const DnsSpec$json = {
  '1': 'DnsSpec',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'server', '3': 2, '4': 1, '5': 9, '10': 'server'},
    {'1': 'fake_ip_range', '3': 3, '4': 1, '5': 9, '10': 'fakeIpRange'},
    {'1': 'fake_ip', '3': 4, '4': 1, '5': 8, '10': 'fakeIp'},
    {'1': 'port', '3': 5, '4': 1, '5': 13, '10': 'port'},
    {'1': 'path', '3': 6, '4': 1, '5': 9, '10': 'path'},
    {
      '1': 'fallback',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.DnsResolver',
      '10': 'fallback'
    },
    {
      '1': 'direct',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.DnsResolver',
      '10': 'direct'
    },
    {
      '1': 'hosts',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.DnsHost',
      '10': 'hosts'
    },
    {'1': 'mdns', '3': 10, '4': 1, '5': 8, '10': 'mdns'},
    {'1': 'no_cache', '3': 11, '4': 1, '5': 8, '10': 'noCache'},
    {'1': 'cache_size', '3': 12, '4': 1, '5': 5, '10': 'cacheSize'},
    {'1': 'stale', '3': 13, '4': 1, '5': 8, '10': 'stale'},
  ],
};

/// Descriptor for `DnsSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dnsSpecDescriptor = $convert.base64Decode(
    'CgdEbnNTcGVjEhIKBHR5cGUYASABKAlSBHR5cGUSFgoGc2VydmVyGAIgASgJUgZzZXJ2ZXISIg'
    'oNZmFrZV9pcF9yYW5nZRgDIAEoCVILZmFrZUlwUmFuZ2USFwoHZmFrZV9pcBgEIAEoCFIGZmFr'
    'ZUlwEhIKBHBvcnQYBSABKA1SBHBvcnQSEgoEcGF0aBgGIAEoCVIEcGF0aBI2CghmYWxsYmFjax'
    'gHIAMoCzIaLnNwbGl0cm91dGUudjEuRG5zUmVzb2x2ZXJSCGZhbGxiYWNrEjIKBmRpcmVjdBgI'
    'IAMoCzIaLnNwbGl0cm91dGUudjEuRG5zUmVzb2x2ZXJSBmRpcmVjdBIsCgVob3N0cxgJIAMoCz'
    'IWLnNwbGl0cm91dGUudjEuRG5zSG9zdFIFaG9zdHMSEgoEbWRucxgKIAEoCFIEbWRucxIZCghu'
    'b19jYWNoZRgLIAEoCFIHbm9DYWNoZRIdCgpjYWNoZV9zaXplGAwgASgFUgljYWNoZVNpemUSFA'
    'oFc3RhbGUYDSABKAhSBXN0YWxl');

@$core.Deprecated('Use dnsHostDescriptor instead')
const DnsHost$json = {
  '1': 'DnsHost',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'addresses', '3': 2, '4': 3, '5': 9, '10': 'addresses'},
  ],
};

/// Descriptor for `DnsHost`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dnsHostDescriptor = $convert.base64Decode(
    'CgdEbnNIb3N0EhIKBG5hbWUYASABKAlSBG5hbWUSHAoJYWRkcmVzc2VzGAIgAygJUglhZGRyZX'
    'NzZXM=');

@$core.Deprecated('Use dnsResolverDescriptor instead')
const DnsResolver$json = {
  '1': 'DnsResolver',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'server', '3': 2, '4': 1, '5': 9, '10': 'server'},
    {'1': 'port', '3': 3, '4': 1, '5': 13, '10': 'port'},
    {'1': 'path', '3': 4, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `DnsResolver`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dnsResolverDescriptor = $convert.base64Decode(
    'CgtEbnNSZXNvbHZlchISCgR0eXBlGAEgASgJUgR0eXBlEhYKBnNlcnZlchgCIAEoCVIGc2Vydm'
    'VyEhIKBHBvcnQYAyABKA1SBHBvcnQSEgoEcGF0aBgEIAEoCVIEcGF0aA==');

@$core.Deprecated('Use autoSpecDescriptor instead')
const AutoSpec$json = {
  '1': 'AutoSpec',
  '2': [
    {'1': 'strategy', '3': 1, '4': 1, '5': 9, '10': 'strategy'},
    {'1': 'members', '3': 2, '4': 3, '5': 9, '10': 'members'},
    {'1': 'active_count', '3': 3, '4': 1, '5': 5, '10': 'activeCount'},
    {'1': 'tolerance_ms', '3': 4, '4': 1, '5': 5, '10': 'toleranceMs'},
    {'1': 'tolerance_pct', '3': 5, '4': 1, '5': 5, '10': 'tolerancePct'},
    {'1': 'min_stay_sec', '3': 6, '4': 1, '5': 5, '10': 'minStaySec'},
    {'1': 'interval_sec', '3': 7, '4': 1, '5': 5, '10': 'intervalSec'},
    {'1': 'jitter_weight', '3': 8, '4': 1, '5': 5, '10': 'jitterWeight'},
    {'1': 'max_switches', '3': 9, '4': 1, '5': 5, '10': 'maxSwitches'},
    {'1': 'url', '3': 10, '4': 1, '5': 9, '10': 'url'},
    {'1': 'timeout_sec', '3': 11, '4': 1, '5': 5, '10': 'timeoutSec'},
    {'1': 'sticky_ttl_sec', '3': 12, '4': 1, '5': 5, '10': 'stickyTtlSec'},
  ],
};

/// Descriptor for `AutoSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List autoSpecDescriptor = $convert.base64Decode(
    'CghBdXRvU3BlYxIaCghzdHJhdGVneRgBIAEoCVIIc3RyYXRlZ3kSGAoHbWVtYmVycxgCIAMoCV'
    'IHbWVtYmVycxIhCgxhY3RpdmVfY291bnQYAyABKAVSC2FjdGl2ZUNvdW50EiEKDHRvbGVyYW5j'
    'ZV9tcxgEIAEoBVILdG9sZXJhbmNlTXMSIwoNdG9sZXJhbmNlX3BjdBgFIAEoBVIMdG9sZXJhbm'
    'NlUGN0EiAKDG1pbl9zdGF5X3NlYxgGIAEoBVIKbWluU3RheVNlYxIhCgxpbnRlcnZhbF9zZWMY'
    'ByABKAVSC2ludGVydmFsU2VjEiMKDWppdHRlcl93ZWlnaHQYCCABKAVSDGppdHRlcldlaWdodB'
    'IhCgxtYXhfc3dpdGNoZXMYCSABKAVSC21heFN3aXRjaGVzEhAKA3VybBgKIAEoCVIDdXJsEh8K'
    'C3RpbWVvdXRfc2VjGAsgASgFUgp0aW1lb3V0U2VjEiQKDnN0aWNreV90dGxfc2VjGAwgASgFUg'
    'xzdGlja3lUdGxTZWM=');

@$core.Deprecated('Use proxySpecDescriptor instead')
const ProxySpec$json = {
  '1': 'ProxySpec',
  '2': [
    {'1': 'port', '3': 1, '4': 1, '5': 5, '10': 'port'},
    {'1': 'lan', '3': 2, '4': 1, '5': 8, '10': 'lan'},
    {'1': 'user', '3': 3, '4': 1, '5': 9, '10': 'user'},
    {'1': 'pass', '3': 4, '4': 1, '5': 9, '10': 'pass'},
    {'1': 'tun', '3': 5, '4': 1, '5': 8, '10': 'tun'},
    {'1': 'http_port', '3': 6, '4': 1, '5': 5, '10': 'httpPort'},
  ],
};

/// Descriptor for `ProxySpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List proxySpecDescriptor = $convert.base64Decode(
    'CglQcm94eVNwZWMSEgoEcG9ydBgBIAEoBVIEcG9ydBIQCgNsYW4YAiABKAhSA2xhbhISCgR1c2'
    'VyGAMgASgJUgR1c2VyEhIKBHBhc3MYBCABKAlSBHBhc3MSEAoDdHVuGAUgASgIUgN0dW4SGwoJ'
    'aHR0cF9wb3J0GAYgASgFUghodHRwUG9ydA==');

@$core.Deprecated('Use warpSpecDescriptor instead')
const WarpSpec$json = {
  '1': 'WarpSpec',
  '2': [
    {'1': 'after', '3': 1, '4': 1, '5': 8, '10': 'after'},
    {'1': 'protocol', '3': 2, '4': 1, '5': 9, '10': 'protocol'},
    {'1': 'keys', '3': 3, '4': 1, '5': 12, '10': 'keys'},
    {'1': 'mtu', '3': 4, '4': 1, '5': 5, '10': 'mtu'},
    {'1': 'server', '3': 5, '4': 1, '5': 9, '10': 'server'},
    {'1': 'port', '3': 6, '4': 1, '5': 13, '10': 'port'},
    {'1': 'server_name', '3': 7, '4': 1, '5': 9, '10': 'serverName'},
  ],
};

/// Descriptor for `WarpSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpSpecDescriptor = $convert.base64Decode(
    'CghXYXJwU3BlYxIUCgVhZnRlchgBIAEoCFIFYWZ0ZXISGgoIcHJvdG9jb2wYAiABKAlSCHByb3'
    'RvY29sEhIKBGtleXMYAyABKAxSBGtleXMSEAoDbXR1GAQgASgFUgNtdHUSFgoGc2VydmVyGAUg'
    'ASgJUgZzZXJ2ZXISEgoEcG9ydBgGIAEoDVIEcG9ydBIfCgtzZXJ2ZXJfbmFtZRgHIAEoCVIKc2'
    'VydmVyTmFtZQ==');

@$core.Deprecated('Use warpAccountRequestDescriptor instead')
const WarpAccountRequest$json = {
  '1': 'WarpAccountRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
    {'1': 'tunnel', '3': 3, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'license', '3': 4, '4': 1, '5': 9, '10': 'license'},
  ],
};

/// Descriptor for `WarpAccountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpAccountRequestDescriptor = $convert.base64Decode(
    'ChJXYXJwQWNjb3VudFJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhQKBXRva2VuGAIgASgJUgV0b2'
    'tlbhIWCgZ0dW5uZWwYAyABKAlSBnR1bm5lbBIYCgdsaWNlbnNlGAQgASgJUgdsaWNlbnNl');

@$core.Deprecated('Use warpAccountResponseDescriptor instead')
const WarpAccountResponse$json = {
  '1': 'WarpAccountResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'keys', '3': 4, '4': 1, '5': 12, '10': 'keys'},
  ],
};

/// Descriptor for `WarpAccountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpAccountResponseDescriptor = $convert.base64Decode(
    'ChNXYXJwQWNjb3VudFJlc3BvbnNlEg4KAmlkGAEgASgJUgJpZBIUCgV0b2tlbhgCIAEoCVIFdG'
    '9rZW4SEgoEdHlwZRgDIAEoCVIEdHlwZRISCgRrZXlzGAQgASgMUgRrZXlz');

@$core.Deprecated('Use warpInfoRequestDescriptor instead')
const WarpInfoRequest$json = {
  '1': 'WarpInfoRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `WarpInfoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpInfoRequestDescriptor = $convert.base64Decode(
    'Cg9XYXJwSW5mb1JlcXVlc3QSDgoCaWQYASABKAlSAmlkEhQKBXRva2VuGAIgASgJUgV0b2tlbg'
    '==');

@$core.Deprecated('Use warpInfoResponseDescriptor instead')
const WarpInfoResponse$json = {
  '1': 'WarpInfoResponse',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'quota', '3': 2, '4': 1, '5': 3, '10': 'quota'},
    {'1': 'used', '3': 3, '4': 1, '5': 3, '10': 'used'},
    {'1': 'devices', '3': 4, '4': 1, '5': 5, '10': 'devices'},
    {'1': 'created_ms', '3': 5, '4': 1, '5': 3, '10': 'createdMs'},
  ],
};

/// Descriptor for `WarpInfoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpInfoResponseDescriptor = $convert.base64Decode(
    'ChBXYXJwSW5mb1Jlc3BvbnNlEhIKBHR5cGUYASABKAlSBHR5cGUSFAoFcXVvdGEYAiABKANSBX'
    'F1b3RhEhIKBHVzZWQYAyABKANSBHVzZWQSGAoHZGV2aWNlcxgEIAEoBVIHZGV2aWNlcxIdCgpj'
    'cmVhdGVkX21zGAUgASgDUgljcmVhdGVkTXM=');

@$core.Deprecated('Use warpRemoveRequestDescriptor instead')
const WarpRemoveRequest$json = {
  '1': 'WarpRemoveRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `WarpRemoveRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpRemoveRequestDescriptor = $convert.base64Decode(
    'ChFXYXJwUmVtb3ZlUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSFAoFdG9rZW4YAiABKAlSBXRva2'
    'Vu');

@$core.Deprecated('Use warpRemoveResponseDescriptor instead')
const WarpRemoveResponse$json = {
  '1': 'WarpRemoveResponse',
};

/// Descriptor for `WarpRemoveResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpRemoveResponseDescriptor =
    $convert.base64Decode('ChJXYXJwUmVtb3ZlUmVzcG9uc2U=');

@$core.Deprecated('Use warpScanRequestDescriptor instead')
const WarpScanRequest$json = {
  '1': 'WarpScanRequest',
  '2': [
    {'1': 'keys', '3': 1, '4': 1, '5': 12, '10': 'keys'},
    {'1': 'server_name', '3': 2, '4': 1, '5': 9, '10': 'serverName'},
  ],
};

/// Descriptor for `WarpScanRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpScanRequestDescriptor = $convert.base64Decode(
    'Cg9XYXJwU2NhblJlcXVlc3QSEgoEa2V5cxgBIAEoDFIEa2V5cxIfCgtzZXJ2ZXJfbmFtZRgCIA'
    'EoCVIKc2VydmVyTmFtZQ==');

@$core.Deprecated('Use warpScanEventDescriptor instead')
const WarpScanEvent$json = {
  '1': 'WarpScanEvent',
  '2': [
    {'1': 'done', '3': 1, '4': 1, '5': 5, '10': 'done'},
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'protocol', '3': 3, '4': 1, '5': 9, '10': 'protocol'},
    {'1': 'server', '3': 4, '4': 1, '5': 9, '10': 'server'},
    {'1': 'port', '3': 5, '4': 1, '5': 13, '10': 'port'},
    {'1': 'ms', '3': 6, '4': 1, '5': 5, '10': 'ms'},
  ],
};

/// Descriptor for `WarpScanEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpScanEventDescriptor = $convert.base64Decode(
    'Cg1XYXJwU2NhbkV2ZW50EhIKBGRvbmUYASABKAVSBGRvbmUSFAoFdG90YWwYAiABKAVSBXRvdG'
    'FsEhoKCHByb3RvY29sGAMgASgJUghwcm90b2NvbBIWCgZzZXJ2ZXIYBCABKAlSBnNlcnZlchIS'
    'CgRwb3J0GAUgASgNUgRwb3J0Eg4KAm1zGAYgASgFUgJtcw==');

@$core.Deprecated('Use checkNetworkRequestDescriptor instead')
const CheckNetworkRequest$json = {
  '1': 'CheckNetworkRequest',
};

/// Descriptor for `CheckNetworkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkNetworkRequestDescriptor =
    $convert.base64Decode('ChNDaGVja05ldHdvcmtSZXF1ZXN0');

@$core.Deprecated('Use checkNetworkResponseDescriptor instead')
const CheckNetworkResponse$json = {
  '1': 'CheckNetworkResponse',
  '2': [
    {'1': 'network', '3': 1, '4': 1, '5': 8, '10': 'network'},
    {'1': 'internet', '3': 2, '4': 1, '5': 8, '10': 'internet'},
    {'1': 'dns', '3': 3, '4': 1, '5': 8, '10': 'dns'},
    {'1': 'portal', '3': 4, '4': 1, '5': 8, '10': 'portal'},
    {'1': 'clock_off_sec', '3': 5, '4': 1, '5': 3, '10': 'clockOffSec'},
  ],
};

/// Descriptor for `CheckNetworkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkNetworkResponseDescriptor = $convert.base64Decode(
    'ChRDaGVja05ldHdvcmtSZXNwb25zZRIYCgduZXR3b3JrGAEgASgIUgduZXR3b3JrEhoKCGludG'
    'VybmV0GAIgASgIUghpbnRlcm5ldBIQCgNkbnMYAyABKAhSA2RucxIWCgZwb3J0YWwYBCABKAhS'
    'BnBvcnRhbBIiCg1jbG9ja19vZmZfc2VjGAUgASgDUgtjbG9ja09mZlNlYw==');

@$core.Deprecated('Use tryServersRequestDescriptor instead')
const TryServersRequest$json = {
  '1': 'TryServersRequest',
  '2': [
    {
      '1': 'tunnels',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.TunnelSpec',
      '10': 'tunnels'
    },
    {'1': 'ids', '3': 2, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'tls_fingerprint', '3': 3, '4': 1, '5': 9, '10': 'tlsFingerprint'},
    {'1': 'tls_fragment', '3': 4, '4': 1, '5': 8, '10': 'tlsFragment'},
    {
      '1': 'tls_record_fragment',
      '3': 5,
      '4': 1,
      '5': 8,
      '10': 'tlsRecordFragment'
    },
  ],
};

/// Descriptor for `TryServersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tryServersRequestDescriptor = $convert.base64Decode(
    'ChFUcnlTZXJ2ZXJzUmVxdWVzdBIzCgd0dW5uZWxzGAEgAygLMhkuc3BsaXRyb3V0ZS52MS5UdW'
    '5uZWxTcGVjUgd0dW5uZWxzEhAKA2lkcxgCIAMoCVIDaWRzEicKD3Rsc19maW5nZXJwcmludBgD'
    'IAEoCVIOdGxzRmluZ2VycHJpbnQSIQoMdGxzX2ZyYWdtZW50GAQgASgIUgt0bHNGcmFnbWVudB'
    'IuChN0bHNfcmVjb3JkX2ZyYWdtZW50GAUgASgIUhF0bHNSZWNvcmRGcmFnbWVudA==');

@$core.Deprecated('Use tunSpecDescriptor instead')
const TunSpec$json = {
  '1': 'TunSpec',
  '2': [
    {'1': 'stack', '3': 1, '4': 1, '5': 9, '10': 'stack'},
    {'1': 'mtu', '3': 2, '4': 1, '5': 5, '10': 'mtu'},
    {'1': 'exclude', '3': 3, '4': 3, '5': 9, '10': 'exclude'},
    {'1': 'udp_timeout', '3': 4, '4': 1, '5': 5, '10': 'udpTimeout'},
    {'1': 'udp_mapping', '3': 5, '4': 1, '5': 9, '10': 'udpMapping'},
    {'1': 'udp_filtering', '3': 6, '4': 1, '5': 9, '10': 'udpFiltering'},
    {'1': 'udp_nat_max', '3': 7, '4': 1, '5': 5, '10': 'udpNatMax'},
  ],
};

/// Descriptor for `TunSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tunSpecDescriptor = $convert.base64Decode(
    'CgdUdW5TcGVjEhQKBXN0YWNrGAEgASgJUgVzdGFjaxIQCgNtdHUYAiABKAVSA210dRIYCgdleG'
    'NsdWRlGAMgAygJUgdleGNsdWRlEh8KC3VkcF90aW1lb3V0GAQgASgFUgp1ZHBUaW1lb3V0Eh8K'
    'C3VkcF9tYXBwaW5nGAUgASgJUgp1ZHBNYXBwaW5nEiMKDXVkcF9maWx0ZXJpbmcYBiABKAlSDH'
    'VkcEZpbHRlcmluZxIeCgt1ZHBfbmF0X21heBgHIAEoBVIJdWRwTmF0TWF4');

@$core.Deprecated('Use tunnelSpecDescriptor instead')
const TunnelSpec$json = {
  '1': 'TunnelSpec',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'protocol', '3': 3, '4': 1, '5': 9, '10': 'protocol'},
    {'1': 'profile', '3': 4, '4': 1, '5': 9, '10': 'profile'},
    {'1': 'options', '3': 5, '4': 1, '5': 12, '10': 'options'},
    {'1': 'needs_auth', '3': 6, '4': 1, '5': 8, '10': 'needsAuth'},
    {'1': 'username', '3': 7, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 8, '4': 1, '5': 9, '10': 'password'},
    {'1': 'via', '3': 9, '4': 1, '5': 9, '10': 'via'},
    {'1': 'key_password', '3': 10, '4': 1, '5': 9, '10': 'keyPassword'},
    {'1': 'no_server_dns', '3': 11, '4': 1, '5': 8, '10': 'noServerDns'},
    {
      '1': 'warp',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.WarpSpec',
      '10': 'warp'
    },
  ],
};

/// Descriptor for `TunnelSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tunnelSpecDescriptor = $convert.base64Decode(
    'CgpUdW5uZWxTcGVjEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhoKCHByb3'
    'RvY29sGAMgASgJUghwcm90b2NvbBIYCgdwcm9maWxlGAQgASgJUgdwcm9maWxlEhgKB29wdGlv'
    'bnMYBSABKAxSB29wdGlvbnMSHQoKbmVlZHNfYXV0aBgGIAEoCFIJbmVlZHNBdXRoEhoKCHVzZX'
    'JuYW1lGAcgASgJUgh1c2VybmFtZRIaCghwYXNzd29yZBgIIAEoCVIIcGFzc3dvcmQSEAoDdmlh'
    'GAkgASgJUgN2aWESIQoMa2V5X3Bhc3N3b3JkGAogASgJUgtrZXlQYXNzd29yZBIiCg1ub19zZX'
    'J2ZXJfZG5zGAsgASgIUgtub1NlcnZlckRucxIrCgR3YXJwGAwgASgLMhcuc3BsaXRyb3V0ZS52'
    'MS5XYXJwU3BlY1IEd2FycA==');

@$core.Deprecated('Use listSpecDescriptor instead')
const ListSpec$json = {
  '1': 'ListSpec',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'tunnel', '3': 3, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'format', '3': 4, '4': 1, '5': 9, '10': 'format'},
    {'1': 'entries', '3': 5, '4': 3, '5': 9, '10': 'entries'},
    {'1': 'text', '3': 6, '4': 1, '5': 9, '10': 'text'},
    {
      '1': 'rules',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.RuleSpec',
      '10': 'rules'
    },
    {'1': 'data', '3': 8, '4': 1, '5': 12, '10': 'data'},
    {'1': 'threat', '3': 9, '4': 1, '5': 8, '10': 'threat'},
  ],
};

/// Descriptor for `ListSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSpecDescriptor = $convert.base64Decode(
    'CghMaXN0U3BlYxISCgRuYW1lGAEgASgJUgRuYW1lEhYKBmFjdGlvbhgCIAEoCVIGYWN0aW9uEh'
    'YKBnR1bm5lbBgDIAEoCVIGdHVubmVsEhYKBmZvcm1hdBgEIAEoCVIGZm9ybWF0EhgKB2VudHJp'
    'ZXMYBSADKAlSB2VudHJpZXMSEgoEdGV4dBgGIAEoCVIEdGV4dBItCgVydWxlcxgHIAEoCzIXLn'
    'NwbGl0cm91dGUudjEuUnVsZVNwZWNSBXJ1bGVzEhIKBGRhdGEYCCABKAxSBGRhdGESFgoGdGhy'
    'ZWF0GAkgASgIUgZ0aHJlYXQ=');

@$core.Deprecated('Use ruleSpecDescriptor instead')
const RuleSpec$json = {
  '1': 'RuleSpec',
  '2': [
    {'1': 'mode', '3': 1, '4': 1, '5': 9, '10': 'mode'},
    {'1': 'invert', '3': 2, '4': 1, '5': 8, '10': 'invert'},
    {'1': 'domain', '3': 3, '4': 3, '5': 9, '10': 'domain'},
    {'1': 'domain_suffix', '3': 4, '4': 3, '5': 9, '10': 'domainSuffix'},
    {'1': 'domain_keyword', '3': 5, '4': 3, '5': 9, '10': 'domainKeyword'},
    {'1': 'domain_regex', '3': 6, '4': 3, '5': 9, '10': 'domainRegex'},
    {'1': 'ip_cidr', '3': 7, '4': 3, '5': 9, '10': 'ipCidr'},
    {'1': 'port', '3': 8, '4': 3, '5': 13, '10': 'port'},
    {'1': 'port_range', '3': 9, '4': 3, '5': 9, '10': 'portRange'},
    {'1': 'process_name', '3': 10, '4': 3, '5': 9, '10': 'processName'},
    {'1': 'process_path', '3': 11, '4': 3, '5': 9, '10': 'processPath'},
    {
      '1': 'process_path_regex',
      '3': 12,
      '4': 3,
      '5': 9,
      '10': 'processPathRegex'
    },
    {'1': 'applications', '3': 13, '4': 3, '5': 9, '10': 'applications'},
    {'1': 'network', '3': 14, '4': 3, '5': 9, '10': 'network'},
    {'1': 'protocol', '3': 15, '4': 3, '5': 9, '10': 'protocol'},
    {'1': 'client', '3': 16, '4': 3, '5': 9, '10': 'client'},
    {'1': 'ip_version', '3': 17, '4': 1, '5': 5, '10': 'ipVersion'},
    {'1': 'rule_sets', '3': 18, '4': 3, '5': 12, '10': 'ruleSets'},
    {'1': 'network_type', '3': 19, '4': 3, '5': 9, '10': 'networkType'},
    {'1': 'wifi_ssid', '3': 20, '4': 3, '5': 9, '10': 'wifiSsid'},
    {'1': 'wifi_bssid', '3': 21, '4': 3, '5': 9, '10': 'wifiBssid'},
    {
      '1': 'gateway_mac_address',
      '3': 22,
      '4': 3,
      '5': 9,
      '10': 'gatewayMacAddress'
    },
  ],
};

/// Descriptor for `RuleSpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ruleSpecDescriptor = $convert.base64Decode(
    'CghSdWxlU3BlYxISCgRtb2RlGAEgASgJUgRtb2RlEhYKBmludmVydBgCIAEoCFIGaW52ZXJ0Eh'
    'YKBmRvbWFpbhgDIAMoCVIGZG9tYWluEiMKDWRvbWFpbl9zdWZmaXgYBCADKAlSDGRvbWFpblN1'
    'ZmZpeBIlCg5kb21haW5fa2V5d29yZBgFIAMoCVINZG9tYWluS2V5d29yZBIhCgxkb21haW5fcm'
    'VnZXgYBiADKAlSC2RvbWFpblJlZ2V4EhcKB2lwX2NpZHIYByADKAlSBmlwQ2lkchISCgRwb3J0'
    'GAggAygNUgRwb3J0Eh0KCnBvcnRfcmFuZ2UYCSADKAlSCXBvcnRSYW5nZRIhCgxwcm9jZXNzX2'
    '5hbWUYCiADKAlSC3Byb2Nlc3NOYW1lEiEKDHByb2Nlc3NfcGF0aBgLIAMoCVILcHJvY2Vzc1Bh'
    'dGgSLAoScHJvY2Vzc19wYXRoX3JlZ2V4GAwgAygJUhBwcm9jZXNzUGF0aFJlZ2V4EiIKDGFwcG'
    'xpY2F0aW9ucxgNIAMoCVIMYXBwbGljYXRpb25zEhgKB25ldHdvcmsYDiADKAlSB25ldHdvcmsS'
    'GgoIcHJvdG9jb2wYDyADKAlSCHByb3RvY29sEhYKBmNsaWVudBgQIAMoCVIGY2xpZW50Eh0KCm'
    'lwX3ZlcnNpb24YESABKAVSCWlwVmVyc2lvbhIbCglydWxlX3NldHMYEiADKAxSCHJ1bGVTZXRz'
    'EiEKDG5ldHdvcmtfdHlwZRgTIAMoCVILbmV0d29ya1R5cGUSGwoJd2lmaV9zc2lkGBQgAygJUg'
    'h3aWZpU3NpZBIdCgp3aWZpX2Jzc2lkGBUgAygJUgl3aWZpQnNzaWQSLgoTZ2F0ZXdheV9tYWNf'
    'YWRkcmVzcxgWIAMoCVIRZ2F0ZXdheU1hY0FkZHJlc3M=');

@$core.Deprecated('Use statusRequestDescriptor instead')
const StatusRequest$json = {
  '1': 'StatusRequest',
};

/// Descriptor for `StatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List statusRequestDescriptor =
    $convert.base64Decode('Cg1TdGF0dXNSZXF1ZXN0');

@$core.Deprecated('Use statusResponseDescriptor instead')
const StatusResponse$json = {
  '1': 'StatusResponse',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 9, '10': 'version'},
    {'1': 'api_rev', '3': 2, '4': 1, '5': 5, '10': 'apiRev'},
    {'1': 'boot_id', '3': 3, '4': 1, '5': 9, '10': 'bootId'},
    {'1': 'running', '3': 4, '4': 1, '5': 8, '10': 'running'},
    {'1': 'connected', '3': 5, '4': 1, '5': 5, '10': 'connected'},
    {
      '1': 'tunnels',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.StatusResponse.TunnelsEntry',
      '10': 'tunnels'
    },
    {
      '1': 'lists',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.ListCount',
      '10': 'lists'
    },
    {
      '1': 'applied_at',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'appliedAt'
    },
    {
      '1': 'connected_since_ms',
      '3': 9,
      '4': 1,
      '5': 3,
      '10': 'connectedSinceMs'
    },
    {'1': 'warnings', '3': 10, '4': 3, '5': 9, '10': 'warnings'},
    {'1': 'error', '3': 11, '4': 1, '5': 9, '10': 'error'},
    {'1': 'unavailable', '3': 12, '4': 1, '5': 9, '10': 'unavailable'},
    {
      '1': 'kill_switch',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.KillSwitchStatus',
      '10': 'killSwitch'
    },
    {
      '1': 'auto',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.AutoStatus',
      '10': 'auto'
    },
    {
      '1': 'tested',
      '3': 16,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.StatusResponse.TestedEntry',
      '10': 'tested'
    },
    {'1': 'proxy_error', '3': 19, '4': 1, '5': 9, '10': 'proxyError'},
    {
      '1': 'latency',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.LatencyStatus',
      '10': 'latency'
    },
    {
      '1': 'exits',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.StatusResponse.ExitsEntry',
      '10': 'exits'
    },
    {
      '1': 'exit',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.ExitStatus',
      '10': 'exit'
    },
    {
      '1': 'warp',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.WarpStatus',
      '10': 'warp'
    },
    {
      '1': 'threats',
      '3': 21,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.BlockedRequest',
      '10': 'threats'
    },
  ],
  '3': [
    StatusResponse_TunnelsEntry$json,
    StatusResponse_TestedEntry$json,
    StatusResponse_ExitsEntry$json
  ],
};

@$core.Deprecated('Use statusResponseDescriptor instead')
const StatusResponse_TunnelsEntry$json = {
  '1': 'TunnelsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TunnelStatus',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use statusResponseDescriptor instead')
const StatusResponse_TestedEntry$json = {
  '1': 'TestedEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TestRecord',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use statusResponseDescriptor instead')
const StatusResponse_ExitsEntry$json = {
  '1': 'ExitsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.ExitInfo',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `StatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List statusResponseDescriptor = $convert.base64Decode(
    'Cg5TdGF0dXNSZXNwb25zZRIYCgd2ZXJzaW9uGAEgASgJUgd2ZXJzaW9uEhcKB2FwaV9yZXYYAi'
    'ABKAVSBmFwaVJldhIXCgdib290X2lkGAMgASgJUgZib290SWQSGAoHcnVubmluZxgEIAEoCFIH'
    'cnVubmluZxIcCgljb25uZWN0ZWQYBSABKAVSCWNvbm5lY3RlZBJECgd0dW5uZWxzGAYgAygLMi'
    'ouc3BsaXRyb3V0ZS52MS5TdGF0dXNSZXNwb25zZS5UdW5uZWxzRW50cnlSB3R1bm5lbHMSLgoF'
    'bGlzdHMYByADKAsyGC5zcGxpdHJvdXRlLnYxLkxpc3RDb3VudFIFbGlzdHMSOQoKYXBwbGllZF'
    '9hdBgIIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWFwcGxpZWRBdBIsChJjb25u'
    'ZWN0ZWRfc2luY2VfbXMYCSABKANSEGNvbm5lY3RlZFNpbmNlTXMSGgoId2FybmluZ3MYCiADKA'
    'lSCHdhcm5pbmdzEhQKBWVycm9yGAsgASgJUgVlcnJvchIgCgt1bmF2YWlsYWJsZRgMIAEoCVIL'
    'dW5hdmFpbGFibGUSQAoLa2lsbF9zd2l0Y2gYDSABKAsyHy5zcGxpdHJvdXRlLnYxLktpbGxTd2'
    'l0Y2hTdGF0dXNSCmtpbGxTd2l0Y2gSLQoEYXV0bxgOIAEoCzIZLnNwbGl0cm91dGUudjEuQXV0'
    'b1N0YXR1c1IEYXV0bxJBCgZ0ZXN0ZWQYECADKAsyKS5zcGxpdHJvdXRlLnYxLlN0YXR1c1Jlc3'
    'BvbnNlLlRlc3RlZEVudHJ5UgZ0ZXN0ZWQSHwoLcHJveHlfZXJyb3IYEyABKAlSCnByb3h5RXJy'
    'b3ISNgoHbGF0ZW5jeRgPIAEoCzIcLnNwbGl0cm91dGUudjEuTGF0ZW5jeVN0YXR1c1IHbGF0ZW'
    '5jeRI+CgVleGl0cxgSIAMoCzIoLnNwbGl0cm91dGUudjEuU3RhdHVzUmVzcG9uc2UuRXhpdHNF'
    'bnRyeVIFZXhpdHMSLQoEZXhpdBgRIAEoCzIZLnNwbGl0cm91dGUudjEuRXhpdFN0YXR1c1IEZX'
    'hpdBItCgR3YXJwGBQgASgLMhkuc3BsaXRyb3V0ZS52MS5XYXJwU3RhdHVzUgR3YXJwEjcKB3Ro'
    'cmVhdHMYFSADKAsyHS5zcGxpdHJvdXRlLnYxLkJsb2NrZWRSZXF1ZXN0Ugd0aHJlYXRzGlcKDF'
    'R1bm5lbHNFbnRyeRIQCgNrZXkYASABKAlSA2tleRIxCgV2YWx1ZRgCIAEoCzIbLnNwbGl0cm91'
    'dGUudjEuVHVubmVsU3RhdHVzUgV2YWx1ZToCOAEaVAoLVGVzdGVkRW50cnkSEAoDa2V5GAEgAS'
    'gJUgNrZXkSLwoFdmFsdWUYAiABKAsyGS5zcGxpdHJvdXRlLnYxLlRlc3RSZWNvcmRSBXZhbHVl'
    'OgI4ARpRCgpFeGl0c0VudHJ5EhAKA2tleRgBIAEoCVIDa2V5Ei0KBXZhbHVlGAIgASgLMhcuc3'
    'BsaXRyb3V0ZS52MS5FeGl0SW5mb1IFdmFsdWU6AjgB');

@$core.Deprecated('Use warpStatusDescriptor instead')
const WarpStatus$json = {
  '1': 'WarpStatus',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 9, '10': 'state'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `WarpStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List warpStatusDescriptor = $convert.base64Decode(
    'CgpXYXJwU3RhdHVzEhQKBXN0YXRlGAEgASgJUgVzdGF0ZRIUCgVlcnJvchgCIAEoCVIFZXJyb3'
    'I=');

@$core.Deprecated('Use exitInfoDescriptor instead')
const ExitInfo$json = {
  '1': 'ExitInfo',
  '2': [
    {'1': 'ip', '3': 1, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'country', '3': 2, '4': 1, '5': 9, '10': 'country'},
    {'1': 'provider', '3': 3, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'at_ms', '3': 4, '4': 1, '5': 3, '10': 'atMs'},
  ],
};

/// Descriptor for `ExitInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exitInfoDescriptor = $convert.base64Decode(
    'CghFeGl0SW5mbxIOCgJpcBgBIAEoCVICaXASGAoHY291bnRyeRgCIAEoCVIHY291bnRyeRIaCg'
    'hwcm92aWRlchgDIAEoCVIIcHJvdmlkZXISEwoFYXRfbXMYBCABKANSBGF0TXM=');

@$core.Deprecated('Use exitStatusDescriptor instead')
const ExitStatus$json = {
  '1': 'ExitStatus',
  '2': [
    {'1': 'ip', '3': 1, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'country', '3': 2, '4': 1, '5': 9, '10': 'country'},
    {'1': 'tunnel', '3': 3, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'at_ms', '3': 4, '4': 1, '5': 3, '10': 'atMs'},
    {'1': 'provider', '3': 5, '4': 1, '5': 9, '10': 'provider'},
  ],
};

/// Descriptor for `ExitStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exitStatusDescriptor = $convert.base64Decode(
    'CgpFeGl0U3RhdHVzEg4KAmlwGAEgASgJUgJpcBIYCgdjb3VudHJ5GAIgASgJUgdjb3VudHJ5Eh'
    'YKBnR1bm5lbBgDIAEoCVIGdHVubmVsEhMKBWF0X21zGAQgASgDUgRhdE1zEhoKCHByb3ZpZGVy'
    'GAUgASgJUghwcm92aWRlcg==');

@$core.Deprecated('Use testRecordDescriptor instead')
const TestRecord$json = {
  '1': 'TestRecord',
  '2': [
    {'1': 'ms', '3': 1, '4': 1, '5': 5, '10': 'ms'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {'1': 'detail', '3': 3, '4': 1, '5': 9, '10': 'detail'},
    {'1': 'at_ms', '3': 4, '4': 1, '5': 3, '10': 'atMs'},
    {'1': 'method', '3': 5, '4': 1, '5': 9, '10': 'method'},
    {'1': 'url', '3': 6, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `TestRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testRecordDescriptor = $convert.base64Decode(
    'CgpUZXN0UmVjb3JkEg4KAm1zGAEgASgFUgJtcxIUCgVlcnJvchgCIAEoCVIFZXJyb3ISFgoGZG'
    'V0YWlsGAMgASgJUgZkZXRhaWwSEwoFYXRfbXMYBCABKANSBGF0TXMSFgoGbWV0aG9kGAUgASgJ'
    'UgZtZXRob2QSEAoDdXJsGAYgASgJUgN1cmw=');

@$core.Deprecated('Use latencySpecDescriptor instead')
const LatencySpec$json = {
  '1': 'LatencySpec',
  '2': [
    {'1': 'method', '3': 1, '4': 1, '5': 9, '10': 'method'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
    {'1': 'timeout_ms', '3': 3, '4': 1, '5': 5, '10': 'timeoutMs'},
    {'1': 'interval_sec', '3': 4, '4': 1, '5': 5, '10': 'intervalSec'},
  ],
};

/// Descriptor for `LatencySpec`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List latencySpecDescriptor = $convert.base64Decode(
    'CgtMYXRlbmN5U3BlYxIWCgZtZXRob2QYASABKAlSBm1ldGhvZBIQCgN1cmwYAiABKAlSA3VybB'
    'IdCgp0aW1lb3V0X21zGAMgASgFUgl0aW1lb3V0TXMSIQoMaW50ZXJ2YWxfc2VjGAQgASgFUgtp'
    'bnRlcnZhbFNlYw==');

@$core.Deprecated('Use latencyStatusDescriptor instead')
const LatencyStatus$json = {
  '1': 'LatencyStatus',
  '2': [
    {'1': 'tunnel', '3': 1, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'at_ms', '3': 2, '4': 1, '5': 3, '10': 'atMs'},
    {'1': 'ping_ms', '3': 3, '4': 1, '5': 5, '10': 'pingMs'},
    {'1': 'jitter_ms', '3': 4, '4': 1, '5': 5, '10': 'jitterMs'},
    {'1': 'loss_pct', '3': 5, '4': 1, '5': 5, '10': 'lossPct'},
    {'1': 'sent', '3': 6, '4': 1, '5': 5, '10': 'sent'},
    {'1': 'running', '3': 7, '4': 1, '5': 8, '10': 'running'},
    {'1': 'down', '3': 8, '4': 1, '5': 8, '10': 'down'},
  ],
};

/// Descriptor for `LatencyStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List latencyStatusDescriptor = $convert.base64Decode(
    'Cg1MYXRlbmN5U3RhdHVzEhYKBnR1bm5lbBgBIAEoCVIGdHVubmVsEhMKBWF0X21zGAIgASgDUg'
    'RhdE1zEhcKB3BpbmdfbXMYAyABKAVSBnBpbmdNcxIbCglqaXR0ZXJfbXMYBCABKAVSCGppdHRl'
    'ck1zEhkKCGxvc3NfcGN0GAUgASgFUgdsb3NzUGN0EhIKBHNlbnQYBiABKAVSBHNlbnQSGAoHcn'
    'VubmluZxgHIAEoCFIHcnVubmluZxISCgRkb3duGAggASgIUgRkb3du');

@$core.Deprecated('Use runLatencyRequestDescriptor instead')
const RunLatencyRequest$json = {
  '1': 'RunLatencyRequest',
};

/// Descriptor for `RunLatencyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List runLatencyRequestDescriptor =
    $convert.base64Decode('ChFSdW5MYXRlbmN5UmVxdWVzdA==');

@$core.Deprecated('Use runLatencyResponseDescriptor instead')
const RunLatencyResponse$json = {
  '1': 'RunLatencyResponse',
};

/// Descriptor for `RunLatencyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List runLatencyResponseDescriptor =
    $convert.base64Decode('ChJSdW5MYXRlbmN5UmVzcG9uc2U=');

@$core.Deprecated('Use autoStatusDescriptor instead')
const AutoStatus$json = {
  '1': 'AutoStatus',
  '2': [
    {'1': 'current', '3': 1, '4': 1, '5': 9, '10': 'current'},
    {'1': 'active', '3': 2, '4': 3, '5': 9, '10': 'active'},
    {
      '1': 'results',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.AutoStatus.ResultsEntry',
      '10': 'results'
    },
    {'1': 'pass_at_ms', '3': 4, '4': 1, '5': 3, '10': 'passAtMs'},
    {'1': 'checking', '3': 5, '4': 1, '5': 8, '10': 'checking'},
    {'1': 'note', '3': 6, '4': 1, '5': 9, '10': 'note'},
    {'1': 'switch_from', '3': 7, '4': 1, '5': 9, '10': 'switchFrom'},
    {'1': 'switch_reason', '3': 8, '4': 1, '5': 9, '10': 'switchReason'},
    {'1': 'switch_at_ms', '3': 9, '4': 1, '5': 3, '10': 'switchAtMs'},
    {'1': 'pooled', '3': 10, '4': 1, '5': 8, '10': 'pooled'},
    {
      '1': 'speeds',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.AutoStatus.SpeedsEntry',
      '10': 'speeds'
    },
  ],
  '3': [AutoStatus_ResultsEntry$json, AutoStatus_SpeedsEntry$json],
};

@$core.Deprecated('Use autoStatusDescriptor instead')
const AutoStatus_ResultsEntry$json = {
  '1': 'ResultsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use autoStatusDescriptor instead')
const AutoStatus_SpeedsEntry$json = {
  '1': 'SpeedsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `AutoStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List autoStatusDescriptor = $convert.base64Decode(
    'CgpBdXRvU3RhdHVzEhgKB2N1cnJlbnQYASABKAlSB2N1cnJlbnQSFgoGYWN0aXZlGAIgAygJUg'
    'ZhY3RpdmUSQAoHcmVzdWx0cxgDIAMoCzImLnNwbGl0cm91dGUudjEuQXV0b1N0YXR1cy5SZXN1'
    'bHRzRW50cnlSB3Jlc3VsdHMSHAoKcGFzc19hdF9tcxgEIAEoA1IIcGFzc0F0TXMSGgoIY2hlY2'
    'tpbmcYBSABKAhSCGNoZWNraW5nEhIKBG5vdGUYBiABKAlSBG5vdGUSHwoLc3dpdGNoX2Zyb20Y'
    'ByABKAlSCnN3aXRjaEZyb20SIwoNc3dpdGNoX3JlYXNvbhgIIAEoCVIMc3dpdGNoUmVhc29uEi'
    'AKDHN3aXRjaF9hdF9tcxgJIAEoA1IKc3dpdGNoQXRNcxIWCgZwb29sZWQYCiABKAhSBnBvb2xl'
    'ZBI9CgZzcGVlZHMYCyADKAsyJS5zcGxpdHJvdXRlLnYxLkF1dG9TdGF0dXMuU3BlZWRzRW50cn'
    'lSBnNwZWVkcxo6CgxSZXN1bHRzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiAB'
    'KAVSBXZhbHVlOgI4ARo5CgtTcGVlZHNFbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZR'
    'gCIAEoBVIFdmFsdWU6AjgB');

@$core.Deprecated('Use tunnelStatusDescriptor instead')
const TunnelStatus$json = {
  '1': 'TunnelStatus',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 9, '10': 'state'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {'1': 'need', '3': 3, '4': 1, '5': 9, '10': 'need'},
    {'1': 'local_ip', '3': 4, '4': 1, '5': 9, '10': 'localIp'},
    {'1': 'remote_ip', '3': 5, '4': 1, '5': 9, '10': 'remoteIp'},
    {
      '1': 'since',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'since'
    },
  ],
};

/// Descriptor for `TunnelStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tunnelStatusDescriptor = $convert.base64Decode(
    'CgxUdW5uZWxTdGF0dXMSFAoFc3RhdGUYASABKAlSBXN0YXRlEhQKBWVycm9yGAIgASgJUgVlcn'
    'JvchISCgRuZWVkGAMgASgJUgRuZWVkEhkKCGxvY2FsX2lwGAQgASgJUgdsb2NhbElwEhsKCXJl'
    'bW90ZV9pcBgFIAEoCVIIcmVtb3RlSXASMAoFc2luY2UYBiABKAsyGi5nb29nbGUucHJvdG9idW'
    'YuVGltZXN0YW1wUgVzaW5jZQ==');

@$core.Deprecated('Use listCountDescriptor instead')
const ListCount$json = {
  '1': 'ListCount',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'entries', '3': 3, '4': 1, '5': 5, '10': 'entries'},
  ],
};

/// Descriptor for `ListCount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listCountDescriptor = $convert.base64Decode(
    'CglMaXN0Q291bnQSEgoEbmFtZRgBIAEoCVIEbmFtZRIWCgZhY3Rpb24YAiABKAlSBmFjdGlvbh'
    'IYCgdlbnRyaWVzGAMgASgFUgdlbnRyaWVz');

@$core.Deprecated('Use killSwitchStatusDescriptor instead')
const KillSwitchStatus$json = {
  '1': 'KillSwitchStatus',
  '2': [
    {'1': 'armed', '3': 1, '4': 1, '5': 8, '10': 'armed'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `KillSwitchStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List killSwitchStatusDescriptor = $convert.base64Decode(
    'ChBLaWxsU3dpdGNoU3RhdHVzEhQKBWFybWVkGAEgASgIUgVhcm1lZBIUCgVlcnJvchgCIAEoCV'
    'IFZXJyb3I=');

@$core.Deprecated('Use answerRequestDescriptor instead')
const AnswerRequest$json = {
  '1': 'AnswerRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 3, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `AnswerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerRequestDescriptor = $convert.base64Decode(
    'Cg1BbnN3ZXJSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm'
    '5hbWUSGgoIcGFzc3dvcmQYAyABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use answerResponseDescriptor instead')
const AnswerResponse$json = {
  '1': 'AnswerResponse',
};

/// Descriptor for `AnswerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerResponseDescriptor =
    $convert.base64Decode('Cg5BbnN3ZXJSZXNwb25zZQ==');

@$core.Deprecated('Use testRequestDescriptor instead')
const TestRequest$json = {
  '1': 'TestRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'method', '3': 2, '4': 1, '5': 9, '10': 'method'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {'1': 'timeout_ms', '3': 4, '4': 1, '5': 5, '10': 'timeoutMs'},
  ],
};

/// Descriptor for `TestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testRequestDescriptor = $convert.base64Decode(
    'CgtUZXN0UmVxdWVzdBIQCgNpZHMYASADKAlSA2lkcxIWCgZtZXRob2QYAiABKAlSBm1ldGhvZB'
    'IQCgN1cmwYAyABKAlSA3VybBIdCgp0aW1lb3V0X21zGAQgASgFUgl0aW1lb3V0TXM=');

@$core.Deprecated('Use testResponseDescriptor instead')
const TestResponse$json = {
  '1': 'TestResponse',
  '2': [
    {
      '1': 'results',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.TestResponse.ResultsEntry',
      '10': 'results'
    },
  ],
  '3': [TestResponse_ResultsEntry$json],
};

@$core.Deprecated('Use testResponseDescriptor instead')
const TestResponse_ResultsEntry$json = {
  '1': 'ResultsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TestResult',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `TestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testResponseDescriptor = $convert.base64Decode(
    'CgxUZXN0UmVzcG9uc2USQgoHcmVzdWx0cxgBIAMoCzIoLnNwbGl0cm91dGUudjEuVGVzdFJlc3'
    'BvbnNlLlJlc3VsdHNFbnRyeVIHcmVzdWx0cxpVCgxSZXN1bHRzRW50cnkSEAoDa2V5GAEgASgJ'
    'UgNrZXkSLwoFdmFsdWUYAiABKAsyGS5zcGxpdHJvdXRlLnYxLlRlc3RSZXN1bHRSBXZhbHVlOg'
    'I4AQ==');

@$core.Deprecated('Use testResultDescriptor instead')
const TestResult$json = {
  '1': 'TestResult',
  '2': [
    {'1': 'ms', '3': 1, '4': 1, '5': 5, '10': 'ms'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {'1': 'detail', '3': 3, '4': 1, '5': 9, '10': 'detail'},
  ],
};

/// Descriptor for `TestResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testResultDescriptor = $convert.base64Decode(
    'CgpUZXN0UmVzdWx0Eg4KAm1zGAEgASgFUgJtcxIUCgVlcnJvchgCIAEoCVIFZXJyb3ISFgoGZG'
    'V0YWlsGAMgASgJUgZkZXRhaWw=');

@$core.Deprecated('Use serverCountriesRequestDescriptor instead')
const ServerCountriesRequest$json = {
  '1': 'ServerCountriesRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
  ],
};

/// Descriptor for `ServerCountriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverCountriesRequestDescriptor = $convert
    .base64Decode('ChZTZXJ2ZXJDb3VudHJpZXNSZXF1ZXN0EhAKA2lkcxgBIAMoCVIDaWRz');

@$core.Deprecated('Use serverCountriesResponseDescriptor instead')
const ServerCountriesResponse$json = {
  '1': 'ServerCountriesResponse',
  '2': [
    {
      '1': 'countries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.ServerCountriesResponse.CountriesEntry',
      '10': 'countries'
    },
  ],
  '3': [ServerCountriesResponse_CountriesEntry$json],
};

@$core.Deprecated('Use serverCountriesResponseDescriptor instead')
const ServerCountriesResponse_CountriesEntry$json = {
  '1': 'CountriesEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `ServerCountriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverCountriesResponseDescriptor = $convert.base64Decode(
    'ChdTZXJ2ZXJDb3VudHJpZXNSZXNwb25zZRJTCgljb3VudHJpZXMYASADKAsyNS5zcGxpdHJvdX'
    'RlLnYxLlNlcnZlckNvdW50cmllc1Jlc3BvbnNlLkNvdW50cmllc0VudHJ5Ugljb3VudHJpZXMa'
    'PAoOQ291bnRyaWVzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKAlSBXZhbH'
    'VlOgI4AQ==');

@$core.Deprecated('Use trafficRequestDescriptor instead')
const TrafficRequest$json = {
  '1': 'TrafficRequest',
  '2': [
    {'1': 'since_bucket', '3': 1, '4': 1, '5': 3, '10': 'sinceBucket'},
    {'1': 'since_speed_ms', '3': 2, '4': 1, '5': 3, '10': 'sinceSpeedMs'},
  ],
};

/// Descriptor for `TrafficRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List trafficRequestDescriptor = $convert.base64Decode(
    'Cg5UcmFmZmljUmVxdWVzdBIhCgxzaW5jZV9idWNrZXQYASABKANSC3NpbmNlQnVja2V0EiQKDn'
    'NpbmNlX3NwZWVkX21zGAIgASgDUgxzaW5jZVNwZWVkTXM=');

@$core.Deprecated('Use trafficResponseDescriptor instead')
const TrafficResponse$json = {
  '1': 'TrafficResponse',
  '2': [
    {'1': 'recording', '3': 1, '4': 1, '5': 8, '10': 'recording'},
    {
      '1': 'buckets',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.TrafficBucket',
      '10': 'buckets'
    },
    {
      '1': 'speeds',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.SpeedSample',
      '10': 'speeds'
    },
    {
      '1': 'session',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TrafficSession',
      '10': 'session'
    },
  ],
};

/// Descriptor for `TrafficResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List trafficResponseDescriptor = $convert.base64Decode(
    'Cg9UcmFmZmljUmVzcG9uc2USHAoJcmVjb3JkaW5nGAEgASgIUglyZWNvcmRpbmcSNgoHYnVja2'
    'V0cxgCIAMoCzIcLnNwbGl0cm91dGUudjEuVHJhZmZpY0J1Y2tldFIHYnVja2V0cxIyCgZzcGVl'
    'ZHMYAyADKAsyGi5zcGxpdHJvdXRlLnYxLlNwZWVkU2FtcGxlUgZzcGVlZHMSNwoHc2Vzc2lvbh'
    'gEIAEoCzIdLnNwbGl0cm91dGUudjEuVHJhZmZpY1Nlc3Npb25SB3Nlc3Npb24=');

@$core.Deprecated('Use trafficBucketDescriptor instead')
const TrafficBucket$json = {
  '1': 'TrafficBucket',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 3, '10': 'bucket'},
    {'1': 'direct_down', '3': 2, '4': 1, '5': 3, '10': 'directDown'},
    {'1': 'direct_up', '3': 3, '4': 1, '5': 3, '10': 'directUp'},
    {'1': 'proxy_down', '3': 4, '4': 1, '5': 3, '10': 'proxyDown'},
    {'1': 'proxy_up', '3': 5, '4': 1, '5': 3, '10': 'proxyUp'},
    {'1': 'peak_down', '3': 6, '4': 1, '5': 3, '10': 'peakDown'},
    {'1': 'peak_up', '3': 7, '4': 1, '5': 3, '10': 'peakUp'},
  ],
};

/// Descriptor for `TrafficBucket`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List trafficBucketDescriptor = $convert.base64Decode(
    'Cg1UcmFmZmljQnVja2V0EhYKBmJ1Y2tldBgBIAEoA1IGYnVja2V0Eh8KC2RpcmVjdF9kb3duGA'
    'IgASgDUgpkaXJlY3REb3duEhsKCWRpcmVjdF91cBgDIAEoA1IIZGlyZWN0VXASHQoKcHJveHlf'
    'ZG93bhgEIAEoA1IJcHJveHlEb3duEhkKCHByb3h5X3VwGAUgASgDUgdwcm94eVVwEhsKCXBlYW'
    'tfZG93bhgGIAEoA1IIcGVha0Rvd24SFwoHcGVha191cBgHIAEoA1IGcGVha1Vw');

@$core.Deprecated('Use usageRequestDescriptor instead')
const UsageRequest$json = {
  '1': 'UsageRequest',
  '2': [
    {'1': 'since_slot', '3': 1, '4': 1, '5': 3, '10': 'sinceSlot'},
  ],
};

/// Descriptor for `UsageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usageRequestDescriptor = $convert.base64Decode(
    'CgxVc2FnZVJlcXVlc3QSHQoKc2luY2Vfc2xvdBgBIAEoA1IJc2luY2VTbG90');

@$core.Deprecated('Use usageResponseDescriptor instead')
const UsageResponse$json = {
  '1': 'UsageResponse',
  '2': [
    {'1': 'recording', '3': 1, '4': 1, '5': 8, '10': 'recording'},
    {
      '1': 'entries',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.UsageEntry',
      '10': 'entries'
    },
  ],
};

/// Descriptor for `UsageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usageResponseDescriptor = $convert.base64Decode(
    'Cg1Vc2FnZVJlc3BvbnNlEhwKCXJlY29yZGluZxgBIAEoCFIJcmVjb3JkaW5nEjMKB2VudHJpZX'
    'MYAiADKAsyGS5zcGxpdHJvdXRlLnYxLlVzYWdlRW50cnlSB2VudHJpZXM=');

@$core.Deprecated('Use usageEntryDescriptor instead')
const UsageEntry$json = {
  '1': 'UsageEntry',
  '2': [
    {'1': 'slot', '3': 1, '4': 1, '5': 3, '10': 'slot'},
    {'1': 'app', '3': 2, '4': 1, '5': 9, '10': 'app'},
    {'1': 'site', '3': 3, '4': 1, '5': 9, '10': 'site'},
    {'1': 'direct', '3': 4, '4': 1, '5': 8, '10': 'direct'},
    {'1': 'pooled', '3': 5, '4': 1, '5': 8, '10': 'pooled'},
    {'1': 'tunnel', '3': 6, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'up', '3': 7, '4': 1, '5': 3, '10': 'up'},
    {'1': 'down', '3': 8, '4': 1, '5': 3, '10': 'down'},
  ],
};

/// Descriptor for `UsageEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usageEntryDescriptor = $convert.base64Decode(
    'CgpVc2FnZUVudHJ5EhIKBHNsb3QYASABKANSBHNsb3QSEAoDYXBwGAIgASgJUgNhcHASEgoEc2'
    'l0ZRgDIAEoCVIEc2l0ZRIWCgZkaXJlY3QYBCABKAhSBmRpcmVjdBIWCgZwb29sZWQYBSABKAhS'
    'BnBvb2xlZBIWCgZ0dW5uZWwYBiABKAlSBnR1bm5lbBIOCgJ1cBgHIAEoA1ICdXASEgoEZG93bh'
    'gIIAEoA1IEZG93bg==');

@$core.Deprecated('Use trafficSessionDescriptor instead')
const TrafficSession$json = {
  '1': 'TrafficSession',
  '2': [
    {'1': 'since_ms', '3': 1, '4': 1, '5': 3, '10': 'sinceMs'},
    {'1': 'down', '3': 2, '4': 1, '5': 3, '10': 'down'},
    {'1': 'up', '3': 3, '4': 1, '5': 3, '10': 'up'},
    {'1': 'peak_down', '3': 4, '4': 1, '5': 3, '10': 'peakDown'},
    {'1': 'peak_up', '3': 5, '4': 1, '5': 3, '10': 'peakUp'},
  ],
};

/// Descriptor for `TrafficSession`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List trafficSessionDescriptor = $convert.base64Decode(
    'Cg5UcmFmZmljU2Vzc2lvbhIZCghzaW5jZV9tcxgBIAEoA1IHc2luY2VNcxISCgRkb3duGAIgAS'
    'gDUgRkb3duEg4KAnVwGAMgASgDUgJ1cBIbCglwZWFrX2Rvd24YBCABKANSCHBlYWtEb3duEhcK'
    'B3BlYWtfdXAYBSABKANSBnBlYWtVcA==');

@$core.Deprecated('Use speedSampleDescriptor instead')
const SpeedSample$json = {
  '1': 'SpeedSample',
  '2': [
    {'1': 't_ms', '3': 1, '4': 1, '5': 3, '10': 'tMs'},
    {'1': 'down', '3': 2, '4': 1, '5': 3, '10': 'down'},
    {'1': 'up', '3': 3, '4': 1, '5': 3, '10': 'up'},
  ],
};

/// Descriptor for `SpeedSample`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List speedSampleDescriptor = $convert.base64Decode(
    'CgtTcGVlZFNhbXBsZRIRCgR0X21zGAEgASgDUgN0TXMSEgoEZG93bhgCIAEoA1IEZG93bhIOCg'
    'J1cBgDIAEoA1ICdXA=');

@$core.Deprecated('Use logsRequestDescriptor instead')
const LogsRequest$json = {
  '1': 'LogsRequest',
};

/// Descriptor for `LogsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logsRequestDescriptor =
    $convert.base64Decode('CgtMb2dzUmVxdWVzdA==');

@$core.Deprecated('Use logsResponseDescriptor instead')
const LogsResponse$json = {
  '1': 'LogsResponse',
  '2': [
    {'1': 'lines', '3': 1, '4': 3, '5': 9, '10': 'lines'},
    {'1': 'at_ms', '3': 2, '4': 3, '5': 3, '10': 'atMs'},
  ],
};

/// Descriptor for `LogsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logsResponseDescriptor = $convert.base64Decode(
    'CgxMb2dzUmVzcG9uc2USFAoFbGluZXMYASADKAlSBWxpbmVzEhMKBWF0X21zGAIgAygDUgRhdE'
    '1z');

@$core.Deprecated('Use routeTestRequestDescriptor instead')
const RouteTestRequest$json = {
  '1': 'RouteTestRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `RouteTestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List routeTestRequestDescriptor = $convert
    .base64Decode('ChBSb3V0ZVRlc3RSZXF1ZXN0EhQKBXF1ZXJ5GAEgASgJUgVxdWVyeQ==');

@$core.Deprecated('Use routeResultDescriptor instead')
const RouteResult$json = {
  '1': 'RouteResult',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'list', '3': 2, '4': 1, '5': 9, '10': 'list'},
    {'1': 'action', '3': 3, '4': 1, '5': 9, '10': 'action'},
    {'1': 'tunnel', '3': 4, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'notes', '3': 5, '4': 3, '5': 9, '10': 'notes'},
    {'1': 'address', '3': 6, '4': 1, '5': 9, '10': 'address'},
    {'1': 'unresolved', '3': 7, '4': 1, '5': 9, '10': 'unresolved'},
  ],
};

/// Descriptor for `RouteResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List routeResultDescriptor = $convert.base64Decode(
    'CgtSb3V0ZVJlc3VsdBISCgRraW5kGAEgASgJUgRraW5kEhIKBGxpc3QYAiABKAlSBGxpc3QSFg'
    'oGYWN0aW9uGAMgASgJUgZhY3Rpb24SFgoGdHVubmVsGAQgASgJUgZ0dW5uZWwSFAoFbm90ZXMY'
    'BSADKAlSBW5vdGVzEhgKB2FkZHJlc3MYBiABKAlSB2FkZHJlc3MSHgoKdW5yZXNvbHZlZBgHIA'
    'EoCVIKdW5yZXNvbHZlZA==');

@$core.Deprecated('Use connectionsRequestDescriptor instead')
const ConnectionsRequest$json = {
  '1': 'ConnectionsRequest',
  '2': [
    {'1': 'closed_since_ms', '3': 1, '4': 1, '5': 3, '10': 'closedSinceMs'},
  ],
};

/// Descriptor for `ConnectionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectionsRequestDescriptor = $convert.base64Decode(
    'ChJDb25uZWN0aW9uc1JlcXVlc3QSJgoPY2xvc2VkX3NpbmNlX21zGAEgASgDUg1jbG9zZWRTaW'
    '5jZU1z');

@$core.Deprecated('Use connectionsResponseDescriptor instead')
const ConnectionsResponse$json = {
  '1': 'ConnectionsResponse',
  '2': [
    {'1': 'running', '3': 1, '4': 1, '5': 8, '10': 'running'},
    {'1': 'now_ms', '3': 2, '4': 1, '5': 3, '10': 'nowMs'},
    {
      '1': 'connections',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.Connection',
      '10': 'connections'
    },
    {
      '1': 'blocked',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.BlockedRequest',
      '10': 'blocked'
    },
  ],
};

/// Descriptor for `ConnectionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectionsResponseDescriptor = $convert.base64Decode(
    'ChNDb25uZWN0aW9uc1Jlc3BvbnNlEhgKB3J1bm5pbmcYASABKAhSB3J1bm5pbmcSFQoGbm93X2'
    '1zGAIgASgDUgVub3dNcxI7Cgtjb25uZWN0aW9ucxgDIAMoCzIZLnNwbGl0cm91dGUudjEuQ29u'
    'bmVjdGlvblILY29ubmVjdGlvbnMSNwoHYmxvY2tlZBgEIAMoCzIdLnNwbGl0cm91dGUudjEuQm'
    'xvY2tlZFJlcXVlc3RSB2Jsb2NrZWQ=');

@$core.Deprecated('Use blockedRequestDescriptor instead')
const BlockedRequest$json = {
  '1': 'BlockedRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
    {'1': 'host', '3': 3, '4': 1, '5': 9, '10': 'host'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'port', '3': 5, '4': 1, '5': 13, '10': 'port'},
    {'1': 'app', '3': 6, '4': 1, '5': 9, '10': 'app'},
    {'1': 'rule', '3': 7, '4': 1, '5': 9, '10': 'rule'},
    {'1': 'list', '3': 8, '4': 1, '5': 9, '10': 'list'},
    {'1': 'count', '3': 9, '4': 1, '5': 3, '10': 'count'},
    {'1': 'first_ms', '3': 10, '4': 1, '5': 3, '10': 'firstMs'},
    {'1': 'last_ms', '3': 11, '4': 1, '5': 3, '10': 'lastMs'},
    {'1': 'protocol', '3': 12, '4': 1, '5': 9, '10': 'protocol'},
  ],
};

/// Descriptor for `BlockedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blockedRequestDescriptor = $convert.base64Decode(
    'Cg5CbG9ja2VkUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSGAoHbmV0d29yaxgCIAEoCVIHbmV0d2'
    '9yaxISCgRob3N0GAMgASgJUgRob3N0EhgKB2FkZHJlc3MYBCABKAlSB2FkZHJlc3MSEgoEcG9y'
    'dBgFIAEoDVIEcG9ydBIQCgNhcHAYBiABKAlSA2FwcBISCgRydWxlGAcgASgJUgRydWxlEhIKBG'
    'xpc3QYCCABKAlSBGxpc3QSFAoFY291bnQYCSABKANSBWNvdW50EhkKCGZpcnN0X21zGAogASgD'
    'UgdmaXJzdE1zEhcKB2xhc3RfbXMYCyABKANSBmxhc3RNcxIaCghwcm90b2NvbBgMIAEoCVIIcH'
    'JvdG9jb2w=');

@$core.Deprecated('Use connectionDescriptor instead')
const Connection$json = {
  '1': 'Connection',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
    {'1': 'host', '3': 3, '4': 1, '5': 9, '10': 'host'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'port', '3': 5, '4': 1, '5': 13, '10': 'port'},
    {'1': 'source', '3': 6, '4': 1, '5': 9, '10': 'source'},
    {'1': 'app', '3': 7, '4': 1, '5': 9, '10': 'app'},
    {'1': 'protocol', '3': 8, '4': 1, '5': 9, '10': 'protocol'},
    {'1': 'rule', '3': 9, '4': 1, '5': 9, '10': 'rule'},
    {'1': 'list', '3': 10, '4': 1, '5': 9, '10': 'list'},
    {'1': 'direct', '3': 11, '4': 1, '5': 8, '10': 'direct'},
    {'1': 'tunnel', '3': 12, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'pooled', '3': 13, '4': 1, '5': 8, '10': 'pooled'},
    {'1': 'up', '3': 14, '4': 1, '5': 3, '10': 'up'},
    {'1': 'down', '3': 15, '4': 1, '5': 3, '10': 'down'},
    {'1': 'started_ms', '3': 16, '4': 1, '5': 3, '10': 'startedMs'},
    {'1': 'closed_ms', '3': 17, '4': 1, '5': 3, '10': 'closedMs'},
  ],
};

/// Descriptor for `Connection`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectionDescriptor = $convert.base64Decode(
    'CgpDb25uZWN0aW9uEg4KAmlkGAEgASgJUgJpZBIYCgduZXR3b3JrGAIgASgJUgduZXR3b3JrEh'
    'IKBGhvc3QYAyABKAlSBGhvc3QSGAoHYWRkcmVzcxgEIAEoCVIHYWRkcmVzcxISCgRwb3J0GAUg'
    'ASgNUgRwb3J0EhYKBnNvdXJjZRgGIAEoCVIGc291cmNlEhAKA2FwcBgHIAEoCVIDYXBwEhoKCH'
    'Byb3RvY29sGAggASgJUghwcm90b2NvbBISCgRydWxlGAkgASgJUgRydWxlEhIKBGxpc3QYCiAB'
    'KAlSBGxpc3QSFgoGZGlyZWN0GAsgASgIUgZkaXJlY3QSFgoGdHVubmVsGAwgASgJUgZ0dW5uZW'
    'wSFgoGcG9vbGVkGA0gASgIUgZwb29sZWQSDgoCdXAYDiABKANSAnVwEhIKBGRvd24YDyABKANS'
    'BGRvd24SHQoKc3RhcnRlZF9tcxgQIAEoA1IJc3RhcnRlZE1zEhsKCWNsb3NlZF9tcxgRIAEoA1'
    'IIY2xvc2VkTXM=');

@$core.Deprecated('Use closeConnectionsRequestDescriptor instead')
const CloseConnectionsRequest$json = {
  '1': 'CloseConnectionsRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
  ],
};

/// Descriptor for `CloseConnectionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeConnectionsRequestDescriptor =
    $convert.base64Decode(
        'ChdDbG9zZUNvbm5lY3Rpb25zUmVxdWVzdBIQCgNpZHMYASADKAlSA2lkcw==');

@$core.Deprecated('Use closeConnectionsResponseDescriptor instead')
const CloseConnectionsResponse$json = {
  '1': 'CloseConnectionsResponse',
};

/// Descriptor for `CloseConnectionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeConnectionsResponseDescriptor =
    $convert.base64Decode('ChhDbG9zZUNvbm5lY3Rpb25zUmVzcG9uc2U=');

@$core.Deprecated('Use exitIpRequestDescriptor instead')
const ExitIpRequest$json = {
  '1': 'ExitIpRequest',
};

/// Descriptor for `ExitIpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exitIpRequestDescriptor =
    $convert.base64Decode('Cg1FeGl0SXBSZXF1ZXN0');

@$core.Deprecated('Use exitIpResponseDescriptor instead')
const ExitIpResponse$json = {
  '1': 'ExitIpResponse',
  '2': [
    {'1': 'ip', '3': 1, '4': 1, '5': 9, '10': 'ip'},
    {'1': 'country', '3': 2, '4': 1, '5': 9, '10': 'country'},
    {'1': 'provider', '3': 3, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'asn', '3': 4, '4': 1, '5': 13, '10': 'asn'},
  ],
};

/// Descriptor for `ExitIpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exitIpResponseDescriptor = $convert.base64Decode(
    'Cg5FeGl0SXBSZXNwb25zZRIOCgJpcBgBIAEoCVICaXASGAoHY291bnRyeRgCIAEoCVIHY291bn'
    'RyeRIaCghwcm92aWRlchgDIAEoCVIIcHJvdmlkZXISEAoDYXNuGAQgASgNUgNhc24=');

@$core.Deprecated('Use directIpRequestDescriptor instead')
const DirectIpRequest$json = {
  '1': 'DirectIpRequest',
};

/// Descriptor for `DirectIpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directIpRequestDescriptor =
    $convert.base64Decode('Cg9EaXJlY3RJcFJlcXVlc3Q=');

@$core.Deprecated('Use speedTestRequestDescriptor instead')
const SpeedTestRequest$json = {
  '1': 'SpeedTestRequest',
};

/// Descriptor for `SpeedTestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List speedTestRequestDescriptor =
    $convert.base64Decode('ChBTcGVlZFRlc3RSZXF1ZXN0');

@$core.Deprecated('Use speedTestEventDescriptor instead')
const SpeedTestEvent$json = {
  '1': 'SpeedTestEvent',
  '2': [
    {'1': 'phase', '3': 1, '4': 1, '5': 9, '10': 'phase'},
    {'1': 'progress', '3': 2, '4': 1, '5': 1, '10': 'progress'},
    {'1': 'ping_ms', '3': 3, '4': 1, '5': 1, '10': 'pingMs'},
    {'1': 'jitter_ms', '3': 4, '4': 1, '5': 1, '10': 'jitterMs'},
    {'1': 'down', '3': 5, '4': 1, '5': 1, '10': 'down'},
    {'1': 'up', '3': 6, '4': 1, '5': 1, '10': 'up'},
    {'1': 'used', '3': 7, '4': 1, '5': 3, '10': 'used'},
    {'1': 'place', '3': 8, '4': 1, '5': 9, '10': 'place'},
    {'1': 'tunnel', '3': 9, '4': 1, '5': 9, '10': 'tunnel'},
    {'1': 'direct', '3': 10, '4': 1, '5': 8, '10': 'direct'},
    {
      '1': 'loss_percent',
      '3': 11,
      '4': 1,
      '5': 1,
      '9': 0,
      '10': 'lossPercent',
      '17': true
    },
    {'1': 'provider', '3': 12, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'down_ping_ms', '3': 13, '4': 1, '5': 1, '10': 'downPingMs'},
    {'1': 'up_ping_ms', '3': 14, '4': 1, '5': 1, '10': 'upPingMs'},
  ],
  '8': [
    {'1': '_loss_percent'},
  ],
};

/// Descriptor for `SpeedTestEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List speedTestEventDescriptor = $convert.base64Decode(
    'Cg5TcGVlZFRlc3RFdmVudBIUCgVwaGFzZRgBIAEoCVIFcGhhc2USGgoIcHJvZ3Jlc3MYAiABKA'
    'FSCHByb2dyZXNzEhcKB3BpbmdfbXMYAyABKAFSBnBpbmdNcxIbCglqaXR0ZXJfbXMYBCABKAFS'
    'CGppdHRlck1zEhIKBGRvd24YBSABKAFSBGRvd24SDgoCdXAYBiABKAFSAnVwEhIKBHVzZWQYBy'
    'ABKANSBHVzZWQSFAoFcGxhY2UYCCABKAlSBXBsYWNlEhYKBnR1bm5lbBgJIAEoCVIGdHVubmVs'
    'EhYKBmRpcmVjdBgKIAEoCFIGZGlyZWN0EiYKDGxvc3NfcGVyY2VudBgLIAEoAUgAUgtsb3NzUG'
    'VyY2VudIgBARIaCghwcm92aWRlchgMIAEoCVIIcHJvdmlkZXISIAoMZG93bl9waW5nX21zGA0g'
    'ASgBUgpkb3duUGluZ01zEhwKCnVwX3BpbmdfbXMYDiABKAFSCHVwUGluZ01zQg8KDV9sb3NzX3'
    'BlcmNlbnQ=');

@$core.Deprecated('Use restartRequestDescriptor instead')
const RestartRequest$json = {
  '1': 'RestartRequest',
};

/// Descriptor for `RestartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restartRequestDescriptor =
    $convert.base64Decode('Cg5SZXN0YXJ0UmVxdWVzdA==');

@$core.Deprecated('Use restartResponseDescriptor instead')
const RestartResponse$json = {
  '1': 'RestartResponse',
};

/// Descriptor for `RestartResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restartResponseDescriptor =
    $convert.base64Decode('Cg9SZXN0YXJ0UmVzcG9uc2U=');

@$core.Deprecated('Use usageDescriptor instead')
const Usage$json = {
  '1': 'Usage',
  '2': [
    {'1': 'upload', '3': 1, '4': 1, '5': 3, '10': 'upload'},
    {'1': 'download', '3': 2, '4': 1, '5': 3, '10': 'download'},
    {'1': 'total', '3': 3, '4': 1, '5': 3, '10': 'total'},
    {'1': 'expire', '3': 4, '4': 1, '5': 3, '10': 'expire'},
  ],
};

/// Descriptor for `Usage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usageDescriptor = $convert.base64Decode(
    'CgVVc2FnZRIWCgZ1cGxvYWQYASABKANSBnVwbG9hZBIaCghkb3dubG9hZBgCIAEoA1IIZG93bm'
    'xvYWQSFAoFdG90YWwYAyABKANSBXRvdGFsEhYKBmV4cGlyZRgEIAEoA1IGZXhwaXJl');

@$core.Deprecated('Use checkProfileRequestDescriptor instead')
const CheckProfileRequest$json = {
  '1': 'CheckProfileRequest',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `CheckProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkProfileRequestDescriptor = $convert
    .base64Decode('ChNDaGVja1Byb2ZpbGVSZXF1ZXN0EhIKBHRleHQYASABKAlSBHRleHQ=');

@$core.Deprecated('Use tunnelCheckDescriptor instead')
const TunnelCheck$json = {
  '1': 'TunnelCheck',
  '2': [
    {'1': 'remotes', '3': 1, '4': 3, '5': 9, '10': 'remotes'},
    {'1': 'needs_auth', '3': 2, '4': 1, '5': 8, '10': 'needsAuth'},
    {'1': 'key_encrypted', '3': 3, '4': 1, '5': 8, '10': 'keyEncrypted'},
    {'1': 'scripts', '3': 4, '4': 3, '5': 9, '10': 'scripts'},
    {'1': 'script_security', '3': 5, '4': 1, '5': 5, '10': 'scriptSecurity'},
    {'1': 'refused', '3': 6, '4': 1, '5': 9, '10': 'refused'},
  ],
};

/// Descriptor for `TunnelCheck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tunnelCheckDescriptor = $convert.base64Decode(
    'CgtUdW5uZWxDaGVjaxIYCgdyZW1vdGVzGAEgAygJUgdyZW1vdGVzEh0KCm5lZWRzX2F1dGgYAi'
    'ABKAhSCW5lZWRzQXV0aBIjCg1rZXlfZW5jcnlwdGVkGAMgASgIUgxrZXlFbmNyeXB0ZWQSGAoH'
    'c2NyaXB0cxgEIAMoCVIHc2NyaXB0cxInCg9zY3JpcHRfc2VjdXJpdHkYBSABKAVSDnNjcmlwdF'
    'NlY3VyaXR5EhgKB3JlZnVzZWQYBiABKAlSB3JlZnVzZWQ=');

@$core.Deprecated('Use parseLinksRequestDescriptor instead')
const ParseLinksRequest$json = {
  '1': 'ParseLinksRequest',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'data', '3': 2, '4': 1, '5': 12, '10': 'data'},
    {'1': 'password', '3': 3, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `ParseLinksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List parseLinksRequestDescriptor = $convert.base64Decode(
    'ChFQYXJzZUxpbmtzUmVxdWVzdBISCgR0ZXh0GAEgASgJUgR0ZXh0EhIKBGRhdGEYAiABKAxSBG'
    'RhdGESGgoIcGFzc3dvcmQYAyABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use nodesDescriptor instead')
const Nodes$json = {
  '1': 'Nodes',
  '2': [
    {
      '1': 'nodes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.Node',
      '10': 'nodes'
    },
    {
      '1': 'skipped',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.Skipped',
      '10': 'skipped'
    },
    {'1': 'needs_password', '3': 3, '4': 1, '5': 8, '10': 'needsPassword'},
    {'1': 'signed', '3': 4, '4': 1, '5': 8, '10': 'signed'},
  ],
};

/// Descriptor for `Nodes`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nodesDescriptor = $convert.base64Decode(
    'CgVOb2RlcxIpCgVub2RlcxgBIAMoCzITLnNwbGl0cm91dGUudjEuTm9kZVIFbm9kZXMSMAoHc2'
    'tpcHBlZBgCIAMoCzIWLnNwbGl0cm91dGUudjEuU2tpcHBlZFIHc2tpcHBlZBIlCg5uZWVkc19w'
    'YXNzd29yZBgDIAEoCFINbmVlZHNQYXNzd29yZBIWCgZzaWduZWQYBCABKAhSBnNpZ25lZA==');

@$core.Deprecated('Use nodeDescriptor instead')
const Node$json = {
  '1': 'Node',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'protocol', '3': 2, '4': 1, '5': 9, '10': 'protocol'},
    {'1': 'options', '3': 3, '4': 1, '5': 12, '10': 'options'},
    {'1': 'server', '3': 4, '4': 1, '5': 9, '10': 'server'},
    {'1': 'warning', '3': 5, '4': 1, '5': 9, '10': 'warning'},
    {'1': 'username', '3': 6, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 7, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `Node`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nodeDescriptor = $convert.base64Decode(
    'CgROb2RlEhIKBG5hbWUYASABKAlSBG5hbWUSGgoIcHJvdG9jb2wYAiABKAlSCHByb3RvY29sEh'
    'gKB29wdGlvbnMYAyABKAxSB29wdGlvbnMSFgoGc2VydmVyGAQgASgJUgZzZXJ2ZXISGAoHd2Fy'
    'bmluZxgFIAEoCVIHd2FybmluZxIaCgh1c2VybmFtZRgGIAEoCVIIdXNlcm5hbWUSGgoIcGFzc3'
    'dvcmQYByABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use skippedDescriptor instead')
const Skipped$json = {
  '1': 'Skipped',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `Skipped`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skippedDescriptor = $convert.base64Decode(
    'CgdTa2lwcGVkEhQKBWxhYmVsGAEgASgJUgVsYWJlbBIWCgZyZWFzb24YAiABKAlSBnJlYXNvbg'
    '==');

@$core.Deprecated('Use parseEntriesRequestDescriptor instead')
const ParseEntriesRequest$json = {
  '1': 'ParseEntriesRequest',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'format', '3': 2, '4': 1, '5': 9, '10': 'format'},
    {'1': 'want_lines', '3': 3, '4': 1, '5': 8, '10': 'wantLines'},
  ],
};

/// Descriptor for `ParseEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List parseEntriesRequestDescriptor = $convert.base64Decode(
    'ChNQYXJzZUVudHJpZXNSZXF1ZXN0EhIKBHRleHQYASABKAlSBHRleHQSFgoGZm9ybWF0GAIgAS'
    'gJUgZmb3JtYXQSHQoKd2FudF9saW5lcxgDIAEoCFIJd2FudExpbmVz');

@$core.Deprecated('Use entriesDescriptor instead')
const Entries$json = {
  '1': 'Entries',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
    {'1': 'skipped', '3': 2, '4': 1, '5': 5, '10': 'skipped'},
    {'1': 'lines', '3': 3, '4': 3, '5': 9, '10': 'lines'},
  ],
};

/// Descriptor for `Entries`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List entriesDescriptor = $convert.base64Decode(
    'CgdFbnRyaWVzEhQKBWNvdW50GAEgASgFUgVjb3VudBIYCgdza2lwcGVkGAIgASgFUgdza2lwcG'
    'VkEhQKBWxpbmVzGAMgAygJUgVsaW5lcw==');

@$core.Deprecated('Use checkRulesRequestDescriptor instead')
const CheckRulesRequest$json = {
  '1': 'CheckRulesRequest',
  '2': [
    {
      '1': 'rules',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.RuleSpec',
      '10': 'rules'
    },
  ],
};

/// Descriptor for `CheckRulesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkRulesRequestDescriptor = $convert.base64Decode(
    'ChFDaGVja1J1bGVzUmVxdWVzdBItCgVydWxlcxgBIAEoCzIXLnNwbGl0cm91dGUudjEuUnVsZV'
    'NwZWNSBXJ1bGVz');

@$core.Deprecated('Use checkRulesResponseDescriptor instead')
const CheckRulesResponse$json = {
  '1': 'CheckRulesResponse',
};

/// Descriptor for `CheckRulesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkRulesResponseDescriptor =
    $convert.base64Decode('ChJDaGVja1J1bGVzUmVzcG9uc2U=');

@$core.Deprecated('Use checkRuleSetRequestDescriptor instead')
const CheckRuleSetRequest$json = {
  '1': 'CheckRuleSetRequest',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `CheckRuleSetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkRuleSetRequestDescriptor = $convert
    .base64Decode('ChNDaGVja1J1bGVTZXRSZXF1ZXN0EhIKBGRhdGEYASABKAxSBGRhdGE=');

@$core.Deprecated('Use ruleSetInfoDescriptor instead')
const RuleSetInfo$json = {
  '1': 'RuleSetInfo',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'rules', '3': 2, '4': 1, '5': 5, '10': 'rules'},
  ],
};

/// Descriptor for `RuleSetInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ruleSetInfoDescriptor = $convert.base64Decode(
    'CgtSdWxlU2V0SW5mbxISCgRkYXRhGAEgASgMUgRkYXRhEhQKBXJ1bGVzGAIgASgFUgVydWxlcw'
    '==');

@$core.Deprecated('Use canonEntriesRequestDescriptor instead')
const CanonEntriesRequest$json = {
  '1': 'CanonEntriesRequest',
  '2': [
    {'1': 'lines', '3': 1, '4': 3, '5': 9, '10': 'lines'},
  ],
};

/// Descriptor for `CanonEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canonEntriesRequestDescriptor =
    $convert.base64Decode(
        'ChNDYW5vbkVudHJpZXNSZXF1ZXN0EhQKBWxpbmVzGAEgAygJUgVsaW5lcw==');

@$core.Deprecated('Use canonEntriesResponseDescriptor instead')
const CanonEntriesResponse$json = {
  '1': 'CanonEntriesResponse',
  '2': [
    {
      '1': 'canon',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.splitroute.v1.Canon',
      '10': 'canon'
    },
  ],
};

/// Descriptor for `CanonEntriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canonEntriesResponseDescriptor = $convert.base64Decode(
    'ChRDYW5vbkVudHJpZXNSZXNwb25zZRIqCgVjYW5vbhgBIAMoCzIULnNwbGl0cm91dGUudjEuQ2'
    'Fub25SBWNhbm9u');

@$core.Deprecated('Use canonDescriptor instead')
const Canon$json = {
  '1': 'Canon',
  '2': [
    {'1': 'line', '3': 1, '4': 1, '5': 9, '10': 'line'},
    {'1': 'entry', '3': 2, '4': 1, '5': 9, '10': 'entry'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `Canon`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canonDescriptor = $convert.base64Decode(
    'CgVDYW5vbhISCgRsaW5lGAEgASgJUgRsaW5lEhQKBWVudHJ5GAIgASgJUgVlbnRyeRIUCgVlcn'
    'JvchgDIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use watchRequestDescriptor instead')
const WatchRequest$json = {
  '1': 'WatchRequest',
};

/// Descriptor for `WatchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchRequestDescriptor =
    $convert.base64Decode('CgxXYXRjaFJlcXVlc3Q=');

@$core.Deprecated('Use watchEventDescriptor instead')
const WatchEvent$json = {
  '1': 'WatchEvent',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.StatusResponse',
      '9': 0,
      '10': 'status'
    },
    {
      '1': 'speed',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.SpeedSample',
      '9': 0,
      '10': 'speed'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.Heartbeat',
      '9': 0,
      '10': 'heartbeat'
    },
    {
      '1': 'auto_test',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.AutoTest',
      '9': 0,
      '10': 'autoTest'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `WatchEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchEventDescriptor = $convert.base64Decode(
    'CgpXYXRjaEV2ZW50EjcKBnN0YXR1cxgBIAEoCzIdLnNwbGl0cm91dGUudjEuU3RhdHVzUmVzcG'
    '9uc2VIAFIGc3RhdHVzEjIKBXNwZWVkGAIgASgLMhouc3BsaXRyb3V0ZS52MS5TcGVlZFNhbXBs'
    'ZUgAUgVzcGVlZBI4CgloZWFydGJlYXQYAyABKAsyGC5zcGxpdHJvdXRlLnYxLkhlYXJ0YmVhdE'
    'gAUgloZWFydGJlYXQSNgoJYXV0b190ZXN0GAQgASgLMhcuc3BsaXRyb3V0ZS52MS5BdXRvVGVz'
    'dEgAUghhdXRvVGVzdEIHCgVldmVudA==');

@$core.Deprecated('Use autoTestDescriptor instead')
const AutoTest$json = {
  '1': 'AutoTest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'result',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TestResult',
      '10': 'result'
    },
    {'1': 'at_ms', '3': 3, '4': 1, '5': 3, '10': 'atMs'},
  ],
};

/// Descriptor for `AutoTest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List autoTestDescriptor = $convert.base64Decode(
    'CghBdXRvVGVzdBIOCgJpZBgBIAEoCVICaWQSMQoGcmVzdWx0GAIgASgLMhkuc3BsaXRyb3V0ZS'
    '52MS5UZXN0UmVzdWx0UgZyZXN1bHQSEwoFYXRfbXMYAyABKANSBGF0TXM=');

@$core.Deprecated('Use heartbeatDescriptor instead')
const Heartbeat$json = {
  '1': 'Heartbeat',
};

/// Descriptor for `Heartbeat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartbeatDescriptor =
    $convert.base64Decode('CglIZWFydGJlYXQ=');

@$core.Deprecated('Use testStreamRequestDescriptor instead')
const TestStreamRequest$json = {
  '1': 'TestStreamRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'method', '3': 2, '4': 1, '5': 9, '10': 'method'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {'1': 'timeout_ms', '3': 4, '4': 1, '5': 5, '10': 'timeoutMs'},
  ],
};

/// Descriptor for `TestStreamRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testStreamRequestDescriptor = $convert.base64Decode(
    'ChFUZXN0U3RyZWFtUmVxdWVzdBIQCgNpZHMYASADKAlSA2lkcxIWCgZtZXRob2QYAiABKAlSBm'
    '1ldGhvZBIQCgN1cmwYAyABKAlSA3VybBIdCgp0aW1lb3V0X21zGAQgASgFUgl0aW1lb3V0TXM=');

@$core.Deprecated('Use testEventDescriptor instead')
const TestEvent$json = {
  '1': 'TestEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'result',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.splitroute.v1.TestResult',
      '10': 'result'
    },
  ],
};

/// Descriptor for `TestEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testEventDescriptor = $convert.base64Decode(
    'CglUZXN0RXZlbnQSDgoCaWQYASABKAlSAmlkEjEKBnJlc3VsdBgCIAEoCzIZLnNwbGl0cm91dG'
    'UudjEuVGVzdFJlc3VsdFIGcmVzdWx0');

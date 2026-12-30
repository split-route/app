// This is a generated file - do not edit.
//
// Generated from splitroute/v1/supervisor.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ApplyRequest extends $pb.GeneratedMessage {
  factory ApplyRequest({
    Snapshot? snapshot,
  }) {
    final result = ApplyRequest._();
    if (snapshot != null) result.snapshot = snapshot;
    return result;
  }

  ApplyRequest._();

  factory ApplyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyRequest()..mergeFromBuffer(data, registry);
  factory ApplyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ApplyRequest.$_createMessage)
    ..aOM<Snapshot>(1, _omitFieldNames ? '' : 'snapshot',
        subBuilder: Snapshot.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyRequest copyWith(void Function(ApplyRequest) updates) =>
      super.copyWith((message) => updates(message as ApplyRequest))
          as ApplyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ApplyRequest() / ApplyRequest.new instead')
  static ApplyRequest create() => ApplyRequest._();
  static $pb.GeneratedMessage $_createMessage() => ApplyRequest._();
  @$core.override
  ApplyRequest createEmptyInstance() => ApplyRequest._();
  @$core.pragma('dart2js:noInline')
  static ApplyRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ApplyRequest>(
          ApplyRequest.$_createMessage);
  static ApplyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Snapshot get snapshot => $_getN(0);
  @$pb.TagNumber(1)
  set snapshot(Snapshot value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSnapshot() => $_has(0);
  @$pb.TagNumber(1)
  void clearSnapshot() => $_clearField(1);
  @$pb.TagNumber(1)
  Snapshot ensureSnapshot() => $_ensure(0);
}

class ApplyResponse extends $pb.GeneratedMessage {
  factory ApplyResponse() => ApplyResponse._();

  ApplyResponse._();

  factory ApplyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyResponse()..mergeFromBuffer(data, registry);
  factory ApplyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ApplyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyResponse copyWith(void Function(ApplyResponse) updates) =>
      super.copyWith((message) => updates(message as ApplyResponse))
          as ApplyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ApplyResponse() / ApplyResponse.new instead')
  static ApplyResponse create() => ApplyResponse._();
  static $pb.GeneratedMessage $_createMessage() => ApplyResponse._();
  @$core.override
  ApplyResponse createEmptyInstance() => ApplyResponse._();
  @$core.pragma('dart2js:noInline')
  static ApplyResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ApplyResponse>(
          ApplyResponse.$_createMessage);
  static ApplyResponse? _defaultInstance;
}

class Snapshot extends $pb.GeneratedMessage {
  factory Snapshot({
    $core.bool? vpn,
    $core.bool? listsOn,
    $core.String? selected,
    FinalSpec? final_4,
    $core.bool? blockQuic,
    $core.bool? blockStun,
    $core.bool? stats,
    $core.bool? blockIpv6,
    $core.String? tlsFingerprint,
    $core.Iterable<$core.String>? retry,
    $core.bool? loadAll,
    DnsSpec? dns,
    TunSpec? tun,
    $core.bool? killSwitch,
    $core.bool? killSwitchLan,
    $core.Iterable<TunnelSpec>? tunnels,
    $core.Iterable<ListSpec>? lists,
    ProxySpec? proxy,
    $core.bool? tlsFragment,
    $core.bool? tlsRecordFragment,
    AutoSpec? auto,
    LatencySpec? latency,
    $core.bool? ordered,
    $core.Iterable<$core.String>? excludeApps,
    WarpSpec? warp,
    $core.bool? killSwitchAlways,
    $core.bool? usage,
    $core.bool? blockDnsBypass,
    $core.Iterable<$core.String>? killSwitchFrom,
  }) {
    final result = Snapshot._();
    if (vpn != null) result.vpn = vpn;
    if (listsOn != null) result.listsOn = listsOn;
    if (selected != null) result.selected = selected;
    if (final_4 != null) result.final_4 = final_4;
    if (blockQuic != null) result.blockQuic = blockQuic;
    if (blockStun != null) result.blockStun = blockStun;
    if (stats != null) result.stats = stats;
    if (blockIpv6 != null) result.blockIpv6 = blockIpv6;
    if (tlsFingerprint != null) result.tlsFingerprint = tlsFingerprint;
    if (retry != null) result.retry.addAll(retry);
    if (loadAll != null) result.loadAll = loadAll;
    if (dns != null) result.dns = dns;
    if (tun != null) result.tun = tun;
    if (killSwitch != null) result.killSwitch = killSwitch;
    if (killSwitchLan != null) result.killSwitchLan = killSwitchLan;
    if (tunnels != null) result.tunnels.addAll(tunnels);
    if (lists != null) result.lists.addAll(lists);
    if (proxy != null) result.proxy = proxy;
    if (tlsFragment != null) result.tlsFragment = tlsFragment;
    if (tlsRecordFragment != null) result.tlsRecordFragment = tlsRecordFragment;
    if (auto != null) result.auto = auto;
    if (latency != null) result.latency = latency;
    if (ordered != null) result.ordered = ordered;
    if (excludeApps != null) result.excludeApps.addAll(excludeApps);
    if (warp != null) result.warp = warp;
    if (killSwitchAlways != null) result.killSwitchAlways = killSwitchAlways;
    if (usage != null) result.usage = usage;
    if (blockDnsBypass != null) result.blockDnsBypass = blockDnsBypass;
    if (killSwitchFrom != null) result.killSwitchFrom.addAll(killSwitchFrom);
    return result;
  }

  Snapshot._();

  factory Snapshot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Snapshot()..mergeFromBuffer(data, registry);
  factory Snapshot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Snapshot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Snapshot',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Snapshot.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'vpn')
    ..aOB(2, _omitFieldNames ? '' : 'listsOn')
    ..aOS(3, _omitFieldNames ? '' : 'selected')
    ..aOM<FinalSpec>(4, _omitFieldNames ? '' : 'final',
        subBuilder: FinalSpec.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'blockQuic')
    ..aOB(6, _omitFieldNames ? '' : 'blockStun')
    ..aOB(7, _omitFieldNames ? '' : 'stats')
    ..aOB(8, _omitFieldNames ? '' : 'blockIpv6')
    ..aOS(9, _omitFieldNames ? '' : 'tlsFingerprint')
    ..pPS(10, _omitFieldNames ? '' : 'retry')
    ..aOB(11, _omitFieldNames ? '' : 'loadAll')
    ..aOM<DnsSpec>(13, _omitFieldNames ? '' : 'dns',
        subBuilder: DnsSpec.$_createMessage)
    ..aOM<TunSpec>(14, _omitFieldNames ? '' : 'tun',
        subBuilder: TunSpec.$_createMessage)
    ..aOB(15, _omitFieldNames ? '' : 'killSwitch')
    ..aOB(16, _omitFieldNames ? '' : 'killSwitchLan')
    ..pPM<TunnelSpec>(17, _omitFieldNames ? '' : 'tunnels',
        subBuilder: TunnelSpec.$_createMessage)
    ..pPM<ListSpec>(18, _omitFieldNames ? '' : 'lists',
        subBuilder: ListSpec.$_createMessage)
    ..aOM<ProxySpec>(19, _omitFieldNames ? '' : 'proxy',
        subBuilder: ProxySpec.$_createMessage)
    ..aOB(20, _omitFieldNames ? '' : 'tlsFragment')
    ..aOB(21, _omitFieldNames ? '' : 'tlsRecordFragment')
    ..aOM<AutoSpec>(22, _omitFieldNames ? '' : 'auto',
        subBuilder: AutoSpec.$_createMessage)
    ..aOM<LatencySpec>(23, _omitFieldNames ? '' : 'latency',
        subBuilder: LatencySpec.$_createMessage)
    ..aOB(24, _omitFieldNames ? '' : 'ordered')
    ..pPS(25, _omitFieldNames ? '' : 'excludeApps')
    ..aOM<WarpSpec>(26, _omitFieldNames ? '' : 'warp',
        subBuilder: WarpSpec.$_createMessage)
    ..aOB(27, _omitFieldNames ? '' : 'killSwitchAlways')
    ..aOB(28, _omitFieldNames ? '' : 'usage')
    ..aOB(29, _omitFieldNames ? '' : 'blockDnsBypass')
    ..pPS(30, _omitFieldNames ? '' : 'killSwitchFrom')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Snapshot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Snapshot copyWith(void Function(Snapshot) updates) =>
      super.copyWith((message) => updates(message as Snapshot)) as Snapshot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Snapshot() / Snapshot.new instead')
  static Snapshot create() => Snapshot._();
  static $pb.GeneratedMessage $_createMessage() => Snapshot._();
  @$core.override
  Snapshot createEmptyInstance() => Snapshot._();
  @$core.pragma('dart2js:noInline')
  static Snapshot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Snapshot>(Snapshot.$_createMessage);
  static Snapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get vpn => $_getBF(0);
  @$pb.TagNumber(1)
  set vpn($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVpn() => $_has(0);
  @$pb.TagNumber(1)
  void clearVpn() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get listsOn => $_getBF(1);
  @$pb.TagNumber(2)
  set listsOn($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasListsOn() => $_has(1);
  @$pb.TagNumber(2)
  void clearListsOn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get selected => $_getSZ(2);
  @$pb.TagNumber(3)
  set selected($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSelected() => $_has(2);
  @$pb.TagNumber(3)
  void clearSelected() => $_clearField(3);

  @$pb.TagNumber(4)
  FinalSpec get final_4 => $_getN(3);
  @$pb.TagNumber(4)
  set final_4(FinalSpec value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasFinal_4() => $_has(3);
  @$pb.TagNumber(4)
  void clearFinal_4() => $_clearField(4);
  @$pb.TagNumber(4)
  FinalSpec ensureFinal_4() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.bool get blockQuic => $_getBF(4);
  @$pb.TagNumber(5)
  set blockQuic($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBlockQuic() => $_has(4);
  @$pb.TagNumber(5)
  void clearBlockQuic() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get blockStun => $_getBF(5);
  @$pb.TagNumber(6)
  set blockStun($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBlockStun() => $_has(5);
  @$pb.TagNumber(6)
  void clearBlockStun() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get stats => $_getBF(6);
  @$pb.TagNumber(7)
  set stats($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStats() => $_has(6);
  @$pb.TagNumber(7)
  void clearStats() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get blockIpv6 => $_getBF(7);
  @$pb.TagNumber(8)
  set blockIpv6($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasBlockIpv6() => $_has(7);
  @$pb.TagNumber(8)
  void clearBlockIpv6() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get tlsFingerprint => $_getSZ(8);
  @$pb.TagNumber(9)
  set tlsFingerprint($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTlsFingerprint() => $_has(8);
  @$pb.TagNumber(9)
  void clearTlsFingerprint() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get retry => $_getList(9);

  @$pb.TagNumber(11)
  $core.bool get loadAll => $_getBF(10);
  @$pb.TagNumber(11)
  set loadAll($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasLoadAll() => $_has(10);
  @$pb.TagNumber(11)
  void clearLoadAll() => $_clearField(11);

  @$pb.TagNumber(13)
  DnsSpec get dns => $_getN(11);
  @$pb.TagNumber(13)
  set dns(DnsSpec value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasDns() => $_has(11);
  @$pb.TagNumber(13)
  void clearDns() => $_clearField(13);
  @$pb.TagNumber(13)
  DnsSpec ensureDns() => $_ensure(11);

  @$pb.TagNumber(14)
  TunSpec get tun => $_getN(12);
  @$pb.TagNumber(14)
  set tun(TunSpec value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasTun() => $_has(12);
  @$pb.TagNumber(14)
  void clearTun() => $_clearField(14);
  @$pb.TagNumber(14)
  TunSpec ensureTun() => $_ensure(12);

  @$pb.TagNumber(15)
  $core.bool get killSwitch => $_getBF(13);
  @$pb.TagNumber(15)
  set killSwitch($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(15)
  $core.bool hasKillSwitch() => $_has(13);
  @$pb.TagNumber(15)
  void clearKillSwitch() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.bool get killSwitchLan => $_getBF(14);
  @$pb.TagNumber(16)
  set killSwitchLan($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(16)
  $core.bool hasKillSwitchLan() => $_has(14);
  @$pb.TagNumber(16)
  void clearKillSwitchLan() => $_clearField(16);

  @$pb.TagNumber(17)
  $pb.PbList<TunnelSpec> get tunnels => $_getList(15);

  @$pb.TagNumber(18)
  $pb.PbList<ListSpec> get lists => $_getList(16);

  @$pb.TagNumber(19)
  ProxySpec get proxy => $_getN(17);
  @$pb.TagNumber(19)
  set proxy(ProxySpec value) => $_setField(19, value);
  @$pb.TagNumber(19)
  $core.bool hasProxy() => $_has(17);
  @$pb.TagNumber(19)
  void clearProxy() => $_clearField(19);
  @$pb.TagNumber(19)
  ProxySpec ensureProxy() => $_ensure(17);

  @$pb.TagNumber(20)
  $core.bool get tlsFragment => $_getBF(18);
  @$pb.TagNumber(20)
  set tlsFragment($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(20)
  $core.bool hasTlsFragment() => $_has(18);
  @$pb.TagNumber(20)
  void clearTlsFragment() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.bool get tlsRecordFragment => $_getBF(19);
  @$pb.TagNumber(21)
  set tlsRecordFragment($core.bool value) => $_setBool(19, value);
  @$pb.TagNumber(21)
  $core.bool hasTlsRecordFragment() => $_has(19);
  @$pb.TagNumber(21)
  void clearTlsRecordFragment() => $_clearField(21);

  @$pb.TagNumber(22)
  AutoSpec get auto => $_getN(20);
  @$pb.TagNumber(22)
  set auto(AutoSpec value) => $_setField(22, value);
  @$pb.TagNumber(22)
  $core.bool hasAuto() => $_has(20);
  @$pb.TagNumber(22)
  void clearAuto() => $_clearField(22);
  @$pb.TagNumber(22)
  AutoSpec ensureAuto() => $_ensure(20);

  @$pb.TagNumber(23)
  LatencySpec get latency => $_getN(21);
  @$pb.TagNumber(23)
  set latency(LatencySpec value) => $_setField(23, value);
  @$pb.TagNumber(23)
  $core.bool hasLatency() => $_has(21);
  @$pb.TagNumber(23)
  void clearLatency() => $_clearField(23);
  @$pb.TagNumber(23)
  LatencySpec ensureLatency() => $_ensure(21);

  @$pb.TagNumber(24)
  $core.bool get ordered => $_getBF(22);
  @$pb.TagNumber(24)
  set ordered($core.bool value) => $_setBool(22, value);
  @$pb.TagNumber(24)
  $core.bool hasOrdered() => $_has(22);
  @$pb.TagNumber(24)
  void clearOrdered() => $_clearField(24);

  @$pb.TagNumber(25)
  $pb.PbList<$core.String> get excludeApps => $_getList(23);

  @$pb.TagNumber(26)
  WarpSpec get warp => $_getN(24);
  @$pb.TagNumber(26)
  set warp(WarpSpec value) => $_setField(26, value);
  @$pb.TagNumber(26)
  $core.bool hasWarp() => $_has(24);
  @$pb.TagNumber(26)
  void clearWarp() => $_clearField(26);
  @$pb.TagNumber(26)
  WarpSpec ensureWarp() => $_ensure(24);

  @$pb.TagNumber(27)
  $core.bool get killSwitchAlways => $_getBF(25);
  @$pb.TagNumber(27)
  set killSwitchAlways($core.bool value) => $_setBool(25, value);
  @$pb.TagNumber(27)
  $core.bool hasKillSwitchAlways() => $_has(25);
  @$pb.TagNumber(27)
  void clearKillSwitchAlways() => $_clearField(27);

  @$pb.TagNumber(28)
  $core.bool get usage => $_getBF(26);
  @$pb.TagNumber(28)
  set usage($core.bool value) => $_setBool(26, value);
  @$pb.TagNumber(28)
  $core.bool hasUsage() => $_has(26);
  @$pb.TagNumber(28)
  void clearUsage() => $_clearField(28);

  @$pb.TagNumber(29)
  $core.bool get blockDnsBypass => $_getBF(27);
  @$pb.TagNumber(29)
  set blockDnsBypass($core.bool value) => $_setBool(27, value);
  @$pb.TagNumber(29)
  $core.bool hasBlockDnsBypass() => $_has(27);
  @$pb.TagNumber(29)
  void clearBlockDnsBypass() => $_clearField(29);

  /// API rev 53: this machine's own IPv4 addresses in other VPNs, such as NetBird: the kill switch lets what leaves from them pass. macOS only;
  /// other systems ignore it, and an older service blocks that traffic.
  @$pb.TagNumber(30)
  $pb.PbList<$core.String> get killSwitchFrom => $_getList(28);
}

class FinalSpec extends $pb.GeneratedMessage {
  factory FinalSpec({
    $core.String? action,
    $core.String? tunnel,
  }) {
    final result = FinalSpec._();
    if (action != null) result.action = action;
    if (tunnel != null) result.tunnel = tunnel;
    return result;
  }

  FinalSpec._();

  factory FinalSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FinalSpec()..mergeFromBuffer(data, registry);
  factory FinalSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FinalSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FinalSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: FinalSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'action')
    ..aOS(2, _omitFieldNames ? '' : 'tunnel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinalSpec copyWith(void Function(FinalSpec) updates) =>
      super.copyWith((message) => updates(message as FinalSpec)) as FinalSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FinalSpec() / FinalSpec.new instead')
  static FinalSpec create() => FinalSpec._();
  static $pb.GeneratedMessage $_createMessage() => FinalSpec._();
  @$core.override
  FinalSpec createEmptyInstance() => FinalSpec._();
  @$core.pragma('dart2js:noInline')
  static FinalSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FinalSpec>(FinalSpec.$_createMessage);
  static FinalSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get action => $_getSZ(0);
  @$pb.TagNumber(1)
  set action($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tunnel => $_getSZ(1);
  @$pb.TagNumber(2)
  set tunnel($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTunnel() => $_has(1);
  @$pb.TagNumber(2)
  void clearTunnel() => $_clearField(2);
}

class DnsSpec extends $pb.GeneratedMessage {
  factory DnsSpec({
    $core.String? type,
    $core.String? server,
    $core.String? fakeIpRange,
    $core.bool? fakeIp,
    $core.int? port,
    $core.String? path,
    $core.Iterable<DnsResolver>? fallback,
    $core.Iterable<DnsResolver>? direct,
    $core.Iterable<DnsHost>? hosts,
    $core.bool? mdns,
    $core.bool? noCache,
    $core.int? cacheSize,
    $core.bool? stale,
  }) {
    final result = DnsSpec._();
    if (type != null) result.type = type;
    if (server != null) result.server = server;
    if (fakeIpRange != null) result.fakeIpRange = fakeIpRange;
    if (fakeIp != null) result.fakeIp = fakeIp;
    if (port != null) result.port = port;
    if (path != null) result.path = path;
    if (fallback != null) result.fallback.addAll(fallback);
    if (direct != null) result.direct.addAll(direct);
    if (hosts != null) result.hosts.addAll(hosts);
    if (mdns != null) result.mdns = mdns;
    if (noCache != null) result.noCache = noCache;
    if (cacheSize != null) result.cacheSize = cacheSize;
    if (stale != null) result.stale = stale;
    return result;
  }

  DnsSpec._();

  factory DnsSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsSpec()..mergeFromBuffer(data, registry);
  factory DnsSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DnsSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: DnsSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'server')
    ..aOS(3, _omitFieldNames ? '' : 'fakeIpRange')
    ..aOB(4, _omitFieldNames ? '' : 'fakeIp')
    ..aI(5, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOS(6, _omitFieldNames ? '' : 'path')
    ..pPM<DnsResolver>(7, _omitFieldNames ? '' : 'fallback',
        subBuilder: DnsResolver.$_createMessage)
    ..pPM<DnsResolver>(8, _omitFieldNames ? '' : 'direct',
        subBuilder: DnsResolver.$_createMessage)
    ..pPM<DnsHost>(9, _omitFieldNames ? '' : 'hosts',
        subBuilder: DnsHost.$_createMessage)
    ..aOB(10, _omitFieldNames ? '' : 'mdns')
    ..aOB(11, _omitFieldNames ? '' : 'noCache')
    ..aI(12, _omitFieldNames ? '' : 'cacheSize')
    ..aOB(13, _omitFieldNames ? '' : 'stale')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsSpec copyWith(void Function(DnsSpec) updates) =>
      super.copyWith((message) => updates(message as DnsSpec)) as DnsSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DnsSpec() / DnsSpec.new instead')
  static DnsSpec create() => DnsSpec._();
  static $pb.GeneratedMessage $_createMessage() => DnsSpec._();
  @$core.override
  DnsSpec createEmptyInstance() => DnsSpec._();
  @$core.pragma('dart2js:noInline')
  static DnsSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DnsSpec>(DnsSpec.$_createMessage);
  static DnsSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get server => $_getSZ(1);
  @$pb.TagNumber(2)
  set server($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServer() => $_has(1);
  @$pb.TagNumber(2)
  void clearServer() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fakeIpRange => $_getSZ(2);
  @$pb.TagNumber(3)
  set fakeIpRange($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFakeIpRange() => $_has(2);
  @$pb.TagNumber(3)
  void clearFakeIpRange() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get fakeIp => $_getBF(3);
  @$pb.TagNumber(4)
  set fakeIp($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFakeIp() => $_has(3);
  @$pb.TagNumber(4)
  void clearFakeIp() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get port => $_getIZ(4);
  @$pb.TagNumber(5)
  set port($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPort() => $_has(4);
  @$pb.TagNumber(5)
  void clearPort() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get path => $_getSZ(5);
  @$pb.TagNumber(6)
  set path($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPath() => $_has(5);
  @$pb.TagNumber(6)
  void clearPath() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<DnsResolver> get fallback => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<DnsResolver> get direct => $_getList(7);

  /// API rev 47: names answered with fixed addresses, .local names asked of the local network (multicast DNS), and the cache: none at
  /// all, how many answers it keeps (0: 1024), and whether an expired one is given at once and refreshed behind.
  @$pb.TagNumber(9)
  $pb.PbList<DnsHost> get hosts => $_getList(8);

  @$pb.TagNumber(10)
  $core.bool get mdns => $_getBF(9);
  @$pb.TagNumber(10)
  set mdns($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasMdns() => $_has(9);
  @$pb.TagNumber(10)
  void clearMdns() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get noCache => $_getBF(10);
  @$pb.TagNumber(11)
  set noCache($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNoCache() => $_has(10);
  @$pb.TagNumber(11)
  void clearNoCache() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get cacheSize => $_getIZ(11);
  @$pb.TagNumber(12)
  set cacheSize($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCacheSize() => $_has(11);
  @$pb.TagNumber(12)
  void clearCacheSize() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get stale => $_getBF(12);
  @$pb.TagNumber(13)
  set stale($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasStale() => $_has(12);
  @$pb.TagNumber(13)
  void clearStale() => $_clearField(13);
}

class DnsHost extends $pb.GeneratedMessage {
  factory DnsHost({
    $core.String? name,
    $core.Iterable<$core.String>? addresses,
  }) {
    final result = DnsHost._();
    if (name != null) result.name = name;
    if (addresses != null) result.addresses.addAll(addresses);
    return result;
  }

  DnsHost._();

  factory DnsHost.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsHost()..mergeFromBuffer(data, registry);
  factory DnsHost.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsHost()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DnsHost',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: DnsHost.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..pPS(2, _omitFieldNames ? '' : 'addresses')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsHost clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsHost copyWith(void Function(DnsHost) updates) =>
      super.copyWith((message) => updates(message as DnsHost)) as DnsHost;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DnsHost() / DnsHost.new instead')
  static DnsHost create() => DnsHost._();
  static $pb.GeneratedMessage $_createMessage() => DnsHost._();
  @$core.override
  DnsHost createEmptyInstance() => DnsHost._();
  @$core.pragma('dart2js:noInline')
  static DnsHost getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DnsHost>(DnsHost.$_createMessage);
  static DnsHost? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get addresses => $_getList(1);
}

/// One DNS resolver of a list. type is "" (UDP), tcp, tls, https or quic; in a direct list also "system" (the servers set on the
/// physical interface, then the system resolver) and "dhcp" (the servers the network's DHCP names; API rev 47), which have no server, port or path.
class DnsResolver extends $pb.GeneratedMessage {
  factory DnsResolver({
    $core.String? type,
    $core.String? server,
    $core.int? port,
    $core.String? path,
  }) {
    final result = DnsResolver._();
    if (type != null) result.type = type;
    if (server != null) result.server = server;
    if (port != null) result.port = port;
    if (path != null) result.path = path;
    return result;
  }

  DnsResolver._();

  factory DnsResolver.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsResolver()..mergeFromBuffer(data, registry);
  factory DnsResolver.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsResolver()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DnsResolver',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: DnsResolver.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'server')
    ..aI(3, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsResolver clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsResolver copyWith(void Function(DnsResolver) updates) =>
      super.copyWith((message) => updates(message as DnsResolver))
          as DnsResolver;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DnsResolver() / DnsResolver.new instead')
  static DnsResolver create() => DnsResolver._();
  static $pb.GeneratedMessage $_createMessage() => DnsResolver._();
  @$core.override
  DnsResolver createEmptyInstance() => DnsResolver._();
  @$core.pragma('dart2js:noInline')
  static DnsResolver getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DnsResolver>(
          DnsResolver.$_createMessage);
  static DnsResolver? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get server => $_getSZ(1);
  @$pb.TagNumber(2)
  set server($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServer() => $_has(1);
  @$pb.TagNumber(2)
  void clearServer() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get port => $_getIZ(2);
  @$pb.TagNumber(3)
  set port($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPort() => $_has(2);
  @$pb.TagNumber(3)
  void clearPort() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get path => $_getSZ(3);
  @$pb.TagNumber(4)
  set path($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearPath() => $_clearField(4);
}

/// Auto select: the service tests the members, keeps the best few as the active set, and moves the default route to the best one.
/// The app owns the choice of members and options; the service owns the testing and the switching.
class AutoSpec extends $pb.GeneratedMessage {
  factory AutoSpec({
    $core.String? strategy,
    $core.Iterable<$core.String>? members,
    $core.int? activeCount,
    $core.int? toleranceMs,
    $core.int? tolerancePct,
    $core.int? minStaySec,
    $core.int? intervalSec,
    $core.int? jitterWeight,
    $core.int? maxSwitches,
    $core.String? url,
    $core.int? timeoutSec,
    $core.int? stickyTtlSec,
  }) {
    final result = AutoSpec._();
    if (strategy != null) result.strategy = strategy;
    if (members != null) result.members.addAll(members);
    if (activeCount != null) result.activeCount = activeCount;
    if (toleranceMs != null) result.toleranceMs = toleranceMs;
    if (tolerancePct != null) result.tolerancePct = tolerancePct;
    if (minStaySec != null) result.minStaySec = minStaySec;
    if (intervalSec != null) result.intervalSec = intervalSec;
    if (jitterWeight != null) result.jitterWeight = jitterWeight;
    if (maxSwitches != null) result.maxSwitches = maxSwitches;
    if (url != null) result.url = url;
    if (timeoutSec != null) result.timeoutSec = timeoutSec;
    if (stickyTtlSec != null) result.stickyTtlSec = stickyTtlSec;
    return result;
  }

  AutoSpec._();

  factory AutoSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoSpec()..mergeFromBuffer(data, registry);
  factory AutoSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AutoSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: AutoSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'strategy')
    ..pPS(2, _omitFieldNames ? '' : 'members')
    ..aI(3, _omitFieldNames ? '' : 'activeCount')
    ..aI(4, _omitFieldNames ? '' : 'toleranceMs')
    ..aI(5, _omitFieldNames ? '' : 'tolerancePct')
    ..aI(6, _omitFieldNames ? '' : 'minStaySec')
    ..aI(7, _omitFieldNames ? '' : 'intervalSec')
    ..aI(8, _omitFieldNames ? '' : 'jitterWeight')
    ..aI(9, _omitFieldNames ? '' : 'maxSwitches')
    ..aOS(10, _omitFieldNames ? '' : 'url')
    ..aI(11, _omitFieldNames ? '' : 'timeoutSec')
    ..aI(12, _omitFieldNames ? '' : 'stickyTtlSec')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoSpec copyWith(void Function(AutoSpec) updates) =>
      super.copyWith((message) => updates(message as AutoSpec)) as AutoSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AutoSpec() / AutoSpec.new instead')
  static AutoSpec create() => AutoSpec._();
  static $pb.GeneratedMessage $_createMessage() => AutoSpec._();
  @$core.override
  AutoSpec createEmptyInstance() => AutoSpec._();
  @$core.pragma('dart2js:noInline')
  static AutoSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AutoSpec>(AutoSpec.$_createMessage);
  static AutoSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get strategy => $_getSZ(0);
  @$pb.TagNumber(1)
  set strategy($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStrategy() => $_has(0);
  @$pb.TagNumber(1)
  void clearStrategy() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get members => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get activeCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set activeCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasActiveCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearActiveCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get toleranceMs => $_getIZ(3);
  @$pb.TagNumber(4)
  set toleranceMs($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasToleranceMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearToleranceMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get tolerancePct => $_getIZ(4);
  @$pb.TagNumber(5)
  set tolerancePct($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTolerancePct() => $_has(4);
  @$pb.TagNumber(5)
  void clearTolerancePct() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get minStaySec => $_getIZ(5);
  @$pb.TagNumber(6)
  set minStaySec($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMinStaySec() => $_has(5);
  @$pb.TagNumber(6)
  void clearMinStaySec() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get intervalSec => $_getIZ(6);
  @$pb.TagNumber(7)
  set intervalSec($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIntervalSec() => $_has(6);
  @$pb.TagNumber(7)
  void clearIntervalSec() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get jitterWeight => $_getIZ(7);
  @$pb.TagNumber(8)
  set jitterWeight($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasJitterWeight() => $_has(7);
  @$pb.TagNumber(8)
  void clearJitterWeight() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get maxSwitches => $_getIZ(8);
  @$pb.TagNumber(9)
  set maxSwitches($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMaxSwitches() => $_has(8);
  @$pb.TagNumber(9)
  void clearMaxSwitches() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get url => $_getSZ(9);
  @$pb.TagNumber(10)
  set url($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUrl() => $_has(9);
  @$pb.TagNumber(10)
  void clearUrl() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get timeoutSec => $_getIZ(10);
  @$pb.TagNumber(11)
  set timeoutSec($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTimeoutSec() => $_has(10);
  @$pb.TagNumber(11)
  void clearTimeoutSec() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get stickyTtlSec => $_getIZ(11);
  @$pb.TagNumber(12)
  set stickyTtlSec($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasStickyTtlSec() => $_has(11);
  @$pb.TagNumber(12)
  void clearStickyTtlSec() => $_clearField(12);
}

/// A local SOCKS and HTTP proxy that carries traffic the way the tun would. The credentials travel here: never log a message.
class ProxySpec extends $pb.GeneratedMessage {
  factory ProxySpec({
    $core.int? port,
    $core.bool? lan,
    $core.String? user,
    $core.String? pass,
    $core.bool? tun,
    $core.int? httpPort,
  }) {
    final result = ProxySpec._();
    if (port != null) result.port = port;
    if (lan != null) result.lan = lan;
    if (user != null) result.user = user;
    if (pass != null) result.pass = pass;
    if (tun != null) result.tun = tun;
    if (httpPort != null) result.httpPort = httpPort;
    return result;
  }

  ProxySpec._();

  factory ProxySpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProxySpec()..mergeFromBuffer(data, registry);
  factory ProxySpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProxySpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProxySpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ProxySpec.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'port')
    ..aOB(2, _omitFieldNames ? '' : 'lan')
    ..aOS(3, _omitFieldNames ? '' : 'user')
    ..aOS(4, _omitFieldNames ? '' : 'pass')
    ..aOB(5, _omitFieldNames ? '' : 'tun')
    ..aI(6, _omitFieldNames ? '' : 'httpPort')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProxySpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProxySpec copyWith(void Function(ProxySpec) updates) =>
      super.copyWith((message) => updates(message as ProxySpec)) as ProxySpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProxySpec() / ProxySpec.new instead')
  static ProxySpec create() => ProxySpec._();
  static $pb.GeneratedMessage $_createMessage() => ProxySpec._();
  @$core.override
  ProxySpec createEmptyInstance() => ProxySpec._();
  @$core.pragma('dart2js:noInline')
  static ProxySpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProxySpec>(ProxySpec.$_createMessage);
  static ProxySpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get port => $_getIZ(0);
  @$pb.TagNumber(1)
  set port($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPort() => $_has(0);
  @$pb.TagNumber(1)
  void clearPort() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get lan => $_getBF(1);
  @$pb.TagNumber(2)
  set lan($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLan() => $_has(1);
  @$pb.TagNumber(2)
  void clearLan() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get user => $_getSZ(2);
  @$pb.TagNumber(3)
  set user($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUser() => $_has(2);
  @$pb.TagNumber(3)
  void clearUser() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get pass => $_getSZ(3);
  @$pb.TagNumber(4)
  set pass($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPass() => $_has(3);
  @$pb.TagNumber(4)
  void clearPass() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get tun => $_getBF(4);
  @$pb.TagNumber(5)
  set tun($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTun() => $_has(4);
  @$pb.TagNumber(5)
  void clearTun() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get httpPort => $_getIZ(5);
  @$pb.TagNumber(6)
  set httpPort($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHttpPort() => $_has(5);
  @$pb.TagNumber(6)
  void clearHttpPort() => $_clearField(6);
}

class WarpSpec extends $pb.GeneratedMessage {
  factory WarpSpec({
    $core.bool? after,
    $core.String? protocol,
    $core.List<$core.int>? keys,
    $core.int? mtu,
    $core.String? server,
    $core.int? port,
    $core.String? serverName,
  }) {
    final result = WarpSpec._();
    if (after != null) result.after = after;
    if (protocol != null) result.protocol = protocol;
    if (keys != null) result.keys = keys;
    if (mtu != null) result.mtu = mtu;
    if (server != null) result.server = server;
    if (port != null) result.port = port;
    if (serverName != null) result.serverName = serverName;
    return result;
  }

  WarpSpec._();

  factory WarpSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpSpec()..mergeFromBuffer(data, registry);
  factory WarpSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpSpec.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'after')
    ..aOS(2, _omitFieldNames ? '' : 'protocol')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'keys', $pb.PbFieldType.OY)
    ..aI(4, _omitFieldNames ? '' : 'mtu')
    ..aOS(5, _omitFieldNames ? '' : 'server')
    ..aI(6, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOS(7, _omitFieldNames ? '' : 'serverName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpSpec copyWith(void Function(WarpSpec) updates) =>
      super.copyWith((message) => updates(message as WarpSpec)) as WarpSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpSpec() / WarpSpec.new instead')
  static WarpSpec create() => WarpSpec._();
  static $pb.GeneratedMessage $_createMessage() => WarpSpec._();
  @$core.override
  WarpSpec createEmptyInstance() => WarpSpec._();
  @$core.pragma('dart2js:noInline')
  static WarpSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarpSpec>(WarpSpec.$_createMessage);
  static WarpSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get after => $_getBF(0);
  @$pb.TagNumber(1)
  set after($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAfter() => $_has(0);
  @$pb.TagNumber(1)
  void clearAfter() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get protocol => $_getSZ(1);
  @$pb.TagNumber(2)
  set protocol($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProtocol() => $_has(1);
  @$pb.TagNumber(2)
  void clearProtocol() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get keys => $_getN(2);
  @$pb.TagNumber(3)
  set keys($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKeys() => $_has(2);
  @$pb.TagNumber(3)
  void clearKeys() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get mtu => $_getIZ(3);
  @$pb.TagNumber(4)
  set mtu($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMtu() => $_has(3);
  @$pb.TagNumber(4)
  void clearMtu() => $_clearField(4);

  /// Where WARP is reached and the server name its TLS shows (MASQUE); empty and 0 are Cloudflare's own.
  @$pb.TagNumber(5)
  $core.String get server => $_getSZ(4);
  @$pb.TagNumber(5)
  set server($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasServer() => $_has(4);
  @$pb.TagNumber(5)
  void clearServer() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get port => $_getIZ(5);
  @$pb.TagNumber(6)
  set port($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPort() => $_has(5);
  @$pb.TagNumber(6)
  void clearPort() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get serverName => $_getSZ(6);
  @$pb.TagNumber(7)
  set serverName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasServerName() => $_has(6);
  @$pb.TagNumber(7)
  void clearServerName() => $_clearField(7);
}

class WarpAccountRequest extends $pb.GeneratedMessage {
  factory WarpAccountRequest({
    $core.String? id,
    $core.String? token,
    $core.String? tunnel,
    $core.String? license,
  }) {
    final result = WarpAccountRequest._();
    if (id != null) result.id = id;
    if (token != null) result.token = token;
    if (tunnel != null) result.tunnel = tunnel;
    if (license != null) result.license = license;
    return result;
  }

  WarpAccountRequest._();

  factory WarpAccountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpAccountRequest()..mergeFromBuffer(data, registry);
  factory WarpAccountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpAccountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpAccountRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpAccountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..aOS(3, _omitFieldNames ? '' : 'tunnel')
    ..aOS(4, _omitFieldNames ? '' : 'license')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpAccountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpAccountRequest copyWith(void Function(WarpAccountRequest) updates) =>
      super.copyWith((message) => updates(message as WarpAccountRequest))
          as WarpAccountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpAccountRequest() / WarpAccountRequest.new instead')
  static WarpAccountRequest create() => WarpAccountRequest._();
  static $pb.GeneratedMessage $_createMessage() => WarpAccountRequest._();
  @$core.override
  WarpAccountRequest createEmptyInstance() => WarpAccountRequest._();
  @$core.pragma('dart2js:noInline')
  static WarpAccountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarpAccountRequest>(
          WarpAccountRequest.$_createMessage);
  static WarpAccountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tunnel => $_getSZ(2);
  @$pb.TagNumber(3)
  set tunnel($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTunnel() => $_has(2);
  @$pb.TagNumber(3)
  void clearTunnel() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get license => $_getSZ(3);
  @$pb.TagNumber(4)
  set license($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLicense() => $_has(3);
  @$pb.TagNumber(4)
  void clearLicense() => $_clearField(4);
}

class WarpAccountResponse extends $pb.GeneratedMessage {
  factory WarpAccountResponse({
    $core.String? id,
    $core.String? token,
    $core.String? type,
    $core.List<$core.int>? keys,
  }) {
    final result = WarpAccountResponse._();
    if (id != null) result.id = id;
    if (token != null) result.token = token;
    if (type != null) result.type = type;
    if (keys != null) result.keys = keys;
    return result;
  }

  WarpAccountResponse._();

  factory WarpAccountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpAccountResponse()..mergeFromBuffer(data, registry);
  factory WarpAccountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpAccountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpAccountResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpAccountResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'keys', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpAccountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpAccountResponse copyWith(void Function(WarpAccountResponse) updates) =>
      super.copyWith((message) => updates(message as WarpAccountResponse))
          as WarpAccountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use WarpAccountResponse() / WarpAccountResponse.new instead')
  static WarpAccountResponse create() => WarpAccountResponse._();
  static $pb.GeneratedMessage $_createMessage() => WarpAccountResponse._();
  @$core.override
  WarpAccountResponse createEmptyInstance() => WarpAccountResponse._();
  @$core.pragma('dart2js:noInline')
  static WarpAccountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarpAccountResponse>(
          WarpAccountResponse.$_createMessage);
  static WarpAccountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get keys => $_getN(3);
  @$pb.TagNumber(4)
  set keys($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKeys() => $_has(3);
  @$pb.TagNumber(4)
  void clearKeys() => $_clearField(4);
}

class WarpInfoRequest extends $pb.GeneratedMessage {
  factory WarpInfoRequest({
    $core.String? id,
    $core.String? token,
  }) {
    final result = WarpInfoRequest._();
    if (id != null) result.id = id;
    if (token != null) result.token = token;
    return result;
  }

  WarpInfoRequest._();

  factory WarpInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpInfoRequest()..mergeFromBuffer(data, registry);
  factory WarpInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpInfoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpInfoRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpInfoRequest copyWith(void Function(WarpInfoRequest) updates) =>
      super.copyWith((message) => updates(message as WarpInfoRequest))
          as WarpInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpInfoRequest() / WarpInfoRequest.new instead')
  static WarpInfoRequest create() => WarpInfoRequest._();
  static $pb.GeneratedMessage $_createMessage() => WarpInfoRequest._();
  @$core.override
  WarpInfoRequest createEmptyInstance() => WarpInfoRequest._();
  @$core.pragma('dart2js:noInline')
  static WarpInfoRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarpInfoRequest>(
          WarpInfoRequest.$_createMessage);
  static WarpInfoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);
}

class WarpInfoResponse extends $pb.GeneratedMessage {
  factory WarpInfoResponse({
    $core.String? type,
    $fixnum.Int64? quota,
    $fixnum.Int64? used,
    $core.int? devices,
    $fixnum.Int64? createdMs,
  }) {
    final result = WarpInfoResponse._();
    if (type != null) result.type = type;
    if (quota != null) result.quota = quota;
    if (used != null) result.used = used;
    if (devices != null) result.devices = devices;
    if (createdMs != null) result.createdMs = createdMs;
    return result;
  }

  WarpInfoResponse._();

  factory WarpInfoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpInfoResponse()..mergeFromBuffer(data, registry);
  factory WarpInfoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpInfoResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpInfoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpInfoResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aInt64(2, _omitFieldNames ? '' : 'quota')
    ..aInt64(3, _omitFieldNames ? '' : 'used')
    ..aI(4, _omitFieldNames ? '' : 'devices')
    ..aInt64(5, _omitFieldNames ? '' : 'createdMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpInfoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpInfoResponse copyWith(void Function(WarpInfoResponse) updates) =>
      super.copyWith((message) => updates(message as WarpInfoResponse))
          as WarpInfoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpInfoResponse() / WarpInfoResponse.new instead')
  static WarpInfoResponse create() => WarpInfoResponse._();
  static $pb.GeneratedMessage $_createMessage() => WarpInfoResponse._();
  @$core.override
  WarpInfoResponse createEmptyInstance() => WarpInfoResponse._();
  @$core.pragma('dart2js:noInline')
  static WarpInfoResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarpInfoResponse>(
          WarpInfoResponse.$_createMessage);
  static WarpInfoResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get quota => $_getI64(1);
  @$pb.TagNumber(2)
  set quota($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuota() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuota() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get used => $_getI64(2);
  @$pb.TagNumber(3)
  set used($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUsed() => $_has(2);
  @$pb.TagNumber(3)
  void clearUsed() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get devices => $_getIZ(3);
  @$pb.TagNumber(4)
  set devices($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDevices() => $_has(3);
  @$pb.TagNumber(4)
  void clearDevices() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get createdMs => $_getI64(4);
  @$pb.TagNumber(5)
  set createdMs($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedMs() => $_clearField(5);
}

class WarpRemoveRequest extends $pb.GeneratedMessage {
  factory WarpRemoveRequest({
    $core.String? id,
    $core.String? token,
  }) {
    final result = WarpRemoveRequest._();
    if (id != null) result.id = id;
    if (token != null) result.token = token;
    return result;
  }

  WarpRemoveRequest._();

  factory WarpRemoveRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpRemoveRequest()..mergeFromBuffer(data, registry);
  factory WarpRemoveRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpRemoveRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpRemoveRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpRemoveRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpRemoveRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpRemoveRequest copyWith(void Function(WarpRemoveRequest) updates) =>
      super.copyWith((message) => updates(message as WarpRemoveRequest))
          as WarpRemoveRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpRemoveRequest() / WarpRemoveRequest.new instead')
  static WarpRemoveRequest create() => WarpRemoveRequest._();
  static $pb.GeneratedMessage $_createMessage() => WarpRemoveRequest._();
  @$core.override
  WarpRemoveRequest createEmptyInstance() => WarpRemoveRequest._();
  @$core.pragma('dart2js:noInline')
  static WarpRemoveRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarpRemoveRequest>(
          WarpRemoveRequest.$_createMessage);
  static WarpRemoveRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);
}

class WarpRemoveResponse extends $pb.GeneratedMessage {
  factory WarpRemoveResponse() => WarpRemoveResponse._();

  WarpRemoveResponse._();

  factory WarpRemoveResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpRemoveResponse()..mergeFromBuffer(data, registry);
  factory WarpRemoveResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpRemoveResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpRemoveResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpRemoveResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpRemoveResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpRemoveResponse copyWith(void Function(WarpRemoveResponse) updates) =>
      super.copyWith((message) => updates(message as WarpRemoveResponse))
          as WarpRemoveResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpRemoveResponse() / WarpRemoveResponse.new instead')
  static WarpRemoveResponse create() => WarpRemoveResponse._();
  static $pb.GeneratedMessage $_createMessage() => WarpRemoveResponse._();
  @$core.override
  WarpRemoveResponse createEmptyInstance() => WarpRemoveResponse._();
  @$core.pragma('dart2js:noInline')
  static WarpRemoveResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarpRemoveResponse>(
          WarpRemoveResponse.$_createMessage);
  static WarpRemoveResponse? _defaultInstance;
}

class WarpScanRequest extends $pb.GeneratedMessage {
  factory WarpScanRequest({
    $core.List<$core.int>? keys,
    $core.String? serverName,
  }) {
    final result = WarpScanRequest._();
    if (keys != null) result.keys = keys;
    if (serverName != null) result.serverName = serverName;
    return result;
  }

  WarpScanRequest._();

  factory WarpScanRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpScanRequest()..mergeFromBuffer(data, registry);
  factory WarpScanRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpScanRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpScanRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpScanRequest.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'keys', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'serverName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpScanRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpScanRequest copyWith(void Function(WarpScanRequest) updates) =>
      super.copyWith((message) => updates(message as WarpScanRequest))
          as WarpScanRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpScanRequest() / WarpScanRequest.new instead')
  static WarpScanRequest create() => WarpScanRequest._();
  static $pb.GeneratedMessage $_createMessage() => WarpScanRequest._();
  @$core.override
  WarpScanRequest createEmptyInstance() => WarpScanRequest._();
  @$core.pragma('dart2js:noInline')
  static WarpScanRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarpScanRequest>(
          WarpScanRequest.$_createMessage);
  static WarpScanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get keys => $_getN(0);
  @$pb.TagNumber(1)
  set keys($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKeys() => $_has(0);
  @$pb.TagNumber(1)
  void clearKeys() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get serverName => $_getSZ(1);
  @$pb.TagNumber(2)
  set serverName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServerName() => $_has(1);
  @$pb.TagNumber(2)
  void clearServerName() => $_clearField(2);
}

class WarpScanEvent extends $pb.GeneratedMessage {
  factory WarpScanEvent({
    $core.int? done,
    $core.int? total,
    $core.String? protocol,
    $core.String? server,
    $core.int? port,
    $core.int? ms,
  }) {
    final result = WarpScanEvent._();
    if (done != null) result.done = done;
    if (total != null) result.total = total;
    if (protocol != null) result.protocol = protocol;
    if (server != null) result.server = server;
    if (port != null) result.port = port;
    if (ms != null) result.ms = ms;
    return result;
  }

  WarpScanEvent._();

  factory WarpScanEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpScanEvent()..mergeFromBuffer(data, registry);
  factory WarpScanEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpScanEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpScanEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpScanEvent.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'done')
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..aOS(3, _omitFieldNames ? '' : 'protocol')
    ..aOS(4, _omitFieldNames ? '' : 'server')
    ..aI(5, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'ms')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpScanEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpScanEvent copyWith(void Function(WarpScanEvent) updates) =>
      super.copyWith((message) => updates(message as WarpScanEvent))
          as WarpScanEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpScanEvent() / WarpScanEvent.new instead')
  static WarpScanEvent create() => WarpScanEvent._();
  static $pb.GeneratedMessage $_createMessage() => WarpScanEvent._();
  @$core.override
  WarpScanEvent createEmptyInstance() => WarpScanEvent._();
  @$core.pragma('dart2js:noInline')
  static WarpScanEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WarpScanEvent>(
          WarpScanEvent.$_createMessage);
  static WarpScanEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get done => $_getIZ(0);
  @$pb.TagNumber(1)
  set done($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDone() => $_has(0);
  @$pb.TagNumber(1)
  void clearDone() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  /// What WarpSpec takes.
  @$pb.TagNumber(3)
  $core.String get protocol => $_getSZ(2);
  @$pb.TagNumber(3)
  set protocol($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProtocol() => $_has(2);
  @$pb.TagNumber(3)
  void clearProtocol() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get server => $_getSZ(3);
  @$pb.TagNumber(4)
  set server($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasServer() => $_has(3);
  @$pb.TagNumber(4)
  void clearServer() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get port => $_getIZ(4);
  @$pb.TagNumber(5)
  set port($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPort() => $_has(4);
  @$pb.TagNumber(5)
  void clearPort() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get ms => $_getIZ(5);
  @$pb.TagNumber(6)
  set ms($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMs() => $_has(5);
  @$pb.TagNumber(6)
  void clearMs() => $_clearField(6);
}

class CheckNetworkRequest extends $pb.GeneratedMessage {
  factory CheckNetworkRequest() => CheckNetworkRequest._();

  CheckNetworkRequest._();

  factory CheckNetworkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckNetworkRequest()..mergeFromBuffer(data, registry);
  factory CheckNetworkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckNetworkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckNetworkRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckNetworkRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckNetworkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckNetworkRequest copyWith(void Function(CheckNetworkRequest) updates) =>
      super.copyWith((message) => updates(message as CheckNetworkRequest))
          as CheckNetworkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CheckNetworkRequest() / CheckNetworkRequest.new instead')
  static CheckNetworkRequest create() => CheckNetworkRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckNetworkRequest._();
  @$core.override
  CheckNetworkRequest createEmptyInstance() => CheckNetworkRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckNetworkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckNetworkRequest>(
          CheckNetworkRequest.$_createMessage);
  static CheckNetworkRequest? _defaultInstance;
}

class CheckNetworkResponse extends $pb.GeneratedMessage {
  factory CheckNetworkResponse({
    $core.bool? network,
    $core.bool? internet,
    $core.bool? dns,
    $core.bool? portal,
    $fixnum.Int64? clockOffSec,
  }) {
    final result = CheckNetworkResponse._();
    if (network != null) result.network = network;
    if (internet != null) result.internet = internet;
    if (dns != null) result.dns = dns;
    if (portal != null) result.portal = portal;
    if (clockOffSec != null) result.clockOffSec = clockOffSec;
    return result;
  }

  CheckNetworkResponse._();

  factory CheckNetworkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckNetworkResponse()..mergeFromBuffer(data, registry);
  factory CheckNetworkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckNetworkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckNetworkResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckNetworkResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'network')
    ..aOB(2, _omitFieldNames ? '' : 'internet')
    ..aOB(3, _omitFieldNames ? '' : 'dns')
    ..aOB(4, _omitFieldNames ? '' : 'portal')
    ..aInt64(5, _omitFieldNames ? '' : 'clockOffSec')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckNetworkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckNetworkResponse copyWith(void Function(CheckNetworkResponse) updates) =>
      super.copyWith((message) => updates(message as CheckNetworkResponse))
          as CheckNetworkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckNetworkResponse() / CheckNetworkResponse.new instead')
  static CheckNetworkResponse create() => CheckNetworkResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckNetworkResponse._();
  @$core.override
  CheckNetworkResponse createEmptyInstance() => CheckNetworkResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckNetworkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckNetworkResponse>(
          CheckNetworkResponse.$_createMessage);
  static CheckNetworkResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get network => $_getBF(0);
  @$pb.TagNumber(1)
  set network($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNetwork() => $_has(0);
  @$pb.TagNumber(1)
  void clearNetwork() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get internet => $_getBF(1);
  @$pb.TagNumber(2)
  set internet($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInternet() => $_has(1);
  @$pb.TagNumber(2)
  void clearInternet() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get dns => $_getBF(2);
  @$pb.TagNumber(3)
  set dns($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDns() => $_has(2);
  @$pb.TagNumber(3)
  void clearDns() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get portal => $_getBF(3);
  @$pb.TagNumber(4)
  set portal($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPortal() => $_has(3);
  @$pb.TagNumber(4)
  void clearPortal() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get clockOffSec => $_getI64(4);
  @$pb.TagNumber(5)
  set clockOffSec($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasClockOffSec() => $_has(4);
  @$pb.TagNumber(5)
  void clearClockOffSec() => $_clearField(5);
}

class TryServersRequest extends $pb.GeneratedMessage {
  factory TryServersRequest({
    $core.Iterable<TunnelSpec>? tunnels,
    $core.Iterable<$core.String>? ids,
    $core.String? tlsFingerprint,
    $core.bool? tlsFragment,
    $core.bool? tlsRecordFragment,
  }) {
    final result = TryServersRequest._();
    if (tunnels != null) result.tunnels.addAll(tunnels);
    if (ids != null) result.ids.addAll(ids);
    if (tlsFingerprint != null) result.tlsFingerprint = tlsFingerprint;
    if (tlsFragment != null) result.tlsFragment = tlsFragment;
    if (tlsRecordFragment != null) result.tlsRecordFragment = tlsRecordFragment;
    return result;
  }

  TryServersRequest._();

  factory TryServersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TryServersRequest()..mergeFromBuffer(data, registry);
  factory TryServersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TryServersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TryServersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TryServersRequest.$_createMessage)
    ..pPM<TunnelSpec>(1, _omitFieldNames ? '' : 'tunnels',
        subBuilder: TunnelSpec.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'ids')
    ..aOS(3, _omitFieldNames ? '' : 'tlsFingerprint')
    ..aOB(4, _omitFieldNames ? '' : 'tlsFragment')
    ..aOB(5, _omitFieldNames ? '' : 'tlsRecordFragment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TryServersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TryServersRequest copyWith(void Function(TryServersRequest) updates) =>
      super.copyWith((message) => updates(message as TryServersRequest))
          as TryServersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TryServersRequest() / TryServersRequest.new instead')
  static TryServersRequest create() => TryServersRequest._();
  static $pb.GeneratedMessage $_createMessage() => TryServersRequest._();
  @$core.override
  TryServersRequest createEmptyInstance() => TryServersRequest._();
  @$core.pragma('dart2js:noInline')
  static TryServersRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TryServersRequest>(
          TryServersRequest.$_createMessage);
  static TryServersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TunnelSpec> get tunnels => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get ids => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get tlsFingerprint => $_getSZ(2);
  @$pb.TagNumber(3)
  set tlsFingerprint($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTlsFingerprint() => $_has(2);
  @$pb.TagNumber(3)
  void clearTlsFingerprint() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get tlsFragment => $_getBF(3);
  @$pb.TagNumber(4)
  set tlsFragment($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTlsFragment() => $_has(3);
  @$pb.TagNumber(4)
  void clearTlsFragment() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get tlsRecordFragment => $_getBF(4);
  @$pb.TagNumber(5)
  set tlsRecordFragment($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTlsRecordFragment() => $_has(4);
  @$pb.TagNumber(5)
  void clearTlsRecordFragment() => $_clearField(5);
}

class TunSpec extends $pb.GeneratedMessage {
  factory TunSpec({
    $core.String? stack,
    $core.int? mtu,
    $core.Iterable<$core.String>? exclude,
    $core.int? udpTimeout,
    $core.String? udpMapping,
    $core.String? udpFiltering,
    $core.int? udpNatMax,
  }) {
    final result = TunSpec._();
    if (stack != null) result.stack = stack;
    if (mtu != null) result.mtu = mtu;
    if (exclude != null) result.exclude.addAll(exclude);
    if (udpTimeout != null) result.udpTimeout = udpTimeout;
    if (udpMapping != null) result.udpMapping = udpMapping;
    if (udpFiltering != null) result.udpFiltering = udpFiltering;
    if (udpNatMax != null) result.udpNatMax = udpNatMax;
    return result;
  }

  TunSpec._();

  factory TunSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunSpec()..mergeFromBuffer(data, registry);
  factory TunSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TunSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TunSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'stack')
    ..aI(2, _omitFieldNames ? '' : 'mtu')
    ..pPS(3, _omitFieldNames ? '' : 'exclude')
    ..aI(4, _omitFieldNames ? '' : 'udpTimeout')
    ..aOS(5, _omitFieldNames ? '' : 'udpMapping')
    ..aOS(6, _omitFieldNames ? '' : 'udpFiltering')
    ..aI(7, _omitFieldNames ? '' : 'udpNatMax')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunSpec copyWith(void Function(TunSpec) updates) =>
      super.copyWith((message) => updates(message as TunSpec)) as TunSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TunSpec() / TunSpec.new instead')
  static TunSpec create() => TunSpec._();
  static $pb.GeneratedMessage $_createMessage() => TunSpec._();
  @$core.override
  TunSpec createEmptyInstance() => TunSpec._();
  @$core.pragma('dart2js:noInline')
  static TunSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TunSpec>(TunSpec.$_createMessage);
  static TunSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get stack => $_getSZ(0);
  @$pb.TagNumber(1)
  set stack($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStack() => $_has(0);
  @$pb.TagNumber(1)
  void clearStack() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get mtu => $_getIZ(1);
  @$pb.TagNumber(2)
  set mtu($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMtu() => $_has(1);
  @$pb.TagNumber(2)
  void clearMtu() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get exclude => $_getList(2);

  /// API rev 47: how UDP flows are kept. The two behaviors are "" (endpoint independent), address_dependent or address_and_port_dependent.
  @$pb.TagNumber(4)
  $core.int get udpTimeout => $_getIZ(3);
  @$pb.TagNumber(4)
  set udpTimeout($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUdpTimeout() => $_has(3);
  @$pb.TagNumber(4)
  void clearUdpTimeout() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get udpMapping => $_getSZ(4);
  @$pb.TagNumber(5)
  set udpMapping($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUdpMapping() => $_has(4);
  @$pb.TagNumber(5)
  void clearUdpMapping() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get udpFiltering => $_getSZ(5);
  @$pb.TagNumber(6)
  set udpFiltering($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUdpFiltering() => $_has(5);
  @$pb.TagNumber(6)
  void clearUdpFiltering() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get udpNatMax => $_getIZ(6);
  @$pb.TagNumber(7)
  set udpNatMax($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUdpNatMax() => $_has(6);
  @$pb.TagNumber(7)
  void clearUdpNatMax() => $_clearField(7);
}

class TunnelSpec extends $pb.GeneratedMessage {
  factory TunnelSpec({
    $core.String? id,
    $core.String? name,
    $core.String? protocol,
    $core.String? profile,
    $core.List<$core.int>? options,
    $core.bool? needsAuth,
    $core.String? username,
    $core.String? password,
    $core.String? via,
    $core.String? keyPassword,
    $core.bool? noServerDns,
    WarpSpec? warp,
  }) {
    final result = TunnelSpec._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (protocol != null) result.protocol = protocol;
    if (profile != null) result.profile = profile;
    if (options != null) result.options = options;
    if (needsAuth != null) result.needsAuth = needsAuth;
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    if (via != null) result.via = via;
    if (keyPassword != null) result.keyPassword = keyPassword;
    if (noServerDns != null) result.noServerDns = noServerDns;
    if (warp != null) result.warp = warp;
    return result;
  }

  TunnelSpec._();

  factory TunnelSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelSpec()..mergeFromBuffer(data, registry);
  factory TunnelSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TunnelSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TunnelSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'protocol')
    ..aOS(4, _omitFieldNames ? '' : 'profile')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'options', $pb.PbFieldType.OY)
    ..aOB(6, _omitFieldNames ? '' : 'needsAuth')
    ..aOS(7, _omitFieldNames ? '' : 'username')
    ..aOS(8, _omitFieldNames ? '' : 'password')
    ..aOS(9, _omitFieldNames ? '' : 'via')
    ..aOS(10, _omitFieldNames ? '' : 'keyPassword')
    ..aOB(11, _omitFieldNames ? '' : 'noServerDns')
    ..aOM<WarpSpec>(12, _omitFieldNames ? '' : 'warp',
        subBuilder: WarpSpec.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelSpec copyWith(void Function(TunnelSpec) updates) =>
      super.copyWith((message) => updates(message as TunnelSpec)) as TunnelSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TunnelSpec() / TunnelSpec.new instead')
  static TunnelSpec create() => TunnelSpec._();
  static $pb.GeneratedMessage $_createMessage() => TunnelSpec._();
  @$core.override
  TunnelSpec createEmptyInstance() => TunnelSpec._();
  @$core.pragma('dart2js:noInline')
  static TunnelSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TunnelSpec>(TunnelSpec.$_createMessage);
  static TunnelSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get protocol => $_getSZ(2);
  @$pb.TagNumber(3)
  set protocol($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProtocol() => $_has(2);
  @$pb.TagNumber(3)
  void clearProtocol() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get profile => $_getSZ(3);
  @$pb.TagNumber(4)
  set profile($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProfile() => $_has(3);
  @$pb.TagNumber(4)
  void clearProfile() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get options => $_getN(4);
  @$pb.TagNumber(5)
  set options($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOptions() => $_has(4);
  @$pb.TagNumber(5)
  void clearOptions() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get needsAuth => $_getBF(5);
  @$pb.TagNumber(6)
  set needsAuth($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNeedsAuth() => $_has(5);
  @$pb.TagNumber(6)
  void clearNeedsAuth() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get username => $_getSZ(6);
  @$pb.TagNumber(7)
  set username($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUsername() => $_has(6);
  @$pb.TagNumber(7)
  void clearUsername() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get password => $_getSZ(7);
  @$pb.TagNumber(8)
  set password($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPassword() => $_has(7);
  @$pb.TagNumber(8)
  void clearPassword() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get via => $_getSZ(8);
  @$pb.TagNumber(9)
  set via($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasVia() => $_has(8);
  @$pb.TagNumber(9)
  void clearVia() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get keyPassword => $_getSZ(9);
  @$pb.TagNumber(10)
  set keyPassword($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasKeyPassword() => $_has(9);
  @$pb.TagNumber(10)
  void clearKeyPassword() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get noServerDns => $_getBF(10);
  @$pb.TagNumber(11)
  set noServerDns($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNoServerDns() => $_has(10);
  @$pb.TagNumber(11)
  void clearNoServerDns() => $_clearField(11);

  @$pb.TagNumber(12)
  WarpSpec get warp => $_getN(11);
  @$pb.TagNumber(12)
  set warp(WarpSpec value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasWarp() => $_has(11);
  @$pb.TagNumber(12)
  void clearWarp() => $_clearField(12);
  @$pb.TagNumber(12)
  WarpSpec ensureWarp() => $_ensure(11);
}

class ListSpec extends $pb.GeneratedMessage {
  factory ListSpec({
    $core.String? name,
    $core.String? action,
    $core.String? tunnel,
    $core.String? format,
    $core.Iterable<$core.String>? entries,
    $core.String? text,
    RuleSpec? rules,
    $core.List<$core.int>? data,
    $core.bool? threat,
  }) {
    final result = ListSpec._();
    if (name != null) result.name = name;
    if (action != null) result.action = action;
    if (tunnel != null) result.tunnel = tunnel;
    if (format != null) result.format = format;
    if (entries != null) result.entries.addAll(entries);
    if (text != null) result.text = text;
    if (rules != null) result.rules = rules;
    if (data != null) result.data = data;
    if (threat != null) result.threat = threat;
    return result;
  }

  ListSpec._();

  factory ListSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSpec()..mergeFromBuffer(data, registry);
  factory ListSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ListSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'tunnel')
    ..aOS(4, _omitFieldNames ? '' : 'format')
    ..pPS(5, _omitFieldNames ? '' : 'entries')
    ..aOS(6, _omitFieldNames ? '' : 'text')
    ..aOM<RuleSpec>(7, _omitFieldNames ? '' : 'rules',
        subBuilder: RuleSpec.$_createMessage)
    ..a<$core.List<$core.int>>(
        8, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOB(9, _omitFieldNames ? '' : 'threat')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSpec copyWith(void Function(ListSpec) updates) =>
      super.copyWith((message) => updates(message as ListSpec)) as ListSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListSpec() / ListSpec.new instead')
  static ListSpec create() => ListSpec._();
  static $pb.GeneratedMessage $_createMessage() => ListSpec._();
  @$core.override
  ListSpec createEmptyInstance() => ListSpec._();
  @$core.pragma('dart2js:noInline')
  static ListSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSpec>(ListSpec.$_createMessage);
  static ListSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tunnel => $_getSZ(2);
  @$pb.TagNumber(3)
  set tunnel($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTunnel() => $_has(2);
  @$pb.TagNumber(3)
  void clearTunnel() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get format => $_getSZ(3);
  @$pb.TagNumber(4)
  set format($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFormat() => $_has(3);
  @$pb.TagNumber(4)
  void clearFormat() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get entries => $_getList(4);

  @$pb.TagNumber(6)
  $core.String get text => $_getSZ(5);
  @$pb.TagNumber(6)
  set text($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasText() => $_has(5);
  @$pb.TagNumber(6)
  void clearText() => $_clearField(6);

  @$pb.TagNumber(7)
  RuleSpec get rules => $_getN(6);
  @$pb.TagNumber(7)
  set rules(RuleSpec value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasRules() => $_has(6);
  @$pb.TagNumber(7)
  void clearRules() => $_clearField(7);
  @$pb.TagNumber(7)
  RuleSpec ensureRules() => $_ensure(6);

  @$pb.TagNumber(8)
  $core.List<$core.int> get data => $_getN(7);
  @$pb.TagNumber(8)
  set data($core.List<$core.int> value) => $_setBytes(7, value);
  @$pb.TagNumber(8)
  $core.bool hasData() => $_has(7);
  @$pb.TagNumber(8)
  void clearData() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get threat => $_getBF(8);
  @$pb.TagNumber(9)
  set threat($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasThreat() => $_has(8);
  @$pb.TagNumber(9)
  void clearThreat() => $_clearField(9);
}

class RuleSpec extends $pb.GeneratedMessage {
  factory RuleSpec({
    $core.String? mode,
    $core.bool? invert,
    $core.Iterable<$core.String>? domain,
    $core.Iterable<$core.String>? domainSuffix,
    $core.Iterable<$core.String>? domainKeyword,
    $core.Iterable<$core.String>? domainRegex,
    $core.Iterable<$core.String>? ipCidr,
    $core.Iterable<$core.int>? port,
    $core.Iterable<$core.String>? portRange,
    $core.Iterable<$core.String>? processName,
    $core.Iterable<$core.String>? processPath,
    $core.Iterable<$core.String>? processPathRegex,
    $core.Iterable<$core.String>? applications,
    $core.Iterable<$core.String>? network,
    $core.Iterable<$core.String>? protocol,
    $core.Iterable<$core.String>? client,
    $core.int? ipVersion,
    $core.Iterable<$core.List<$core.int>>? ruleSets,
    $core.Iterable<$core.String>? networkType,
    $core.Iterable<$core.String>? wifiSsid,
    $core.Iterable<$core.String>? wifiBssid,
    $core.Iterable<$core.String>? gatewayMacAddress,
  }) {
    final result = RuleSpec._();
    if (mode != null) result.mode = mode;
    if (invert != null) result.invert = invert;
    if (domain != null) result.domain.addAll(domain);
    if (domainSuffix != null) result.domainSuffix.addAll(domainSuffix);
    if (domainKeyword != null) result.domainKeyword.addAll(domainKeyword);
    if (domainRegex != null) result.domainRegex.addAll(domainRegex);
    if (ipCidr != null) result.ipCidr.addAll(ipCidr);
    if (port != null) result.port.addAll(port);
    if (portRange != null) result.portRange.addAll(portRange);
    if (processName != null) result.processName.addAll(processName);
    if (processPath != null) result.processPath.addAll(processPath);
    if (processPathRegex != null)
      result.processPathRegex.addAll(processPathRegex);
    if (applications != null) result.applications.addAll(applications);
    if (network != null) result.network.addAll(network);
    if (protocol != null) result.protocol.addAll(protocol);
    if (client != null) result.client.addAll(client);
    if (ipVersion != null) result.ipVersion = ipVersion;
    if (ruleSets != null) result.ruleSets.addAll(ruleSets);
    if (networkType != null) result.networkType.addAll(networkType);
    if (wifiSsid != null) result.wifiSsid.addAll(wifiSsid);
    if (wifiBssid != null) result.wifiBssid.addAll(wifiBssid);
    if (gatewayMacAddress != null)
      result.gatewayMacAddress.addAll(gatewayMacAddress);
    return result;
  }

  RuleSpec._();

  factory RuleSpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuleSpec()..mergeFromBuffer(data, registry);
  factory RuleSpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuleSpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RuleSpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RuleSpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mode')
    ..aOB(2, _omitFieldNames ? '' : 'invert')
    ..pPS(3, _omitFieldNames ? '' : 'domain')
    ..pPS(4, _omitFieldNames ? '' : 'domainSuffix')
    ..pPS(5, _omitFieldNames ? '' : 'domainKeyword')
    ..pPS(6, _omitFieldNames ? '' : 'domainRegex')
    ..pPS(7, _omitFieldNames ? '' : 'ipCidr')
    ..p<$core.int>(8, _omitFieldNames ? '' : 'port', $pb.PbFieldType.KU3)
    ..pPS(9, _omitFieldNames ? '' : 'portRange')
    ..pPS(10, _omitFieldNames ? '' : 'processName')
    ..pPS(11, _omitFieldNames ? '' : 'processPath')
    ..pPS(12, _omitFieldNames ? '' : 'processPathRegex')
    ..pPS(13, _omitFieldNames ? '' : 'applications')
    ..pPS(14, _omitFieldNames ? '' : 'network')
    ..pPS(15, _omitFieldNames ? '' : 'protocol')
    ..pPS(16, _omitFieldNames ? '' : 'client')
    ..aI(17, _omitFieldNames ? '' : 'ipVersion')
    ..p<$core.List<$core.int>>(
        18, _omitFieldNames ? '' : 'ruleSets', $pb.PbFieldType.PY)
    ..pPS(19, _omitFieldNames ? '' : 'networkType')
    ..pPS(20, _omitFieldNames ? '' : 'wifiSsid')
    ..pPS(21, _omitFieldNames ? '' : 'wifiBssid')
    ..pPS(22, _omitFieldNames ? '' : 'gatewayMacAddress')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuleSpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuleSpec copyWith(void Function(RuleSpec) updates) =>
      super.copyWith((message) => updates(message as RuleSpec)) as RuleSpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RuleSpec() / RuleSpec.new instead')
  static RuleSpec create() => RuleSpec._();
  static $pb.GeneratedMessage $_createMessage() => RuleSpec._();
  @$core.override
  RuleSpec createEmptyInstance() => RuleSpec._();
  @$core.pragma('dart2js:noInline')
  static RuleSpec getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RuleSpec>(RuleSpec.$_createMessage);
  static RuleSpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mode => $_getSZ(0);
  @$pb.TagNumber(1)
  set mode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get invert => $_getBF(1);
  @$pb.TagNumber(2)
  set invert($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInvert() => $_has(1);
  @$pb.TagNumber(2)
  void clearInvert() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get domain => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get domainSuffix => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get domainKeyword => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get domainRegex => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get ipCidr => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<$core.int> get port => $_getList(7);

  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get portRange => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get processName => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<$core.String> get processPath => $_getList(10);

  @$pb.TagNumber(12)
  $pb.PbList<$core.String> get processPathRegex => $_getList(11);

  @$pb.TagNumber(13)
  $pb.PbList<$core.String> get applications => $_getList(12);

  @$pb.TagNumber(14)
  $pb.PbList<$core.String> get network => $_getList(13);

  @$pb.TagNumber(15)
  $pb.PbList<$core.String> get protocol => $_getList(14);

  @$pb.TagNumber(16)
  $pb.PbList<$core.String> get client => $_getList(15);

  @$pb.TagNumber(17)
  $core.int get ipVersion => $_getIZ(16);
  @$pb.TagNumber(17)
  set ipVersion($core.int value) => $_setSignedInt32(16, value);
  @$pb.TagNumber(17)
  $core.bool hasIpVersion() => $_has(16);
  @$pb.TagNumber(17)
  void clearIpVersion() => $_clearField(17);

  @$pb.TagNumber(18)
  $pb.PbList<$core.List<$core.int>> get ruleSets => $_getList(17);

  /// API rev 47: the network this device is on.
  @$pb.TagNumber(19)
  $pb.PbList<$core.String> get networkType => $_getList(18);

  @$pb.TagNumber(20)
  $pb.PbList<$core.String> get wifiSsid => $_getList(19);

  @$pb.TagNumber(21)
  $pb.PbList<$core.String> get wifiBssid => $_getList(20);

  @$pb.TagNumber(22)
  $pb.PbList<$core.String> get gatewayMacAddress => $_getList(21);
}

class StatusRequest extends $pb.GeneratedMessage {
  factory StatusRequest() => StatusRequest._();

  StatusRequest._();

  factory StatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusRequest()..mergeFromBuffer(data, registry);
  factory StatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: StatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusRequest copyWith(void Function(StatusRequest) updates) =>
      super.copyWith((message) => updates(message as StatusRequest))
          as StatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StatusRequest() / StatusRequest.new instead')
  static StatusRequest create() => StatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => StatusRequest._();
  @$core.override
  StatusRequest createEmptyInstance() => StatusRequest._();
  @$core.pragma('dart2js:noInline')
  static StatusRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StatusRequest>(
          StatusRequest.$_createMessage);
  static StatusRequest? _defaultInstance;
}

class StatusResponse extends $pb.GeneratedMessage {
  factory StatusResponse({
    $core.String? version,
    $core.int? apiRev,
    $core.String? bootId,
    $core.bool? running,
    $core.int? connected,
    $core.Iterable<$core.MapEntry<$core.String, TunnelStatus>>? tunnels,
    $core.Iterable<ListCount>? lists,
    $1.Timestamp? appliedAt,
    $fixnum.Int64? connectedSinceMs,
    $core.Iterable<$core.String>? warnings,
    $core.String? error,
    $core.String? unavailable,
    KillSwitchStatus? killSwitch,
    AutoStatus? auto,
    LatencyStatus? latency,
    $core.Iterable<$core.MapEntry<$core.String, TestRecord>>? tested,
    ExitStatus? exit,
    $core.Iterable<$core.MapEntry<$core.String, ExitInfo>>? exits,
    $core.String? proxyError,
    WarpStatus? warp,
    $core.Iterable<BlockedRequest>? threats,
  }) {
    final result = StatusResponse._();
    if (version != null) result.version = version;
    if (apiRev != null) result.apiRev = apiRev;
    if (bootId != null) result.bootId = bootId;
    if (running != null) result.running = running;
    if (connected != null) result.connected = connected;
    if (tunnels != null) result.tunnels.addEntries(tunnels);
    if (lists != null) result.lists.addAll(lists);
    if (appliedAt != null) result.appliedAt = appliedAt;
    if (connectedSinceMs != null) result.connectedSinceMs = connectedSinceMs;
    if (warnings != null) result.warnings.addAll(warnings);
    if (error != null) result.error = error;
    if (unavailable != null) result.unavailable = unavailable;
    if (killSwitch != null) result.killSwitch = killSwitch;
    if (auto != null) result.auto = auto;
    if (latency != null) result.latency = latency;
    if (tested != null) result.tested.addEntries(tested);
    if (exit != null) result.exit = exit;
    if (exits != null) result.exits.addEntries(exits);
    if (proxyError != null) result.proxyError = proxyError;
    if (warp != null) result.warp = warp;
    if (threats != null) result.threats.addAll(threats);
    return result;
  }

  StatusResponse._();

  factory StatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusResponse()..mergeFromBuffer(data, registry);
  factory StatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StatusResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: StatusResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..aI(2, _omitFieldNames ? '' : 'apiRev')
    ..aOS(3, _omitFieldNames ? '' : 'bootId')
    ..aOB(4, _omitFieldNames ? '' : 'running')
    ..aI(5, _omitFieldNames ? '' : 'connected')
    ..m<$core.String, TunnelStatus>(6, _omitFieldNames ? '' : 'tunnels',
        entryClassName: 'StatusResponse.TunnelsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: TunnelStatus.$_createMessage,
        valueDefaultOrMaker: TunnelStatus.getDefault,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..pPM<ListCount>(7, _omitFieldNames ? '' : 'lists',
        subBuilder: ListCount.$_createMessage)
    ..aOM<$1.Timestamp>(8, _omitFieldNames ? '' : 'appliedAt',
        subBuilder: $1.Timestamp.$_createMessage)
    ..aInt64(9, _omitFieldNames ? '' : 'connectedSinceMs')
    ..pPS(10, _omitFieldNames ? '' : 'warnings')
    ..aOS(11, _omitFieldNames ? '' : 'error')
    ..aOS(12, _omitFieldNames ? '' : 'unavailable')
    ..aOM<KillSwitchStatus>(13, _omitFieldNames ? '' : 'killSwitch',
        subBuilder: KillSwitchStatus.$_createMessage)
    ..aOM<AutoStatus>(14, _omitFieldNames ? '' : 'auto',
        subBuilder: AutoStatus.$_createMessage)
    ..aOM<LatencyStatus>(15, _omitFieldNames ? '' : 'latency',
        subBuilder: LatencyStatus.$_createMessage)
    ..m<$core.String, TestRecord>(16, _omitFieldNames ? '' : 'tested',
        entryClassName: 'StatusResponse.TestedEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: TestRecord.$_createMessage,
        valueDefaultOrMaker: TestRecord.getDefault,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..aOM<ExitStatus>(17, _omitFieldNames ? '' : 'exit',
        subBuilder: ExitStatus.$_createMessage)
    ..m<$core.String, ExitInfo>(18, _omitFieldNames ? '' : 'exits',
        entryClassName: 'StatusResponse.ExitsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: ExitInfo.$_createMessage,
        valueDefaultOrMaker: ExitInfo.getDefault,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..aOS(19, _omitFieldNames ? '' : 'proxyError')
    ..aOM<WarpStatus>(20, _omitFieldNames ? '' : 'warp',
        subBuilder: WarpStatus.$_createMessage)
    ..pPM<BlockedRequest>(21, _omitFieldNames ? '' : 'threats',
        subBuilder: BlockedRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StatusResponse copyWith(void Function(StatusResponse) updates) =>
      super.copyWith((message) => updates(message as StatusResponse))
          as StatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StatusResponse() / StatusResponse.new instead')
  static StatusResponse create() => StatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => StatusResponse._();
  @$core.override
  StatusResponse createEmptyInstance() => StatusResponse._();
  @$core.pragma('dart2js:noInline')
  static StatusResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StatusResponse>(
          StatusResponse.$_createMessage);
  static StatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  /// api_rev is supervisor/api.API_REV of the service: the app compares it with the one it needs.
  @$pb.TagNumber(2)
  $core.int get apiRev => $_getIZ(1);
  @$pb.TagNumber(2)
  set apiRev($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasApiRev() => $_has(1);
  @$pb.TagNumber(2)
  void clearApiRev() => $_clearField(2);

  /// boot_id is new for every run; when it changes the service has no state and the app sends its snapshot.
  @$pb.TagNumber(3)
  $core.String get bootId => $_getSZ(2);
  @$pb.TagNumber(3)
  set bootId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBootId() => $_has(2);
  @$pb.TagNumber(3)
  void clearBootId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get running => $_getBF(3);
  @$pb.TagNumber(4)
  set running($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRunning() => $_has(3);
  @$pb.TagNumber(4)
  void clearRunning() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get connected => $_getIZ(4);
  @$pb.TagNumber(5)
  set connected($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasConnected() => $_has(4);
  @$pb.TagNumber(5)
  void clearConnected() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbMap<$core.String, TunnelStatus> get tunnels => $_getMap(5);

  @$pb.TagNumber(7)
  $pb.PbList<ListCount> get lists => $_getList(6);

  @$pb.TagNumber(8)
  $1.Timestamp get appliedAt => $_getN(7);
  @$pb.TagNumber(8)
  set appliedAt($1.Timestamp value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasAppliedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearAppliedAt() => $_clearField(8);
  @$pb.TagNumber(8)
  $1.Timestamp ensureAppliedAt() => $_ensure(7);

  @$pb.TagNumber(9)
  $fixnum.Int64 get connectedSinceMs => $_getI64(8);
  @$pb.TagNumber(9)
  set connectedSinceMs($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasConnectedSinceMs() => $_has(8);
  @$pb.TagNumber(9)
  void clearConnectedSinceMs() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get warnings => $_getList(9);

  @$pb.TagNumber(11)
  $core.String get error => $_getSZ(10);
  @$pb.TagNumber(11)
  set error($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasError() => $_has(10);
  @$pb.TagNumber(11)
  void clearError() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get unavailable => $_getSZ(11);
  @$pb.TagNumber(12)
  set unavailable($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasUnavailable() => $_has(11);
  @$pb.TagNumber(12)
  void clearUnavailable() => $_clearField(12);

  @$pb.TagNumber(13)
  KillSwitchStatus get killSwitch => $_getN(12);
  @$pb.TagNumber(13)
  set killSwitch(KillSwitchStatus value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasKillSwitch() => $_has(12);
  @$pb.TagNumber(13)
  void clearKillSwitch() => $_clearField(13);
  @$pb.TagNumber(13)
  KillSwitchStatus ensureKillSwitch() => $_ensure(12);

  @$pb.TagNumber(14)
  AutoStatus get auto => $_getN(13);
  @$pb.TagNumber(14)
  set auto(AutoStatus value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasAuto() => $_has(13);
  @$pb.TagNumber(14)
  void clearAuto() => $_clearField(14);
  @$pb.TagNumber(14)
  AutoStatus ensureAuto() => $_ensure(13);

  @$pb.TagNumber(15)
  LatencyStatus get latency => $_getN(14);
  @$pb.TagNumber(15)
  set latency(LatencyStatus value) => $_setField(15, value);
  @$pb.TagNumber(15)
  $core.bool hasLatency() => $_has(14);
  @$pb.TagNumber(15)
  void clearLatency() => $_clearField(15);
  @$pb.TagNumber(15)
  LatencyStatus ensureLatency() => $_ensure(14);

  @$pb.TagNumber(16)
  $pb.PbMap<$core.String, TestRecord> get tested => $_getMap(15);

  @$pb.TagNumber(17)
  ExitStatus get exit => $_getN(16);
  @$pb.TagNumber(17)
  set exit(ExitStatus value) => $_setField(17, value);
  @$pb.TagNumber(17)
  $core.bool hasExit() => $_has(16);
  @$pb.TagNumber(17)
  void clearExit() => $_clearField(17);
  @$pb.TagNumber(17)
  ExitStatus ensureExit() => $_ensure(16);

  @$pb.TagNumber(18)
  $pb.PbMap<$core.String, ExitInfo> get exits => $_getMap(17);

  @$pb.TagNumber(19)
  $core.String get proxyError => $_getSZ(18);
  @$pb.TagNumber(19)
  set proxyError($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasProxyError() => $_has(18);
  @$pb.TagNumber(19)
  void clearProxyError() => $_clearField(19);

  @$pb.TagNumber(20)
  WarpStatus get warp => $_getN(19);
  @$pb.TagNumber(20)
  set warp(WarpStatus value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasWarp() => $_has(19);
  @$pb.TagNumber(20)
  void clearWarp() => $_clearField(20);
  @$pb.TagNumber(20)
  WarpStatus ensureWarp() => $_ensure(19);

  @$pb.TagNumber(21)
  $pb.PbList<BlockedRequest> get threats => $_getList(20);
}

class WarpStatus extends $pb.GeneratedMessage {
  factory WarpStatus({
    $core.String? state,
    $core.String? error,
  }) {
    final result = WarpStatus._();
    if (state != null) result.state = state;
    if (error != null) result.error = error;
    return result;
  }

  WarpStatus._();

  factory WarpStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpStatus()..mergeFromBuffer(data, registry);
  factory WarpStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WarpStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WarpStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WarpStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WarpStatus copyWith(void Function(WarpStatus) updates) =>
      super.copyWith((message) => updates(message as WarpStatus)) as WarpStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WarpStatus() / WarpStatus.new instead')
  static WarpStatus create() => WarpStatus._();
  static $pb.GeneratedMessage $_createMessage() => WarpStatus._();
  @$core.override
  WarpStatus createEmptyInstance() => WarpStatus._();
  @$core.pragma('dart2js:noInline')
  static WarpStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WarpStatus>(WarpStatus.$_createMessage);
  static WarpStatus? _defaultInstance;

  /// connecting, up, down (nothing gets through WARP, and error says why) or unknown (the server or the network fails, not WARP).
  @$pb.TagNumber(1)
  $core.String get state => $_getSZ(0);
  @$pb.TagNumber(1)
  set state($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ExitInfo extends $pb.GeneratedMessage {
  factory ExitInfo({
    $core.String? ip,
    $core.String? country,
    $core.String? provider,
    $fixnum.Int64? atMs,
  }) {
    final result = ExitInfo._();
    if (ip != null) result.ip = ip;
    if (country != null) result.country = country;
    if (provider != null) result.provider = provider;
    if (atMs != null) result.atMs = atMs;
    return result;
  }

  ExitInfo._();

  factory ExitInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitInfo()..mergeFromBuffer(data, registry);
  factory ExitInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExitInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ExitInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ip')
    ..aOS(2, _omitFieldNames ? '' : 'country')
    ..aOS(3, _omitFieldNames ? '' : 'provider')
    ..aInt64(4, _omitFieldNames ? '' : 'atMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitInfo copyWith(void Function(ExitInfo) updates) =>
      super.copyWith((message) => updates(message as ExitInfo)) as ExitInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExitInfo() / ExitInfo.new instead')
  static ExitInfo create() => ExitInfo._();
  static $pb.GeneratedMessage $_createMessage() => ExitInfo._();
  @$core.override
  ExitInfo createEmptyInstance() => ExitInfo._();
  @$core.pragma('dart2js:noInline')
  static ExitInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExitInfo>(ExitInfo.$_createMessage);
  static ExitInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ip => $_getSZ(0);
  @$pb.TagNumber(1)
  set ip($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIp() => $_has(0);
  @$pb.TagNumber(1)
  void clearIp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get country => $_getSZ(1);
  @$pb.TagNumber(2)
  set country($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCountry() => $_has(1);
  @$pb.TagNumber(2)
  void clearCountry() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get provider => $_getSZ(2);
  @$pb.TagNumber(3)
  set provider($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProvider() => $_has(2);
  @$pb.TagNumber(3)
  void clearProvider() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get atMs => $_getI64(3);
  @$pb.TagNumber(4)
  set atMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearAtMs() => $_clearField(4);
}

class ExitStatus extends $pb.GeneratedMessage {
  factory ExitStatus({
    $core.String? ip,
    $core.String? country,
    $core.String? tunnel,
    $fixnum.Int64? atMs,
    $core.String? provider,
  }) {
    final result = ExitStatus._();
    if (ip != null) result.ip = ip;
    if (country != null) result.country = country;
    if (tunnel != null) result.tunnel = tunnel;
    if (atMs != null) result.atMs = atMs;
    if (provider != null) result.provider = provider;
    return result;
  }

  ExitStatus._();

  factory ExitStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitStatus()..mergeFromBuffer(data, registry);
  factory ExitStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExitStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ExitStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ip')
    ..aOS(2, _omitFieldNames ? '' : 'country')
    ..aOS(3, _omitFieldNames ? '' : 'tunnel')
    ..aInt64(4, _omitFieldNames ? '' : 'atMs')
    ..aOS(5, _omitFieldNames ? '' : 'provider')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitStatus copyWith(void Function(ExitStatus) updates) =>
      super.copyWith((message) => updates(message as ExitStatus)) as ExitStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExitStatus() / ExitStatus.new instead')
  static ExitStatus create() => ExitStatus._();
  static $pb.GeneratedMessage $_createMessage() => ExitStatus._();
  @$core.override
  ExitStatus createEmptyInstance() => ExitStatus._();
  @$core.pragma('dart2js:noInline')
  static ExitStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExitStatus>(ExitStatus.$_createMessage);
  static ExitStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ip => $_getSZ(0);
  @$pb.TagNumber(1)
  set ip($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIp() => $_has(0);
  @$pb.TagNumber(1)
  void clearIp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get country => $_getSZ(1);
  @$pb.TagNumber(2)
  set country($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCountry() => $_has(1);
  @$pb.TagNumber(2)
  void clearCountry() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tunnel => $_getSZ(2);
  @$pb.TagNumber(3)
  set tunnel($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTunnel() => $_has(2);
  @$pb.TagNumber(3)
  void clearTunnel() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get atMs => $_getI64(3);
  @$pb.TagNumber(4)
  set atMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearAtMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get provider => $_getSZ(4);
  @$pb.TagNumber(5)
  set provider($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProvider() => $_has(4);
  @$pb.TagNumber(5)
  void clearProvider() => $_clearField(5);
}

/// How the default tunnel is measured: three requests, every interval, when the connection comes up and when the tunnel changes.
class TestRecord extends $pb.GeneratedMessage {
  factory TestRecord({
    $core.int? ms,
    $core.String? error,
    $core.String? detail,
    $fixnum.Int64? atMs,
    $core.String? method,
    $core.String? url,
  }) {
    final result = TestRecord._();
    if (ms != null) result.ms = ms;
    if (error != null) result.error = error;
    if (detail != null) result.detail = detail;
    if (atMs != null) result.atMs = atMs;
    if (method != null) result.method = method;
    if (url != null) result.url = url;
    return result;
  }

  TestRecord._();

  factory TestRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRecord()..mergeFromBuffer(data, registry);
  factory TestRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRecord()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestRecord',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestRecord.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'ms')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOS(3, _omitFieldNames ? '' : 'detail')
    ..aInt64(4, _omitFieldNames ? '' : 'atMs')
    ..aOS(5, _omitFieldNames ? '' : 'method')
    ..aOS(6, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRecord copyWith(void Function(TestRecord) updates) =>
      super.copyWith((message) => updates(message as TestRecord)) as TestRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestRecord() / TestRecord.new instead')
  static TestRecord create() => TestRecord._();
  static $pb.GeneratedMessage $_createMessage() => TestRecord._();
  @$core.override
  TestRecord createEmptyInstance() => TestRecord._();
  @$core.pragma('dart2js:noInline')
  static TestRecord getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestRecord>(TestRecord.$_createMessage);
  static TestRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get ms => $_getIZ(0);
  @$pb.TagNumber(1)
  set ms($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get detail => $_getSZ(2);
  @$pb.TagNumber(3)
  set detail($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDetail() => $_has(2);
  @$pb.TagNumber(3)
  void clearDetail() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get atMs => $_getI64(3);
  @$pb.TagNumber(4)
  set atMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearAtMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get method => $_getSZ(4);
  @$pb.TagNumber(5)
  set method($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMethod() => $_has(4);
  @$pb.TagNumber(5)
  void clearMethod() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get url => $_getSZ(5);
  @$pb.TagNumber(6)
  set url($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearUrl() => $_clearField(6);
}

class LatencySpec extends $pb.GeneratedMessage {
  factory LatencySpec({
    $core.String? method,
    $core.String? url,
    $core.int? timeoutMs,
    $core.int? intervalSec,
  }) {
    final result = LatencySpec._();
    if (method != null) result.method = method;
    if (url != null) result.url = url;
    if (timeoutMs != null) result.timeoutMs = timeoutMs;
    if (intervalSec != null) result.intervalSec = intervalSec;
    return result;
  }

  LatencySpec._();

  factory LatencySpec.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LatencySpec()..mergeFromBuffer(data, registry);
  factory LatencySpec.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LatencySpec()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LatencySpec',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: LatencySpec.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'method')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..aI(3, _omitFieldNames ? '' : 'timeoutMs')
    ..aI(4, _omitFieldNames ? '' : 'intervalSec')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LatencySpec clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LatencySpec copyWith(void Function(LatencySpec) updates) =>
      super.copyWith((message) => updates(message as LatencySpec))
          as LatencySpec;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LatencySpec() / LatencySpec.new instead')
  static LatencySpec create() => LatencySpec._();
  static $pb.GeneratedMessage $_createMessage() => LatencySpec._();
  @$core.override
  LatencySpec createEmptyInstance() => LatencySpec._();
  @$core.pragma('dart2js:noInline')
  static LatencySpec getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LatencySpec>(
          LatencySpec.$_createMessage);
  static LatencySpec? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get method => $_getSZ(0);
  @$pb.TagNumber(1)
  set method($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMethod() => $_has(0);
  @$pb.TagNumber(1)
  void clearMethod() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get url => $_getSZ(1);
  @$pb.TagNumber(2)
  set url($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get timeoutMs => $_getIZ(2);
  @$pb.TagNumber(3)
  set timeoutMs($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTimeoutMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearTimeoutMs() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get intervalSec => $_getIZ(3);
  @$pb.TagNumber(4)
  set intervalSec($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIntervalSec() => $_has(3);
  @$pb.TagNumber(4)
  void clearIntervalSec() => $_clearField(4);
}

class LatencyStatus extends $pb.GeneratedMessage {
  factory LatencyStatus({
    $core.String? tunnel,
    $fixnum.Int64? atMs,
    $core.int? pingMs,
    $core.int? jitterMs,
    $core.int? lossPct,
    $core.int? sent,
    $core.bool? running,
    $core.bool? down,
  }) {
    final result = LatencyStatus._();
    if (tunnel != null) result.tunnel = tunnel;
    if (atMs != null) result.atMs = atMs;
    if (pingMs != null) result.pingMs = pingMs;
    if (jitterMs != null) result.jitterMs = jitterMs;
    if (lossPct != null) result.lossPct = lossPct;
    if (sent != null) result.sent = sent;
    if (running != null) result.running = running;
    if (down != null) result.down = down;
    return result;
  }

  LatencyStatus._();

  factory LatencyStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LatencyStatus()..mergeFromBuffer(data, registry);
  factory LatencyStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LatencyStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LatencyStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: LatencyStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'tunnel')
    ..aInt64(2, _omitFieldNames ? '' : 'atMs')
    ..aI(3, _omitFieldNames ? '' : 'pingMs')
    ..aI(4, _omitFieldNames ? '' : 'jitterMs')
    ..aI(5, _omitFieldNames ? '' : 'lossPct')
    ..aI(6, _omitFieldNames ? '' : 'sent')
    ..aOB(7, _omitFieldNames ? '' : 'running')
    ..aOB(8, _omitFieldNames ? '' : 'down')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LatencyStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LatencyStatus copyWith(void Function(LatencyStatus) updates) =>
      super.copyWith((message) => updates(message as LatencyStatus))
          as LatencyStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LatencyStatus() / LatencyStatus.new instead')
  static LatencyStatus create() => LatencyStatus._();
  static $pb.GeneratedMessage $_createMessage() => LatencyStatus._();
  @$core.override
  LatencyStatus createEmptyInstance() => LatencyStatus._();
  @$core.pragma('dart2js:noInline')
  static LatencyStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LatencyStatus>(
          LatencyStatus.$_createMessage);
  static LatencyStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get tunnel => $_getSZ(0);
  @$pb.TagNumber(1)
  set tunnel($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTunnel() => $_has(0);
  @$pb.TagNumber(1)
  void clearTunnel() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get atMs => $_getI64(1);
  @$pb.TagNumber(2)
  set atMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAtMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearAtMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get pingMs => $_getIZ(2);
  @$pb.TagNumber(3)
  set pingMs($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPingMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearPingMs() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get jitterMs => $_getIZ(3);
  @$pb.TagNumber(4)
  set jitterMs($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasJitterMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearJitterMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get lossPct => $_getIZ(4);
  @$pb.TagNumber(5)
  set lossPct($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLossPct() => $_has(4);
  @$pb.TagNumber(5)
  void clearLossPct() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get sent => $_getIZ(5);
  @$pb.TagNumber(6)
  set sent($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSent() => $_has(5);
  @$pb.TagNumber(6)
  void clearSent() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get running => $_getBF(6);
  @$pb.TagNumber(7)
  set running($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRunning() => $_has(6);
  @$pb.TagNumber(7)
  void clearRunning() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get down => $_getBF(7);
  @$pb.TagNumber(8)
  set down($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDown() => $_has(7);
  @$pb.TagNumber(8)
  void clearDown() => $_clearField(8);
}

class RunLatencyRequest extends $pb.GeneratedMessage {
  factory RunLatencyRequest() => RunLatencyRequest._();

  RunLatencyRequest._();

  factory RunLatencyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RunLatencyRequest()..mergeFromBuffer(data, registry);
  factory RunLatencyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RunLatencyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RunLatencyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RunLatencyRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RunLatencyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RunLatencyRequest copyWith(void Function(RunLatencyRequest) updates) =>
      super.copyWith((message) => updates(message as RunLatencyRequest))
          as RunLatencyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RunLatencyRequest() / RunLatencyRequest.new instead')
  static RunLatencyRequest create() => RunLatencyRequest._();
  static $pb.GeneratedMessage $_createMessage() => RunLatencyRequest._();
  @$core.override
  RunLatencyRequest createEmptyInstance() => RunLatencyRequest._();
  @$core.pragma('dart2js:noInline')
  static RunLatencyRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RunLatencyRequest>(
          RunLatencyRequest.$_createMessage);
  static RunLatencyRequest? _defaultInstance;
}

class RunLatencyResponse extends $pb.GeneratedMessage {
  factory RunLatencyResponse() => RunLatencyResponse._();

  RunLatencyResponse._();

  factory RunLatencyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RunLatencyResponse()..mergeFromBuffer(data, registry);
  factory RunLatencyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RunLatencyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RunLatencyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RunLatencyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RunLatencyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RunLatencyResponse copyWith(void Function(RunLatencyResponse) updates) =>
      super.copyWith((message) => updates(message as RunLatencyResponse))
          as RunLatencyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RunLatencyResponse() / RunLatencyResponse.new instead')
  static RunLatencyResponse create() => RunLatencyResponse._();
  static $pb.GeneratedMessage $_createMessage() => RunLatencyResponse._();
  @$core.override
  RunLatencyResponse createEmptyInstance() => RunLatencyResponse._();
  @$core.pragma('dart2js:noInline')
  static RunLatencyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RunLatencyResponse>(
          RunLatencyResponse.$_createMessage);
  static RunLatencyResponse? _defaultInstance;
}

class AutoStatus extends $pb.GeneratedMessage {
  factory AutoStatus({
    $core.String? current,
    $core.Iterable<$core.String>? active,
    $core.Iterable<$core.MapEntry<$core.String, $core.int>>? results,
    $fixnum.Int64? passAtMs,
    $core.bool? checking,
    $core.String? note,
    $core.String? switchFrom,
    $core.String? switchReason,
    $fixnum.Int64? switchAtMs,
    $core.bool? pooled,
    $core.Iterable<$core.MapEntry<$core.String, $core.int>>? speeds,
  }) {
    final result = AutoStatus._();
    if (current != null) result.current = current;
    if (active != null) result.active.addAll(active);
    if (results != null) result.results.addEntries(results);
    if (passAtMs != null) result.passAtMs = passAtMs;
    if (checking != null) result.checking = checking;
    if (note != null) result.note = note;
    if (switchFrom != null) result.switchFrom = switchFrom;
    if (switchReason != null) result.switchReason = switchReason;
    if (switchAtMs != null) result.switchAtMs = switchAtMs;
    if (pooled != null) result.pooled = pooled;
    if (speeds != null) result.speeds.addEntries(speeds);
    return result;
  }

  AutoStatus._();

  factory AutoStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoStatus()..mergeFromBuffer(data, registry);
  factory AutoStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AutoStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: AutoStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'current')
    ..pPS(2, _omitFieldNames ? '' : 'active')
    ..m<$core.String, $core.int>(3, _omitFieldNames ? '' : 'results',
        entryClassName: 'AutoStatus.ResultsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.O3,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..aInt64(4, _omitFieldNames ? '' : 'passAtMs')
    ..aOB(5, _omitFieldNames ? '' : 'checking')
    ..aOS(6, _omitFieldNames ? '' : 'note')
    ..aOS(7, _omitFieldNames ? '' : 'switchFrom')
    ..aOS(8, _omitFieldNames ? '' : 'switchReason')
    ..aInt64(9, _omitFieldNames ? '' : 'switchAtMs')
    ..aOB(10, _omitFieldNames ? '' : 'pooled')
    ..m<$core.String, $core.int>(11, _omitFieldNames ? '' : 'speeds',
        entryClassName: 'AutoStatus.SpeedsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.O3,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoStatus copyWith(void Function(AutoStatus) updates) =>
      super.copyWith((message) => updates(message as AutoStatus)) as AutoStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AutoStatus() / AutoStatus.new instead')
  static AutoStatus create() => AutoStatus._();
  static $pb.GeneratedMessage $_createMessage() => AutoStatus._();
  @$core.override
  AutoStatus createEmptyInstance() => AutoStatus._();
  @$core.pragma('dart2js:noInline')
  static AutoStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AutoStatus>(AutoStatus.$_createMessage);
  static AutoStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get current => $_getSZ(0);
  @$pb.TagNumber(1)
  set current($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCurrent() => $_has(0);
  @$pb.TagNumber(1)
  void clearCurrent() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get active => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.int> get results => $_getMap(2);

  @$pb.TagNumber(4)
  $fixnum.Int64 get passAtMs => $_getI64(3);
  @$pb.TagNumber(4)
  set passAtMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPassAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearPassAtMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get checking => $_getBF(4);
  @$pb.TagNumber(5)
  set checking($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChecking() => $_has(4);
  @$pb.TagNumber(5)
  void clearChecking() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get note => $_getSZ(5);
  @$pb.TagNumber(6)
  set note($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNote() => $_has(5);
  @$pb.TagNumber(6)
  void clearNote() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get switchFrom => $_getSZ(6);
  @$pb.TagNumber(7)
  set switchFrom($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSwitchFrom() => $_has(6);
  @$pb.TagNumber(7)
  void clearSwitchFrom() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get switchReason => $_getSZ(7);
  @$pb.TagNumber(8)
  set switchReason($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSwitchReason() => $_has(7);
  @$pb.TagNumber(8)
  void clearSwitchReason() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get switchAtMs => $_getI64(8);
  @$pb.TagNumber(9)
  set switchAtMs($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSwitchAtMs() => $_has(8);
  @$pb.TagNumber(9)
  void clearSwitchAtMs() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get pooled => $_getBF(9);
  @$pb.TagNumber(10)
  set pooled($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPooled() => $_has(9);
  @$pb.TagNumber(10)
  void clearPooled() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbMap<$core.String, $core.int> get speeds => $_getMap(10);
}

class TunnelStatus extends $pb.GeneratedMessage {
  factory TunnelStatus({
    $core.String? state,
    $core.String? error,
    $core.String? need,
    $core.String? localIp,
    $core.String? remoteIp,
    $1.Timestamp? since,
  }) {
    final result = TunnelStatus._();
    if (state != null) result.state = state;
    if (error != null) result.error = error;
    if (need != null) result.need = need;
    if (localIp != null) result.localIp = localIp;
    if (remoteIp != null) result.remoteIp = remoteIp;
    if (since != null) result.since = since;
    return result;
  }

  TunnelStatus._();

  factory TunnelStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelStatus()..mergeFromBuffer(data, registry);
  factory TunnelStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TunnelStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TunnelStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOS(3, _omitFieldNames ? '' : 'need')
    ..aOS(4, _omitFieldNames ? '' : 'localIp')
    ..aOS(5, _omitFieldNames ? '' : 'remoteIp')
    ..aOM<$1.Timestamp>(6, _omitFieldNames ? '' : 'since',
        subBuilder: $1.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelStatus copyWith(void Function(TunnelStatus) updates) =>
      super.copyWith((message) => updates(message as TunnelStatus))
          as TunnelStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TunnelStatus() / TunnelStatus.new instead')
  static TunnelStatus create() => TunnelStatus._();
  static $pb.GeneratedMessage $_createMessage() => TunnelStatus._();
  @$core.override
  TunnelStatus createEmptyInstance() => TunnelStatus._();
  @$core.pragma('dart2js:noInline')
  static TunnelStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TunnelStatus>(
          TunnelStatus.$_createMessage);
  static TunnelStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get state => $_getSZ(0);
  @$pb.TagNumber(1)
  set state($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get need => $_getSZ(2);
  @$pb.TagNumber(3)
  set need($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNeed() => $_has(2);
  @$pb.TagNumber(3)
  void clearNeed() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get localIp => $_getSZ(3);
  @$pb.TagNumber(4)
  set localIp($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLocalIp() => $_has(3);
  @$pb.TagNumber(4)
  void clearLocalIp() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get remoteIp => $_getSZ(4);
  @$pb.TagNumber(5)
  set remoteIp($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRemoteIp() => $_has(4);
  @$pb.TagNumber(5)
  void clearRemoteIp() => $_clearField(5);

  @$pb.TagNumber(6)
  $1.Timestamp get since => $_getN(5);
  @$pb.TagNumber(6)
  set since($1.Timestamp value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasSince() => $_has(5);
  @$pb.TagNumber(6)
  void clearSince() => $_clearField(6);
  @$pb.TagNumber(6)
  $1.Timestamp ensureSince() => $_ensure(5);
}

class ListCount extends $pb.GeneratedMessage {
  factory ListCount({
    $core.String? name,
    $core.String? action,
    $core.int? entries,
  }) {
    final result = ListCount._();
    if (name != null) result.name = name;
    if (action != null) result.action = action;
    if (entries != null) result.entries = entries;
    return result;
  }

  ListCount._();

  factory ListCount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCount()..mergeFromBuffer(data, registry);
  factory ListCount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ListCount.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aI(3, _omitFieldNames ? '' : 'entries')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCount copyWith(void Function(ListCount) updates) =>
      super.copyWith((message) => updates(message as ListCount)) as ListCount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListCount() / ListCount.new instead')
  static ListCount create() => ListCount._();
  static $pb.GeneratedMessage $_createMessage() => ListCount._();
  @$core.override
  ListCount createEmptyInstance() => ListCount._();
  @$core.pragma('dart2js:noInline')
  static ListCount getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCount>(ListCount.$_createMessage);
  static ListCount? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get entries => $_getIZ(2);
  @$pb.TagNumber(3)
  set entries($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEntries() => $_has(2);
  @$pb.TagNumber(3)
  void clearEntries() => $_clearField(3);
}

class KillSwitchStatus extends $pb.GeneratedMessage {
  factory KillSwitchStatus({
    $core.bool? armed,
    $core.String? error,
  }) {
    final result = KillSwitchStatus._();
    if (armed != null) result.armed = armed;
    if (error != null) result.error = error;
    return result;
  }

  KillSwitchStatus._();

  factory KillSwitchStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      KillSwitchStatus()..mergeFromBuffer(data, registry);
  factory KillSwitchStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      KillSwitchStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'KillSwitchStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: KillSwitchStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'armed')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KillSwitchStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KillSwitchStatus copyWith(void Function(KillSwitchStatus) updates) =>
      super.copyWith((message) => updates(message as KillSwitchStatus))
          as KillSwitchStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use KillSwitchStatus() / KillSwitchStatus.new instead')
  static KillSwitchStatus create() => KillSwitchStatus._();
  static $pb.GeneratedMessage $_createMessage() => KillSwitchStatus._();
  @$core.override
  KillSwitchStatus createEmptyInstance() => KillSwitchStatus._();
  @$core.pragma('dart2js:noInline')
  static KillSwitchStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<KillSwitchStatus>(
          KillSwitchStatus.$_createMessage);
  static KillSwitchStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get armed => $_getBF(0);
  @$pb.TagNumber(1)
  set armed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasArmed() => $_has(0);
  @$pb.TagNumber(1)
  void clearArmed() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class AnswerRequest extends $pb.GeneratedMessage {
  factory AnswerRequest({
    $core.String? id,
    $core.String? username,
    $core.String? password,
  }) {
    final result = AnswerRequest._();
    if (id != null) result.id = id;
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    return result;
  }

  AnswerRequest._();

  factory AnswerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerRequest()..mergeFromBuffer(data, registry);
  factory AnswerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: AnswerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerRequest copyWith(void Function(AnswerRequest) updates) =>
      super.copyWith((message) => updates(message as AnswerRequest))
          as AnswerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AnswerRequest() / AnswerRequest.new instead')
  static AnswerRequest create() => AnswerRequest._();
  static $pb.GeneratedMessage $_createMessage() => AnswerRequest._();
  @$core.override
  AnswerRequest createEmptyInstance() => AnswerRequest._();
  @$core.pragma('dart2js:noInline')
  static AnswerRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AnswerRequest>(
          AnswerRequest.$_createMessage);
  static AnswerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);
}

class AnswerResponse extends $pb.GeneratedMessage {
  factory AnswerResponse() => AnswerResponse._();

  AnswerResponse._();

  factory AnswerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerResponse()..mergeFromBuffer(data, registry);
  factory AnswerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: AnswerResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerResponse copyWith(void Function(AnswerResponse) updates) =>
      super.copyWith((message) => updates(message as AnswerResponse))
          as AnswerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AnswerResponse() / AnswerResponse.new instead')
  static AnswerResponse create() => AnswerResponse._();
  static $pb.GeneratedMessage $_createMessage() => AnswerResponse._();
  @$core.override
  AnswerResponse createEmptyInstance() => AnswerResponse._();
  @$core.pragma('dart2js:noInline')
  static AnswerResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AnswerResponse>(
          AnswerResponse.$_createMessage);
  static AnswerResponse? _defaultInstance;
}

class TestRequest extends $pb.GeneratedMessage {
  factory TestRequest({
    $core.Iterable<$core.String>? ids,
    $core.String? method,
    $core.String? url,
    $core.int? timeoutMs,
  }) {
    final result = TestRequest._();
    if (ids != null) result.ids.addAll(ids);
    if (method != null) result.method = method;
    if (url != null) result.url = url;
    if (timeoutMs != null) result.timeoutMs = timeoutMs;
    return result;
  }

  TestRequest._();

  factory TestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRequest()..mergeFromBuffer(data, registry);
  factory TestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..aOS(2, _omitFieldNames ? '' : 'method')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aI(4, _omitFieldNames ? '' : 'timeoutMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRequest copyWith(void Function(TestRequest) updates) =>
      super.copyWith((message) => updates(message as TestRequest))
          as TestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestRequest() / TestRequest.new instead')
  static TestRequest create() => TestRequest._();
  static $pb.GeneratedMessage $_createMessage() => TestRequest._();
  @$core.override
  TestRequest createEmptyInstance() => TestRequest._();
  @$core.pragma('dart2js:noInline')
  static TestRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestRequest>(
          TestRequest.$_createMessage);
  static TestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get method => $_getSZ(1);
  @$pb.TagNumber(2)
  set method($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMethod() => $_has(1);
  @$pb.TagNumber(2)
  void clearMethod() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get timeoutMs => $_getIZ(3);
  @$pb.TagNumber(4)
  set timeoutMs($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTimeoutMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearTimeoutMs() => $_clearField(4);
}

class TestResponse extends $pb.GeneratedMessage {
  factory TestResponse({
    $core.Iterable<$core.MapEntry<$core.String, TestResult>>? results,
  }) {
    final result = TestResponse._();
    if (results != null) result.results.addEntries(results);
    return result;
  }

  TestResponse._();

  factory TestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestResponse()..mergeFromBuffer(data, registry);
  factory TestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestResponse.$_createMessage)
    ..m<$core.String, TestResult>(1, _omitFieldNames ? '' : 'results',
        entryClassName: 'TestResponse.ResultsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: TestResult.$_createMessage,
        valueDefaultOrMaker: TestResult.getDefault,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestResponse copyWith(void Function(TestResponse) updates) =>
      super.copyWith((message) => updates(message as TestResponse))
          as TestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestResponse() / TestResponse.new instead')
  static TestResponse create() => TestResponse._();
  static $pb.GeneratedMessage $_createMessage() => TestResponse._();
  @$core.override
  TestResponse createEmptyInstance() => TestResponse._();
  @$core.pragma('dart2js:noInline')
  static TestResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestResponse>(
          TestResponse.$_createMessage);
  static TestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbMap<$core.String, TestResult> get results => $_getMap(0);
}

class TestResult extends $pb.GeneratedMessage {
  factory TestResult({
    $core.int? ms,
    $core.String? error,
    $core.String? detail,
  }) {
    final result = TestResult._();
    if (ms != null) result.ms = ms;
    if (error != null) result.error = error;
    if (detail != null) result.detail = detail;
    return result;
  }

  TestResult._();

  factory TestResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestResult()..mergeFromBuffer(data, registry);
  factory TestResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestResult.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'ms')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOS(3, _omitFieldNames ? '' : 'detail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestResult copyWith(void Function(TestResult) updates) =>
      super.copyWith((message) => updates(message as TestResult)) as TestResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestResult() / TestResult.new instead')
  static TestResult create() => TestResult._();
  static $pb.GeneratedMessage $_createMessage() => TestResult._();
  @$core.override
  TestResult createEmptyInstance() => TestResult._();
  @$core.pragma('dart2js:noInline')
  static TestResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestResult>(TestResult.$_createMessage);
  static TestResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get ms => $_getIZ(0);
  @$pb.TagNumber(1)
  set ms($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get detail => $_getSZ(2);
  @$pb.TagNumber(3)
  set detail($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDetail() => $_has(2);
  @$pb.TagNumber(3)
  void clearDetail() => $_clearField(3);
}

class ServerCountriesRequest extends $pb.GeneratedMessage {
  factory ServerCountriesRequest({
    $core.Iterable<$core.String>? ids,
  }) {
    final result = ServerCountriesRequest._();
    if (ids != null) result.ids.addAll(ids);
    return result;
  }

  ServerCountriesRequest._();

  factory ServerCountriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCountriesRequest()..mergeFromBuffer(data, registry);
  factory ServerCountriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCountriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerCountriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ServerCountriesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCountriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCountriesRequest copyWith(
          void Function(ServerCountriesRequest) updates) =>
      super.copyWith((message) => updates(message as ServerCountriesRequest))
          as ServerCountriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ServerCountriesRequest() / ServerCountriesRequest.new instead')
  static ServerCountriesRequest create() => ServerCountriesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ServerCountriesRequest._();
  @$core.override
  ServerCountriesRequest createEmptyInstance() => ServerCountriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ServerCountriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerCountriesRequest>(
          ServerCountriesRequest.$_createMessage);
  static ServerCountriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);
}

class ServerCountriesResponse extends $pb.GeneratedMessage {
  factory ServerCountriesResponse({
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? countries,
  }) {
    final result = ServerCountriesResponse._();
    if (countries != null) result.countries.addEntries(countries);
    return result;
  }

  ServerCountriesResponse._();

  factory ServerCountriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCountriesResponse()..mergeFromBuffer(data, registry);
  factory ServerCountriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCountriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerCountriesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ServerCountriesResponse.$_createMessage)
    ..m<$core.String, $core.String>(1, _omitFieldNames ? '' : 'countries',
        entryClassName: 'ServerCountriesResponse.CountriesEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('splitroute.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCountriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCountriesResponse copyWith(
          void Function(ServerCountriesResponse) updates) =>
      super.copyWith((message) => updates(message as ServerCountriesResponse))
          as ServerCountriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ServerCountriesResponse() / ServerCountriesResponse.new instead')
  static ServerCountriesResponse create() => ServerCountriesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ServerCountriesResponse._();
  @$core.override
  ServerCountriesResponse createEmptyInstance() => ServerCountriesResponse._();
  @$core.pragma('dart2js:noInline')
  static ServerCountriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerCountriesResponse>(
          ServerCountriesResponse.$_createMessage);
  static ServerCountriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbMap<$core.String, $core.String> get countries => $_getMap(0);
}

/// since_bucket also says what the app has stored: the service drops the buckets before it (API rev 34), so each is sent until the app asks past it.
class TrafficRequest extends $pb.GeneratedMessage {
  factory TrafficRequest({
    $fixnum.Int64? sinceBucket,
    $fixnum.Int64? sinceSpeedMs,
  }) {
    final result = TrafficRequest._();
    if (sinceBucket != null) result.sinceBucket = sinceBucket;
    if (sinceSpeedMs != null) result.sinceSpeedMs = sinceSpeedMs;
    return result;
  }

  TrafficRequest._();

  factory TrafficRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficRequest()..mergeFromBuffer(data, registry);
  factory TrafficRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TrafficRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TrafficRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sinceBucket')
    ..aInt64(2, _omitFieldNames ? '' : 'sinceSpeedMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficRequest copyWith(void Function(TrafficRequest) updates) =>
      super.copyWith((message) => updates(message as TrafficRequest))
          as TrafficRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TrafficRequest() / TrafficRequest.new instead')
  static TrafficRequest create() => TrafficRequest._();
  static $pb.GeneratedMessage $_createMessage() => TrafficRequest._();
  @$core.override
  TrafficRequest createEmptyInstance() => TrafficRequest._();
  @$core.pragma('dart2js:noInline')
  static TrafficRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TrafficRequest>(
          TrafficRequest.$_createMessage);
  static TrafficRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get sinceBucket => $_getI64(0);
  @$pb.TagNumber(1)
  set sinceBucket($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get sinceSpeedMs => $_getI64(1);
  @$pb.TagNumber(2)
  set sinceSpeedMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSinceSpeedMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearSinceSpeedMs() => $_clearField(2);
}

class TrafficResponse extends $pb.GeneratedMessage {
  factory TrafficResponse({
    $core.bool? recording,
    $core.Iterable<TrafficBucket>? buckets,
    $core.Iterable<SpeedSample>? speeds,
    TrafficSession? session,
  }) {
    final result = TrafficResponse._();
    if (recording != null) result.recording = recording;
    if (buckets != null) result.buckets.addAll(buckets);
    if (speeds != null) result.speeds.addAll(speeds);
    if (session != null) result.session = session;
    return result;
  }

  TrafficResponse._();

  factory TrafficResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficResponse()..mergeFromBuffer(data, registry);
  factory TrafficResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TrafficResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TrafficResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'recording')
    ..pPM<TrafficBucket>(2, _omitFieldNames ? '' : 'buckets',
        subBuilder: TrafficBucket.$_createMessage)
    ..pPM<SpeedSample>(3, _omitFieldNames ? '' : 'speeds',
        subBuilder: SpeedSample.$_createMessage)
    ..aOM<TrafficSession>(4, _omitFieldNames ? '' : 'session',
        subBuilder: TrafficSession.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficResponse copyWith(void Function(TrafficResponse) updates) =>
      super.copyWith((message) => updates(message as TrafficResponse))
          as TrafficResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TrafficResponse() / TrafficResponse.new instead')
  static TrafficResponse create() => TrafficResponse._();
  static $pb.GeneratedMessage $_createMessage() => TrafficResponse._();
  @$core.override
  TrafficResponse createEmptyInstance() => TrafficResponse._();
  @$core.pragma('dart2js:noInline')
  static TrafficResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TrafficResponse>(
          TrafficResponse.$_createMessage);
  static TrafficResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get recording => $_getBF(0);
  @$pb.TagNumber(1)
  set recording($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecording() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecording() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<TrafficBucket> get buckets => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<SpeedSample> get speeds => $_getList(2);

  @$pb.TagNumber(4)
  TrafficSession get session => $_getN(3);
  @$pb.TagNumber(4)
  set session(TrafficSession value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasSession() => $_has(3);
  @$pb.TagNumber(4)
  void clearSession() => $_clearField(4);
  @$pb.TagNumber(4)
  TrafficSession ensureSession() => $_ensure(3);
}

class TrafficBucket extends $pb.GeneratedMessage {
  factory TrafficBucket({
    $fixnum.Int64? bucket,
    $fixnum.Int64? directDown,
    $fixnum.Int64? directUp,
    $fixnum.Int64? proxyDown,
    $fixnum.Int64? proxyUp,
    $fixnum.Int64? peakDown,
    $fixnum.Int64? peakUp,
  }) {
    final result = TrafficBucket._();
    if (bucket != null) result.bucket = bucket;
    if (directDown != null) result.directDown = directDown;
    if (directUp != null) result.directUp = directUp;
    if (proxyDown != null) result.proxyDown = proxyDown;
    if (proxyUp != null) result.proxyUp = proxyUp;
    if (peakDown != null) result.peakDown = peakDown;
    if (peakUp != null) result.peakUp = peakUp;
    return result;
  }

  TrafficBucket._();

  factory TrafficBucket.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficBucket()..mergeFromBuffer(data, registry);
  factory TrafficBucket.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficBucket()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TrafficBucket',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TrafficBucket.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'bucket')
    ..aInt64(2, _omitFieldNames ? '' : 'directDown')
    ..aInt64(3, _omitFieldNames ? '' : 'directUp')
    ..aInt64(4, _omitFieldNames ? '' : 'proxyDown')
    ..aInt64(5, _omitFieldNames ? '' : 'proxyUp')
    ..aInt64(6, _omitFieldNames ? '' : 'peakDown')
    ..aInt64(7, _omitFieldNames ? '' : 'peakUp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficBucket clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficBucket copyWith(void Function(TrafficBucket) updates) =>
      super.copyWith((message) => updates(message as TrafficBucket))
          as TrafficBucket;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TrafficBucket() / TrafficBucket.new instead')
  static TrafficBucket create() => TrafficBucket._();
  static $pb.GeneratedMessage $_createMessage() => TrafficBucket._();
  @$core.override
  TrafficBucket createEmptyInstance() => TrafficBucket._();
  @$core.pragma('dart2js:noInline')
  static TrafficBucket getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TrafficBucket>(
          TrafficBucket.$_createMessage);
  static TrafficBucket? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get bucket => $_getI64(0);
  @$pb.TagNumber(1)
  set bucket($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get directDown => $_getI64(1);
  @$pb.TagNumber(2)
  set directDown($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDirectDown() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirectDown() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get directUp => $_getI64(2);
  @$pb.TagNumber(3)
  set directUp($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDirectUp() => $_has(2);
  @$pb.TagNumber(3)
  void clearDirectUp() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get proxyDown => $_getI64(3);
  @$pb.TagNumber(4)
  set proxyDown($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProxyDown() => $_has(3);
  @$pb.TagNumber(4)
  void clearProxyDown() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get proxyUp => $_getI64(4);
  @$pb.TagNumber(5)
  set proxyUp($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProxyUp() => $_has(4);
  @$pb.TagNumber(5)
  void clearProxyUp() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get peakDown => $_getI64(5);
  @$pb.TagNumber(6)
  set peakDown($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPeakDown() => $_has(5);
  @$pb.TagNumber(6)
  void clearPeakDown() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get peakUp => $_getI64(6);
  @$pb.TagNumber(7)
  set peakUp($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPeakUp() => $_has(6);
  @$pb.TagNumber(7)
  void clearPeakUp() => $_clearField(7);
}

class UsageRequest extends $pb.GeneratedMessage {
  factory UsageRequest({
    $fixnum.Int64? sinceSlot,
  }) {
    final result = UsageRequest._();
    if (sinceSlot != null) result.sinceSlot = sinceSlot;
    return result;
  }

  UsageRequest._();

  factory UsageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageRequest()..mergeFromBuffer(data, registry);
  factory UsageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsageRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: UsageRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sinceSlot')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageRequest copyWith(void Function(UsageRequest) updates) =>
      super.copyWith((message) => updates(message as UsageRequest))
          as UsageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UsageRequest() / UsageRequest.new instead')
  static UsageRequest create() => UsageRequest._();
  static $pb.GeneratedMessage $_createMessage() => UsageRequest._();
  @$core.override
  UsageRequest createEmptyInstance() => UsageRequest._();
  @$core.pragma('dart2js:noInline')
  static UsageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UsageRequest>(
          UsageRequest.$_createMessage);
  static UsageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get sinceSlot => $_getI64(0);
  @$pb.TagNumber(1)
  set sinceSlot($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceSlot() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceSlot() => $_clearField(1);
}

class UsageResponse extends $pb.GeneratedMessage {
  factory UsageResponse({
    $core.bool? recording,
    $core.Iterable<UsageEntry>? entries,
  }) {
    final result = UsageResponse._();
    if (recording != null) result.recording = recording;
    if (entries != null) result.entries.addAll(entries);
    return result;
  }

  UsageResponse._();

  factory UsageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageResponse()..mergeFromBuffer(data, registry);
  factory UsageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsageResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: UsageResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'recording')
    ..pPM<UsageEntry>(2, _omitFieldNames ? '' : 'entries',
        subBuilder: UsageEntry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageResponse copyWith(void Function(UsageResponse) updates) =>
      super.copyWith((message) => updates(message as UsageResponse))
          as UsageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UsageResponse() / UsageResponse.new instead')
  static UsageResponse create() => UsageResponse._();
  static $pb.GeneratedMessage $_createMessage() => UsageResponse._();
  @$core.override
  UsageResponse createEmptyInstance() => UsageResponse._();
  @$core.pragma('dart2js:noInline')
  static UsageResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UsageResponse>(
          UsageResponse.$_createMessage);
  static UsageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get recording => $_getBF(0);
  @$pb.TagNumber(1)
  set recording($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecording() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecording() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<UsageEntry> get entries => $_getList(1);
}

class UsageEntry extends $pb.GeneratedMessage {
  factory UsageEntry({
    $fixnum.Int64? slot,
    $core.String? app,
    $core.String? site,
    $core.bool? direct,
    $core.bool? pooled,
    $core.String? tunnel,
    $fixnum.Int64? up,
    $fixnum.Int64? down,
  }) {
    final result = UsageEntry._();
    if (slot != null) result.slot = slot;
    if (app != null) result.app = app;
    if (site != null) result.site = site;
    if (direct != null) result.direct = direct;
    if (pooled != null) result.pooled = pooled;
    if (tunnel != null) result.tunnel = tunnel;
    if (up != null) result.up = up;
    if (down != null) result.down = down;
    return result;
  }

  UsageEntry._();

  factory UsageEntry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageEntry()..mergeFromBuffer(data, registry);
  factory UsageEntry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsageEntry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsageEntry',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: UsageEntry.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'slot')
    ..aOS(2, _omitFieldNames ? '' : 'app')
    ..aOS(3, _omitFieldNames ? '' : 'site')
    ..aOB(4, _omitFieldNames ? '' : 'direct')
    ..aOB(5, _omitFieldNames ? '' : 'pooled')
    ..aOS(6, _omitFieldNames ? '' : 'tunnel')
    ..aInt64(7, _omitFieldNames ? '' : 'up')
    ..aInt64(8, _omitFieldNames ? '' : 'down')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageEntry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsageEntry copyWith(void Function(UsageEntry) updates) =>
      super.copyWith((message) => updates(message as UsageEntry)) as UsageEntry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UsageEntry() / UsageEntry.new instead')
  static UsageEntry create() => UsageEntry._();
  static $pb.GeneratedMessage $_createMessage() => UsageEntry._();
  @$core.override
  UsageEntry createEmptyInstance() => UsageEntry._();
  @$core.pragma('dart2js:noInline')
  static UsageEntry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UsageEntry>(UsageEntry.$_createMessage);
  static UsageEntry? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get slot => $_getI64(0);
  @$pb.TagNumber(1)
  set slot($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSlot() => $_has(0);
  @$pb.TagNumber(1)
  void clearSlot() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get app => $_getSZ(1);
  @$pb.TagNumber(2)
  set app($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasApp() => $_has(1);
  @$pb.TagNumber(2)
  void clearApp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get site => $_getSZ(2);
  @$pb.TagNumber(3)
  set site($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSite() => $_has(2);
  @$pb.TagNumber(3)
  void clearSite() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get direct => $_getBF(3);
  @$pb.TagNumber(4)
  set direct($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDirect() => $_has(3);
  @$pb.TagNumber(4)
  void clearDirect() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get pooled => $_getBF(4);
  @$pb.TagNumber(5)
  set pooled($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPooled() => $_has(4);
  @$pb.TagNumber(5)
  void clearPooled() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get tunnel => $_getSZ(5);
  @$pb.TagNumber(6)
  set tunnel($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTunnel() => $_has(5);
  @$pb.TagNumber(6)
  void clearTunnel() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get up => $_getI64(6);
  @$pb.TagNumber(7)
  set up($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUp() => $_has(6);
  @$pb.TagNumber(7)
  void clearUp() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get down => $_getI64(7);
  @$pb.TagNumber(8)
  set down($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDown() => $_has(7);
  @$pb.TagNumber(8)
  void clearDown() => $_clearField(8);
}

class TrafficSession extends $pb.GeneratedMessage {
  factory TrafficSession({
    $fixnum.Int64? sinceMs,
    $fixnum.Int64? down,
    $fixnum.Int64? up,
    $fixnum.Int64? peakDown,
    $fixnum.Int64? peakUp,
  }) {
    final result = TrafficSession._();
    if (sinceMs != null) result.sinceMs = sinceMs;
    if (down != null) result.down = down;
    if (up != null) result.up = up;
    if (peakDown != null) result.peakDown = peakDown;
    if (peakUp != null) result.peakUp = peakUp;
    return result;
  }

  TrafficSession._();

  factory TrafficSession.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficSession()..mergeFromBuffer(data, registry);
  factory TrafficSession.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrafficSession()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TrafficSession',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TrafficSession.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sinceMs')
    ..aInt64(2, _omitFieldNames ? '' : 'down')
    ..aInt64(3, _omitFieldNames ? '' : 'up')
    ..aInt64(4, _omitFieldNames ? '' : 'peakDown')
    ..aInt64(5, _omitFieldNames ? '' : 'peakUp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficSession clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrafficSession copyWith(void Function(TrafficSession) updates) =>
      super.copyWith((message) => updates(message as TrafficSession))
          as TrafficSession;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TrafficSession() / TrafficSession.new instead')
  static TrafficSession create() => TrafficSession._();
  static $pb.GeneratedMessage $_createMessage() => TrafficSession._();
  @$core.override
  TrafficSession createEmptyInstance() => TrafficSession._();
  @$core.pragma('dart2js:noInline')
  static TrafficSession getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TrafficSession>(
          TrafficSession.$_createMessage);
  static TrafficSession? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get sinceMs => $_getI64(0);
  @$pb.TagNumber(1)
  set sinceMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get down => $_getI64(1);
  @$pb.TagNumber(2)
  set down($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDown() => $_has(1);
  @$pb.TagNumber(2)
  void clearDown() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get up => $_getI64(2);
  @$pb.TagNumber(3)
  set up($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUp() => $_has(2);
  @$pb.TagNumber(3)
  void clearUp() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get peakDown => $_getI64(3);
  @$pb.TagNumber(4)
  set peakDown($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPeakDown() => $_has(3);
  @$pb.TagNumber(4)
  void clearPeakDown() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get peakUp => $_getI64(4);
  @$pb.TagNumber(5)
  set peakUp($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPeakUp() => $_has(4);
  @$pb.TagNumber(5)
  void clearPeakUp() => $_clearField(5);
}

class SpeedSample extends $pb.GeneratedMessage {
  factory SpeedSample({
    $fixnum.Int64? tMs,
    $fixnum.Int64? down,
    $fixnum.Int64? up,
  }) {
    final result = SpeedSample._();
    if (tMs != null) result.tMs = tMs;
    if (down != null) result.down = down;
    if (up != null) result.up = up;
    return result;
  }

  SpeedSample._();

  factory SpeedSample.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedSample()..mergeFromBuffer(data, registry);
  factory SpeedSample.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedSample()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SpeedSample',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: SpeedSample.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'tMs')
    ..aInt64(2, _omitFieldNames ? '' : 'down')
    ..aInt64(3, _omitFieldNames ? '' : 'up')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedSample clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedSample copyWith(void Function(SpeedSample) updates) =>
      super.copyWith((message) => updates(message as SpeedSample))
          as SpeedSample;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SpeedSample() / SpeedSample.new instead')
  static SpeedSample create() => SpeedSample._();
  static $pb.GeneratedMessage $_createMessage() => SpeedSample._();
  @$core.override
  SpeedSample createEmptyInstance() => SpeedSample._();
  @$core.pragma('dart2js:noInline')
  static SpeedSample getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SpeedSample>(
          SpeedSample.$_createMessage);
  static SpeedSample? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get tMs => $_getI64(0);
  @$pb.TagNumber(1)
  set tMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearTMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get down => $_getI64(1);
  @$pb.TagNumber(2)
  set down($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDown() => $_has(1);
  @$pb.TagNumber(2)
  void clearDown() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get up => $_getI64(2);
  @$pb.TagNumber(3)
  set up($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUp() => $_has(2);
  @$pb.TagNumber(3)
  void clearUp() => $_clearField(3);
}

class LogsRequest extends $pb.GeneratedMessage {
  factory LogsRequest() => LogsRequest._();

  LogsRequest._();

  factory LogsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogsRequest()..mergeFromBuffer(data, registry);
  factory LogsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: LogsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogsRequest copyWith(void Function(LogsRequest) updates) =>
      super.copyWith((message) => updates(message as LogsRequest))
          as LogsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LogsRequest() / LogsRequest.new instead')
  static LogsRequest create() => LogsRequest._();
  static $pb.GeneratedMessage $_createMessage() => LogsRequest._();
  @$core.override
  LogsRequest createEmptyInstance() => LogsRequest._();
  @$core.pragma('dart2js:noInline')
  static LogsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LogsRequest>(
          LogsRequest.$_createMessage);
  static LogsRequest? _defaultInstance;
}

class LogsResponse extends $pb.GeneratedMessage {
  factory LogsResponse({
    $core.Iterable<$core.String>? lines,
    $core.Iterable<$fixnum.Int64>? atMs,
  }) {
    final result = LogsResponse._();
    if (lines != null) result.lines.addAll(lines);
    if (atMs != null) result.atMs.addAll(atMs);
    return result;
  }

  LogsResponse._();

  factory LogsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogsResponse()..mergeFromBuffer(data, registry);
  factory LogsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: LogsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'lines')
    ..p<$fixnum.Int64>(2, _omitFieldNames ? '' : 'atMs', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogsResponse copyWith(void Function(LogsResponse) updates) =>
      super.copyWith((message) => updates(message as LogsResponse))
          as LogsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LogsResponse() / LogsResponse.new instead')
  static LogsResponse create() => LogsResponse._();
  static $pb.GeneratedMessage $_createMessage() => LogsResponse._();
  @$core.override
  LogsResponse createEmptyInstance() => LogsResponse._();
  @$core.pragma('dart2js:noInline')
  static LogsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LogsResponse>(
          LogsResponse.$_createMessage);
  static LogsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get lines => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$fixnum.Int64> get atMs => $_getList(1);
}

class RouteTestRequest extends $pb.GeneratedMessage {
  factory RouteTestRequest({
    $core.String? query,
  }) {
    final result = RouteTestRequest._();
    if (query != null) result.query = query;
    return result;
  }

  RouteTestRequest._();

  factory RouteTestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteTestRequest()..mergeFromBuffer(data, registry);
  factory RouteTestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteTestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RouteTestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RouteTestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteTestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteTestRequest copyWith(void Function(RouteTestRequest) updates) =>
      super.copyWith((message) => updates(message as RouteTestRequest))
          as RouteTestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RouteTestRequest() / RouteTestRequest.new instead')
  static RouteTestRequest create() => RouteTestRequest._();
  static $pb.GeneratedMessage $_createMessage() => RouteTestRequest._();
  @$core.override
  RouteTestRequest createEmptyInstance() => RouteTestRequest._();
  @$core.pragma('dart2js:noInline')
  static RouteTestRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RouteTestRequest>(
          RouteTestRequest.$_createMessage);
  static RouteTestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);
}

class RouteResult extends $pb.GeneratedMessage {
  factory RouteResult({
    $core.String? kind,
    $core.String? list,
    $core.String? action,
    $core.String? tunnel,
    $core.Iterable<$core.String>? notes,
    $core.String? address,
    $core.String? unresolved,
  }) {
    final result = RouteResult._();
    if (kind != null) result.kind = kind;
    if (list != null) result.list = list;
    if (action != null) result.action = action;
    if (tunnel != null) result.tunnel = tunnel;
    if (notes != null) result.notes.addAll(notes);
    if (address != null) result.address = address;
    if (unresolved != null) result.unresolved = unresolved;
    return result;
  }

  RouteResult._();

  factory RouteResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteResult()..mergeFromBuffer(data, registry);
  factory RouteResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RouteResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RouteResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aOS(2, _omitFieldNames ? '' : 'list')
    ..aOS(3, _omitFieldNames ? '' : 'action')
    ..aOS(4, _omitFieldNames ? '' : 'tunnel')
    ..pPS(5, _omitFieldNames ? '' : 'notes')
    ..aOS(6, _omitFieldNames ? '' : 'address')
    ..aOS(7, _omitFieldNames ? '' : 'unresolved')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteResult copyWith(void Function(RouteResult) updates) =>
      super.copyWith((message) => updates(message as RouteResult))
          as RouteResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RouteResult() / RouteResult.new instead')
  static RouteResult create() => RouteResult._();
  static $pb.GeneratedMessage $_createMessage() => RouteResult._();
  @$core.override
  RouteResult createEmptyInstance() => RouteResult._();
  @$core.pragma('dart2js:noInline')
  static RouteResult getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RouteResult>(
          RouteResult.$_createMessage);
  static RouteResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get list => $_getSZ(1);
  @$pb.TagNumber(2)
  set list($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasList() => $_has(1);
  @$pb.TagNumber(2)
  void clearList() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get action => $_getSZ(2);
  @$pb.TagNumber(3)
  set action($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAction() => $_has(2);
  @$pb.TagNumber(3)
  void clearAction() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get tunnel => $_getSZ(3);
  @$pb.TagNumber(4)
  set tunnel($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTunnel() => $_has(3);
  @$pb.TagNumber(4)
  void clearTunnel() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get notes => $_getList(4);

  @$pb.TagNumber(6)
  $core.String get address => $_getSZ(5);
  @$pb.TagNumber(6)
  set address($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAddress() => $_has(5);
  @$pb.TagNumber(6)
  void clearAddress() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get unresolved => $_getSZ(6);
  @$pb.TagNumber(7)
  set unresolved($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUnresolved() => $_has(6);
  @$pb.TagNumber(7)
  void clearUnresolved() => $_clearField(7);
}

/// closed_since_ms leaves out the connections that closed before it: the now_ms of the last answer, or 0 for all that are remembered.
class ConnectionsRequest extends $pb.GeneratedMessage {
  factory ConnectionsRequest({
    $fixnum.Int64? closedSinceMs,
  }) {
    final result = ConnectionsRequest._();
    if (closedSinceMs != null) result.closedSinceMs = closedSinceMs;
    return result;
  }

  ConnectionsRequest._();

  factory ConnectionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionsRequest()..mergeFromBuffer(data, registry);
  factory ConnectionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ConnectionsRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'closedSinceMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionsRequest copyWith(void Function(ConnectionsRequest) updates) =>
      super.copyWith((message) => updates(message as ConnectionsRequest))
          as ConnectionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectionsRequest() / ConnectionsRequest.new instead')
  static ConnectionsRequest create() => ConnectionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConnectionsRequest._();
  @$core.override
  ConnectionsRequest createEmptyInstance() => ConnectionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ConnectionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConnectionsRequest>(
          ConnectionsRequest.$_createMessage);
  static ConnectionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get closedSinceMs => $_getI64(0);
  @$pb.TagNumber(1)
  set closedSinceMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClosedSinceMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearClosedSinceMs() => $_clearField(1);
}

class ConnectionsResponse extends $pb.GeneratedMessage {
  factory ConnectionsResponse({
    $core.bool? running,
    $fixnum.Int64? nowMs,
    $core.Iterable<Connection>? connections,
    $core.Iterable<BlockedRequest>? blocked,
  }) {
    final result = ConnectionsResponse._();
    if (running != null) result.running = running;
    if (nowMs != null) result.nowMs = nowMs;
    if (connections != null) result.connections.addAll(connections);
    if (blocked != null) result.blocked.addAll(blocked);
    return result;
  }

  ConnectionsResponse._();

  factory ConnectionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionsResponse()..mergeFromBuffer(data, registry);
  factory ConnectionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ConnectionsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'running')
    ..aInt64(2, _omitFieldNames ? '' : 'nowMs')
    ..pPM<Connection>(3, _omitFieldNames ? '' : 'connections',
        subBuilder: Connection.$_createMessage)
    ..pPM<BlockedRequest>(4, _omitFieldNames ? '' : 'blocked',
        subBuilder: BlockedRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionsResponse copyWith(void Function(ConnectionsResponse) updates) =>
      super.copyWith((message) => updates(message as ConnectionsResponse))
          as ConnectionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ConnectionsResponse() / ConnectionsResponse.new instead')
  static ConnectionsResponse create() => ConnectionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConnectionsResponse._();
  @$core.override
  ConnectionsResponse createEmptyInstance() => ConnectionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ConnectionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConnectionsResponse>(
          ConnectionsResponse.$_createMessage);
  static ConnectionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get running => $_getBF(0);
  @$pb.TagNumber(1)
  set running($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRunning() => $_has(0);
  @$pb.TagNumber(1)
  void clearRunning() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get nowMs => $_getI64(1);
  @$pb.TagNumber(2)
  set nowMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNowMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearNowMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Connection> get connections => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<BlockedRequest> get blocked => $_getList(3);
}

/// BlockedRequest is a request that a rule refused; the same one made again is counted, not repeated. Its fields are as in Connection.
class BlockedRequest extends $pb.GeneratedMessage {
  factory BlockedRequest({
    $core.String? id,
    $core.String? network,
    $core.String? host,
    $core.String? address,
    $core.int? port,
    $core.String? app,
    $core.String? rule,
    $core.String? list,
    $fixnum.Int64? count,
    $fixnum.Int64? firstMs,
    $fixnum.Int64? lastMs,
    $core.String? protocol,
  }) {
    final result = BlockedRequest._();
    if (id != null) result.id = id;
    if (network != null) result.network = network;
    if (host != null) result.host = host;
    if (address != null) result.address = address;
    if (port != null) result.port = port;
    if (app != null) result.app = app;
    if (rule != null) result.rule = rule;
    if (list != null) result.list = list;
    if (count != null) result.count = count;
    if (firstMs != null) result.firstMs = firstMs;
    if (lastMs != null) result.lastMs = lastMs;
    if (protocol != null) result.protocol = protocol;
    return result;
  }

  BlockedRequest._();

  factory BlockedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockedRequest()..mergeFromBuffer(data, registry);
  factory BlockedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlockedRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: BlockedRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'network')
    ..aOS(3, _omitFieldNames ? '' : 'host')
    ..aOS(4, _omitFieldNames ? '' : 'address')
    ..aI(5, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOS(6, _omitFieldNames ? '' : 'app')
    ..aOS(7, _omitFieldNames ? '' : 'rule')
    ..aOS(8, _omitFieldNames ? '' : 'list')
    ..aInt64(9, _omitFieldNames ? '' : 'count')
    ..aInt64(10, _omitFieldNames ? '' : 'firstMs')
    ..aInt64(11, _omitFieldNames ? '' : 'lastMs')
    ..aOS(12, _omitFieldNames ? '' : 'protocol')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockedRequest copyWith(void Function(BlockedRequest) updates) =>
      super.copyWith((message) => updates(message as BlockedRequest))
          as BlockedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlockedRequest() / BlockedRequest.new instead')
  static BlockedRequest create() => BlockedRequest._();
  static $pb.GeneratedMessage $_createMessage() => BlockedRequest._();
  @$core.override
  BlockedRequest createEmptyInstance() => BlockedRequest._();
  @$core.pragma('dart2js:noInline')
  static BlockedRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BlockedRequest>(
          BlockedRequest.$_createMessage);
  static BlockedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get network => $_getSZ(1);
  @$pb.TagNumber(2)
  set network($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNetwork() => $_has(1);
  @$pb.TagNumber(2)
  void clearNetwork() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get host => $_getSZ(2);
  @$pb.TagNumber(3)
  set host($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHost() => $_has(2);
  @$pb.TagNumber(3)
  void clearHost() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get address => $_getSZ(3);
  @$pb.TagNumber(4)
  set address($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAddress() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddress() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get port => $_getIZ(4);
  @$pb.TagNumber(5)
  set port($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPort() => $_has(4);
  @$pb.TagNumber(5)
  void clearPort() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get app => $_getSZ(5);
  @$pb.TagNumber(6)
  set app($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasApp() => $_has(5);
  @$pb.TagNumber(6)
  void clearApp() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get rule => $_getSZ(6);
  @$pb.TagNumber(7)
  set rule($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRule() => $_has(6);
  @$pb.TagNumber(7)
  void clearRule() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get list => $_getSZ(7);
  @$pb.TagNumber(8)
  set list($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasList() => $_has(7);
  @$pb.TagNumber(8)
  void clearList() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get count => $_getI64(8);
  @$pb.TagNumber(9)
  set count($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCount() => $_has(8);
  @$pb.TagNumber(9)
  void clearCount() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get firstMs => $_getI64(9);
  @$pb.TagNumber(10)
  set firstMs($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasFirstMs() => $_has(9);
  @$pb.TagNumber(10)
  void clearFirstMs() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get lastMs => $_getI64(10);
  @$pb.TagNumber(11)
  set lastMs($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasLastMs() => $_has(10);
  @$pb.TagNumber(11)
  void clearLastMs() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get protocol => $_getSZ(11);
  @$pb.TagNumber(12)
  set protocol($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasProtocol() => $_has(11);
  @$pb.TagNumber(12)
  void clearProtocol() => $_clearField(12);
}

class Connection extends $pb.GeneratedMessage {
  factory Connection({
    $core.String? id,
    $core.String? network,
    $core.String? host,
    $core.String? address,
    $core.int? port,
    $core.String? source,
    $core.String? app,
    $core.String? protocol,
    $core.String? rule,
    $core.String? list,
    $core.bool? direct,
    $core.String? tunnel,
    $core.bool? pooled,
    $fixnum.Int64? up,
    $fixnum.Int64? down,
    $fixnum.Int64? startedMs,
    $fixnum.Int64? closedMs,
  }) {
    final result = Connection._();
    if (id != null) result.id = id;
    if (network != null) result.network = network;
    if (host != null) result.host = host;
    if (address != null) result.address = address;
    if (port != null) result.port = port;
    if (source != null) result.source = source;
    if (app != null) result.app = app;
    if (protocol != null) result.protocol = protocol;
    if (rule != null) result.rule = rule;
    if (list != null) result.list = list;
    if (direct != null) result.direct = direct;
    if (tunnel != null) result.tunnel = tunnel;
    if (pooled != null) result.pooled = pooled;
    if (up != null) result.up = up;
    if (down != null) result.down = down;
    if (startedMs != null) result.startedMs = startedMs;
    if (closedMs != null) result.closedMs = closedMs;
    return result;
  }

  Connection._();

  factory Connection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Connection()..mergeFromBuffer(data, registry);
  factory Connection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Connection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Connection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Connection.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'network')
    ..aOS(3, _omitFieldNames ? '' : 'host')
    ..aOS(4, _omitFieldNames ? '' : 'address')
    ..aI(5, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOS(6, _omitFieldNames ? '' : 'source')
    ..aOS(7, _omitFieldNames ? '' : 'app')
    ..aOS(8, _omitFieldNames ? '' : 'protocol')
    ..aOS(9, _omitFieldNames ? '' : 'rule')
    ..aOS(10, _omitFieldNames ? '' : 'list')
    ..aOB(11, _omitFieldNames ? '' : 'direct')
    ..aOS(12, _omitFieldNames ? '' : 'tunnel')
    ..aOB(13, _omitFieldNames ? '' : 'pooled')
    ..aInt64(14, _omitFieldNames ? '' : 'up')
    ..aInt64(15, _omitFieldNames ? '' : 'down')
    ..aInt64(16, _omitFieldNames ? '' : 'startedMs')
    ..aInt64(17, _omitFieldNames ? '' : 'closedMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Connection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Connection copyWith(void Function(Connection) updates) =>
      super.copyWith((message) => updates(message as Connection)) as Connection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Connection() / Connection.new instead')
  static Connection create() => Connection._();
  static $pb.GeneratedMessage $_createMessage() => Connection._();
  @$core.override
  Connection createEmptyInstance() => Connection._();
  @$core.pragma('dart2js:noInline')
  static Connection getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Connection>(Connection.$_createMessage);
  static Connection? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get network => $_getSZ(1);
  @$pb.TagNumber(2)
  set network($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNetwork() => $_has(1);
  @$pb.TagNumber(2)
  void clearNetwork() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get host => $_getSZ(2);
  @$pb.TagNumber(3)
  set host($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHost() => $_has(2);
  @$pb.TagNumber(3)
  void clearHost() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get address => $_getSZ(3);
  @$pb.TagNumber(4)
  set address($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAddress() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddress() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get port => $_getIZ(4);
  @$pb.TagNumber(5)
  set port($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPort() => $_has(4);
  @$pb.TagNumber(5)
  void clearPort() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get source => $_getSZ(5);
  @$pb.TagNumber(6)
  set source($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSource() => $_has(5);
  @$pb.TagNumber(6)
  void clearSource() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get app => $_getSZ(6);
  @$pb.TagNumber(7)
  set app($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasApp() => $_has(6);
  @$pb.TagNumber(7)
  void clearApp() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get protocol => $_getSZ(7);
  @$pb.TagNumber(8)
  set protocol($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasProtocol() => $_has(7);
  @$pb.TagNumber(8)
  void clearProtocol() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get rule => $_getSZ(8);
  @$pb.TagNumber(9)
  set rule($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasRule() => $_has(8);
  @$pb.TagNumber(9)
  void clearRule() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get list => $_getSZ(9);
  @$pb.TagNumber(10)
  set list($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasList() => $_has(9);
  @$pb.TagNumber(10)
  void clearList() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get direct => $_getBF(10);
  @$pb.TagNumber(11)
  set direct($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasDirect() => $_has(10);
  @$pb.TagNumber(11)
  void clearDirect() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get tunnel => $_getSZ(11);
  @$pb.TagNumber(12)
  set tunnel($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTunnel() => $_has(11);
  @$pb.TagNumber(12)
  void clearTunnel() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get pooled => $_getBF(12);
  @$pb.TagNumber(13)
  set pooled($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasPooled() => $_has(12);
  @$pb.TagNumber(13)
  void clearPooled() => $_clearField(13);

  @$pb.TagNumber(14)
  $fixnum.Int64 get up => $_getI64(13);
  @$pb.TagNumber(14)
  set up($fixnum.Int64 value) => $_setInt64(13, value);
  @$pb.TagNumber(14)
  $core.bool hasUp() => $_has(13);
  @$pb.TagNumber(14)
  void clearUp() => $_clearField(14);

  @$pb.TagNumber(15)
  $fixnum.Int64 get down => $_getI64(14);
  @$pb.TagNumber(15)
  set down($fixnum.Int64 value) => $_setInt64(14, value);
  @$pb.TagNumber(15)
  $core.bool hasDown() => $_has(14);
  @$pb.TagNumber(15)
  void clearDown() => $_clearField(15);

  @$pb.TagNumber(16)
  $fixnum.Int64 get startedMs => $_getI64(15);
  @$pb.TagNumber(16)
  set startedMs($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasStartedMs() => $_has(15);
  @$pb.TagNumber(16)
  void clearStartedMs() => $_clearField(16);

  @$pb.TagNumber(17)
  $fixnum.Int64 get closedMs => $_getI64(16);
  @$pb.TagNumber(17)
  set closedMs($fixnum.Int64 value) => $_setInt64(16, value);
  @$pb.TagNumber(17)
  $core.bool hasClosedMs() => $_has(16);
  @$pb.TagNumber(17)
  void clearClosedMs() => $_clearField(17);
}

class CloseConnectionsRequest extends $pb.GeneratedMessage {
  factory CloseConnectionsRequest({
    $core.Iterable<$core.String>? ids,
  }) {
    final result = CloseConnectionsRequest._();
    if (ids != null) result.ids.addAll(ids);
    return result;
  }

  CloseConnectionsRequest._();

  factory CloseConnectionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseConnectionsRequest()..mergeFromBuffer(data, registry);
  factory CloseConnectionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseConnectionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseConnectionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CloseConnectionsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseConnectionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseConnectionsRequest copyWith(
          void Function(CloseConnectionsRequest) updates) =>
      super.copyWith((message) => updates(message as CloseConnectionsRequest))
          as CloseConnectionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CloseConnectionsRequest() / CloseConnectionsRequest.new instead')
  static CloseConnectionsRequest create() => CloseConnectionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CloseConnectionsRequest._();
  @$core.override
  CloseConnectionsRequest createEmptyInstance() => CloseConnectionsRequest._();
  @$core.pragma('dart2js:noInline')
  static CloseConnectionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseConnectionsRequest>(
          CloseConnectionsRequest.$_createMessage);
  static CloseConnectionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);
}

class CloseConnectionsResponse extends $pb.GeneratedMessage {
  factory CloseConnectionsResponse() => CloseConnectionsResponse._();

  CloseConnectionsResponse._();

  factory CloseConnectionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseConnectionsResponse()..mergeFromBuffer(data, registry);
  factory CloseConnectionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseConnectionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseConnectionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CloseConnectionsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseConnectionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseConnectionsResponse copyWith(
          void Function(CloseConnectionsResponse) updates) =>
      super.copyWith((message) => updates(message as CloseConnectionsResponse))
          as CloseConnectionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CloseConnectionsResponse() / CloseConnectionsResponse.new instead')
  static CloseConnectionsResponse create() => CloseConnectionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => CloseConnectionsResponse._();
  @$core.override
  CloseConnectionsResponse createEmptyInstance() =>
      CloseConnectionsResponse._();
  @$core.pragma('dart2js:noInline')
  static CloseConnectionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseConnectionsResponse>(
          CloseConnectionsResponse.$_createMessage);
  static CloseConnectionsResponse? _defaultInstance;
}

class ExitIpRequest extends $pb.GeneratedMessage {
  factory ExitIpRequest() => ExitIpRequest._();

  ExitIpRequest._();

  factory ExitIpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitIpRequest()..mergeFromBuffer(data, registry);
  factory ExitIpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitIpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExitIpRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ExitIpRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitIpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitIpRequest copyWith(void Function(ExitIpRequest) updates) =>
      super.copyWith((message) => updates(message as ExitIpRequest))
          as ExitIpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExitIpRequest() / ExitIpRequest.new instead')
  static ExitIpRequest create() => ExitIpRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExitIpRequest._();
  @$core.override
  ExitIpRequest createEmptyInstance() => ExitIpRequest._();
  @$core.pragma('dart2js:noInline')
  static ExitIpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExitIpRequest>(
          ExitIpRequest.$_createMessage);
  static ExitIpRequest? _defaultInstance;
}

class ExitIpResponse extends $pb.GeneratedMessage {
  factory ExitIpResponse({
    $core.String? ip,
    $core.String? country,
    $core.String? provider,
    $core.int? asn,
  }) {
    final result = ExitIpResponse._();
    if (ip != null) result.ip = ip;
    if (country != null) result.country = country;
    if (provider != null) result.provider = provider;
    if (asn != null) result.asn = asn;
    return result;
  }

  ExitIpResponse._();

  factory ExitIpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitIpResponse()..mergeFromBuffer(data, registry);
  factory ExitIpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExitIpResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExitIpResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ExitIpResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ip')
    ..aOS(2, _omitFieldNames ? '' : 'country')
    ..aOS(3, _omitFieldNames ? '' : 'provider')
    ..aI(4, _omitFieldNames ? '' : 'asn', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitIpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExitIpResponse copyWith(void Function(ExitIpResponse) updates) =>
      super.copyWith((message) => updates(message as ExitIpResponse))
          as ExitIpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExitIpResponse() / ExitIpResponse.new instead')
  static ExitIpResponse create() => ExitIpResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExitIpResponse._();
  @$core.override
  ExitIpResponse createEmptyInstance() => ExitIpResponse._();
  @$core.pragma('dart2js:noInline')
  static ExitIpResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExitIpResponse>(
          ExitIpResponse.$_createMessage);
  static ExitIpResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ip => $_getSZ(0);
  @$pb.TagNumber(1)
  set ip($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIp() => $_has(0);
  @$pb.TagNumber(1)
  void clearIp() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get country => $_getSZ(1);
  @$pb.TagNumber(2)
  set country($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCountry() => $_has(1);
  @$pb.TagNumber(2)
  void clearCountry() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get provider => $_getSZ(2);
  @$pb.TagNumber(3)
  set provider($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProvider() => $_has(2);
  @$pb.TagNumber(3)
  void clearProvider() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get asn => $_getIZ(3);
  @$pb.TagNumber(4)
  set asn($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAsn() => $_has(3);
  @$pb.TagNumber(4)
  void clearAsn() => $_clearField(4);
}

class DirectIpRequest extends $pb.GeneratedMessage {
  factory DirectIpRequest() => DirectIpRequest._();

  DirectIpRequest._();

  factory DirectIpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectIpRequest()..mergeFromBuffer(data, registry);
  factory DirectIpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectIpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirectIpRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: DirectIpRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectIpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectIpRequest copyWith(void Function(DirectIpRequest) updates) =>
      super.copyWith((message) => updates(message as DirectIpRequest))
          as DirectIpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DirectIpRequest() / DirectIpRequest.new instead')
  static DirectIpRequest create() => DirectIpRequest._();
  static $pb.GeneratedMessage $_createMessage() => DirectIpRequest._();
  @$core.override
  DirectIpRequest createEmptyInstance() => DirectIpRequest._();
  @$core.pragma('dart2js:noInline')
  static DirectIpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DirectIpRequest>(
          DirectIpRequest.$_createMessage);
  static DirectIpRequest? _defaultInstance;
}

class SpeedTestRequest extends $pb.GeneratedMessage {
  factory SpeedTestRequest() => SpeedTestRequest._();

  SpeedTestRequest._();

  factory SpeedTestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedTestRequest()..mergeFromBuffer(data, registry);
  factory SpeedTestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedTestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SpeedTestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: SpeedTestRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedTestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedTestRequest copyWith(void Function(SpeedTestRequest) updates) =>
      super.copyWith((message) => updates(message as SpeedTestRequest))
          as SpeedTestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SpeedTestRequest() / SpeedTestRequest.new instead')
  static SpeedTestRequest create() => SpeedTestRequest._();
  static $pb.GeneratedMessage $_createMessage() => SpeedTestRequest._();
  @$core.override
  SpeedTestRequest createEmptyInstance() => SpeedTestRequest._();
  @$core.pragma('dart2js:noInline')
  static SpeedTestRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SpeedTestRequest>(
          SpeedTestRequest.$_createMessage);
  static SpeedTestRequest? _defaultInstance;
}

class SpeedTestEvent extends $pb.GeneratedMessage {
  factory SpeedTestEvent({
    $core.String? phase,
    $core.double? progress,
    $core.double? pingMs,
    $core.double? jitterMs,
    $core.double? down,
    $core.double? up,
    $fixnum.Int64? used,
    $core.String? place,
    $core.String? tunnel,
    $core.bool? direct,
    $core.double? lossPercent,
    $core.String? provider,
    $core.double? downPingMs,
    $core.double? upPingMs,
  }) {
    final result = SpeedTestEvent._();
    if (phase != null) result.phase = phase;
    if (progress != null) result.progress = progress;
    if (pingMs != null) result.pingMs = pingMs;
    if (jitterMs != null) result.jitterMs = jitterMs;
    if (down != null) result.down = down;
    if (up != null) result.up = up;
    if (used != null) result.used = used;
    if (place != null) result.place = place;
    if (tunnel != null) result.tunnel = tunnel;
    if (direct != null) result.direct = direct;
    if (lossPercent != null) result.lossPercent = lossPercent;
    if (provider != null) result.provider = provider;
    if (downPingMs != null) result.downPingMs = downPingMs;
    if (upPingMs != null) result.upPingMs = upPingMs;
    return result;
  }

  SpeedTestEvent._();

  factory SpeedTestEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedTestEvent()..mergeFromBuffer(data, registry);
  factory SpeedTestEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SpeedTestEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SpeedTestEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: SpeedTestEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'phase')
    ..aD(2, _omitFieldNames ? '' : 'progress')
    ..aD(3, _omitFieldNames ? '' : 'pingMs')
    ..aD(4, _omitFieldNames ? '' : 'jitterMs')
    ..aD(5, _omitFieldNames ? '' : 'down')
    ..aD(6, _omitFieldNames ? '' : 'up')
    ..aInt64(7, _omitFieldNames ? '' : 'used')
    ..aOS(8, _omitFieldNames ? '' : 'place')
    ..aOS(9, _omitFieldNames ? '' : 'tunnel')
    ..aOB(10, _omitFieldNames ? '' : 'direct')
    ..aD(11, _omitFieldNames ? '' : 'lossPercent')
    ..aOS(12, _omitFieldNames ? '' : 'provider')
    ..aD(13, _omitFieldNames ? '' : 'downPingMs')
    ..aD(14, _omitFieldNames ? '' : 'upPingMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedTestEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SpeedTestEvent copyWith(void Function(SpeedTestEvent) updates) =>
      super.copyWith((message) => updates(message as SpeedTestEvent))
          as SpeedTestEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SpeedTestEvent() / SpeedTestEvent.new instead')
  static SpeedTestEvent create() => SpeedTestEvent._();
  static $pb.GeneratedMessage $_createMessage() => SpeedTestEvent._();
  @$core.override
  SpeedTestEvent createEmptyInstance() => SpeedTestEvent._();
  @$core.pragma('dart2js:noInline')
  static SpeedTestEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SpeedTestEvent>(
          SpeedTestEvent.$_createMessage);
  static SpeedTestEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get phase => $_getSZ(0);
  @$pb.TagNumber(1)
  set phase($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPhase() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhase() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get progress => $_getN(1);
  @$pb.TagNumber(2)
  set progress($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearProgress() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get pingMs => $_getN(2);
  @$pb.TagNumber(3)
  set pingMs($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPingMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearPingMs() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get jitterMs => $_getN(3);
  @$pb.TagNumber(4)
  set jitterMs($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasJitterMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearJitterMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get down => $_getN(4);
  @$pb.TagNumber(5)
  set down($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDown() => $_has(4);
  @$pb.TagNumber(5)
  void clearDown() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get up => $_getN(5);
  @$pb.TagNumber(6)
  set up($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUp() => $_has(5);
  @$pb.TagNumber(6)
  void clearUp() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get used => $_getI64(6);
  @$pb.TagNumber(7)
  set used($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUsed() => $_has(6);
  @$pb.TagNumber(7)
  void clearUsed() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get place => $_getSZ(7);
  @$pb.TagNumber(8)
  set place($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPlace() => $_has(7);
  @$pb.TagNumber(8)
  void clearPlace() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get tunnel => $_getSZ(8);
  @$pb.TagNumber(9)
  set tunnel($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTunnel() => $_has(8);
  @$pb.TagNumber(9)
  void clearTunnel() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get direct => $_getBF(9);
  @$pb.TagNumber(10)
  set direct($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDirect() => $_has(9);
  @$pb.TagNumber(10)
  void clearDirect() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.double get lossPercent => $_getN(10);
  @$pb.TagNumber(11)
  set lossPercent($core.double value) => $_setDouble(10, value);
  @$pb.TagNumber(11)
  $core.bool hasLossPercent() => $_has(10);
  @$pb.TagNumber(11)
  void clearLossPercent() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get provider => $_getSZ(11);
  @$pb.TagNumber(12)
  set provider($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasProvider() => $_has(11);
  @$pb.TagNumber(12)
  void clearProvider() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.double get downPingMs => $_getN(12);
  @$pb.TagNumber(13)
  set downPingMs($core.double value) => $_setDouble(12, value);
  @$pb.TagNumber(13)
  $core.bool hasDownPingMs() => $_has(12);
  @$pb.TagNumber(13)
  void clearDownPingMs() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.double get upPingMs => $_getN(13);
  @$pb.TagNumber(14)
  set upPingMs($core.double value) => $_setDouble(13, value);
  @$pb.TagNumber(14)
  $core.bool hasUpPingMs() => $_has(13);
  @$pb.TagNumber(14)
  void clearUpPingMs() => $_clearField(14);
}

class RestartRequest extends $pb.GeneratedMessage {
  factory RestartRequest() => RestartRequest._();

  RestartRequest._();

  factory RestartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartRequest()..mergeFromBuffer(data, registry);
  factory RestartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestartRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RestartRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartRequest copyWith(void Function(RestartRequest) updates) =>
      super.copyWith((message) => updates(message as RestartRequest))
          as RestartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestartRequest() / RestartRequest.new instead')
  static RestartRequest create() => RestartRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestartRequest._();
  @$core.override
  RestartRequest createEmptyInstance() => RestartRequest._();
  @$core.pragma('dart2js:noInline')
  static RestartRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RestartRequest>(
          RestartRequest.$_createMessage);
  static RestartRequest? _defaultInstance;
}

class RestartResponse extends $pb.GeneratedMessage {
  factory RestartResponse() => RestartResponse._();

  RestartResponse._();

  factory RestartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartResponse()..mergeFromBuffer(data, registry);
  factory RestartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestartResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RestartResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartResponse copyWith(void Function(RestartResponse) updates) =>
      super.copyWith((message) => updates(message as RestartResponse))
          as RestartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestartResponse() / RestartResponse.new instead')
  static RestartResponse create() => RestartResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestartResponse._();
  @$core.override
  RestartResponse createEmptyInstance() => RestartResponse._();
  @$core.pragma('dart2js:noInline')
  static RestartResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RestartResponse>(
          RestartResponse.$_createMessage);
  static RestartResponse? _defaultInstance;
}

class Usage extends $pb.GeneratedMessage {
  factory Usage({
    $fixnum.Int64? upload,
    $fixnum.Int64? download,
    $fixnum.Int64? total,
    $fixnum.Int64? expire,
  }) {
    final result = Usage._();
    if (upload != null) result.upload = upload;
    if (download != null) result.download = download;
    if (total != null) result.total = total;
    if (expire != null) result.expire = expire;
    return result;
  }

  Usage._();

  factory Usage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Usage()..mergeFromBuffer(data, registry);
  factory Usage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Usage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Usage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Usage.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'upload')
    ..aInt64(2, _omitFieldNames ? '' : 'download')
    ..aInt64(3, _omitFieldNames ? '' : 'total')
    ..aInt64(4, _omitFieldNames ? '' : 'expire')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Usage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Usage copyWith(void Function(Usage) updates) =>
      super.copyWith((message) => updates(message as Usage)) as Usage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Usage() / Usage.new instead')
  static Usage create() => Usage._();
  static $pb.GeneratedMessage $_createMessage() => Usage._();
  @$core.override
  Usage createEmptyInstance() => Usage._();
  @$core.pragma('dart2js:noInline')
  static Usage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Usage>(Usage.$_createMessage);
  static Usage? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get upload => $_getI64(0);
  @$pb.TagNumber(1)
  set upload($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUpload() => $_has(0);
  @$pb.TagNumber(1)
  void clearUpload() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get download => $_getI64(1);
  @$pb.TagNumber(2)
  set download($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDownload() => $_has(1);
  @$pb.TagNumber(2)
  void clearDownload() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get total => $_getI64(2);
  @$pb.TagNumber(3)
  set total($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get expire => $_getI64(3);
  @$pb.TagNumber(4)
  set expire($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpire() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpire() => $_clearField(4);
}

class CheckProfileRequest extends $pb.GeneratedMessage {
  factory CheckProfileRequest({
    $core.String? text,
  }) {
    final result = CheckProfileRequest._();
    if (text != null) result.text = text;
    return result;
  }

  CheckProfileRequest._();

  factory CheckProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckProfileRequest()..mergeFromBuffer(data, registry);
  factory CheckProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckProfileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckProfileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckProfileRequest copyWith(void Function(CheckProfileRequest) updates) =>
      super.copyWith((message) => updates(message as CheckProfileRequest))
          as CheckProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CheckProfileRequest() / CheckProfileRequest.new instead')
  static CheckProfileRequest create() => CheckProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckProfileRequest._();
  @$core.override
  CheckProfileRequest createEmptyInstance() => CheckProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckProfileRequest>(
          CheckProfileRequest.$_createMessage);
  static CheckProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);
}

class TunnelCheck extends $pb.GeneratedMessage {
  factory TunnelCheck({
    $core.Iterable<$core.String>? remotes,
    $core.bool? needsAuth,
    $core.bool? keyEncrypted,
    $core.Iterable<$core.String>? scripts,
    $core.int? scriptSecurity,
    $core.String? refused,
  }) {
    final result = TunnelCheck._();
    if (remotes != null) result.remotes.addAll(remotes);
    if (needsAuth != null) result.needsAuth = needsAuth;
    if (keyEncrypted != null) result.keyEncrypted = keyEncrypted;
    if (scripts != null) result.scripts.addAll(scripts);
    if (scriptSecurity != null) result.scriptSecurity = scriptSecurity;
    if (refused != null) result.refused = refused;
    return result;
  }

  TunnelCheck._();

  factory TunnelCheck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelCheck()..mergeFromBuffer(data, registry);
  factory TunnelCheck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TunnelCheck()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TunnelCheck',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TunnelCheck.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'remotes')
    ..aOB(2, _omitFieldNames ? '' : 'needsAuth')
    ..aOB(3, _omitFieldNames ? '' : 'keyEncrypted')
    ..pPS(4, _omitFieldNames ? '' : 'scripts')
    ..aI(5, _omitFieldNames ? '' : 'scriptSecurity')
    ..aOS(6, _omitFieldNames ? '' : 'refused')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelCheck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TunnelCheck copyWith(void Function(TunnelCheck) updates) =>
      super.copyWith((message) => updates(message as TunnelCheck))
          as TunnelCheck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TunnelCheck() / TunnelCheck.new instead')
  static TunnelCheck create() => TunnelCheck._();
  static $pb.GeneratedMessage $_createMessage() => TunnelCheck._();
  @$core.override
  TunnelCheck createEmptyInstance() => TunnelCheck._();
  @$core.pragma('dart2js:noInline')
  static TunnelCheck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TunnelCheck>(
          TunnelCheck.$_createMessage);
  static TunnelCheck? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get remotes => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get needsAuth => $_getBF(1);
  @$pb.TagNumber(2)
  set needsAuth($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNeedsAuth() => $_has(1);
  @$pb.TagNumber(2)
  void clearNeedsAuth() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get keyEncrypted => $_getBF(2);
  @$pb.TagNumber(3)
  set keyEncrypted($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKeyEncrypted() => $_has(2);
  @$pb.TagNumber(3)
  void clearKeyEncrypted() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get scripts => $_getList(3);

  @$pb.TagNumber(5)
  $core.int get scriptSecurity => $_getIZ(4);
  @$pb.TagNumber(5)
  set scriptSecurity($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasScriptSecurity() => $_has(4);
  @$pb.TagNumber(5)
  void clearScriptSecurity() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get refused => $_getSZ(5);
  @$pb.TagNumber(6)
  set refused($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRefused() => $_has(5);
  @$pb.TagNumber(6)
  void clearRefused() => $_clearField(6);
}

class ParseLinksRequest extends $pb.GeneratedMessage {
  factory ParseLinksRequest({
    $core.String? text,
    $core.List<$core.int>? data,
    $core.String? password,
  }) {
    final result = ParseLinksRequest._();
    if (text != null) result.text = text;
    if (data != null) result.data = data;
    if (password != null) result.password = password;
    return result;
  }

  ParseLinksRequest._();

  factory ParseLinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParseLinksRequest()..mergeFromBuffer(data, registry);
  factory ParseLinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParseLinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParseLinksRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ParseLinksRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParseLinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParseLinksRequest copyWith(void Function(ParseLinksRequest) updates) =>
      super.copyWith((message) => updates(message as ParseLinksRequest))
          as ParseLinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ParseLinksRequest() / ParseLinksRequest.new instead')
  static ParseLinksRequest create() => ParseLinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => ParseLinksRequest._();
  @$core.override
  ParseLinksRequest createEmptyInstance() => ParseLinksRequest._();
  @$core.pragma('dart2js:noInline')
  static ParseLinksRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ParseLinksRequest>(
          ParseLinksRequest.$_createMessage);
  static ParseLinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get data => $_getN(1);
  @$pb.TagNumber(2)
  set data($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasData() => $_has(1);
  @$pb.TagNumber(2)
  void clearData() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);
}

class Nodes extends $pb.GeneratedMessage {
  factory Nodes({
    $core.Iterable<Node>? nodes,
    $core.Iterable<Skipped>? skipped,
    $core.bool? needsPassword,
    $core.bool? signed,
  }) {
    final result = Nodes._();
    if (nodes != null) result.nodes.addAll(nodes);
    if (skipped != null) result.skipped.addAll(skipped);
    if (needsPassword != null) result.needsPassword = needsPassword;
    if (signed != null) result.signed = signed;
    return result;
  }

  Nodes._();

  factory Nodes.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Nodes()..mergeFromBuffer(data, registry);
  factory Nodes.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Nodes()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Nodes',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Nodes.$_createMessage)
    ..pPM<Node>(1, _omitFieldNames ? '' : 'nodes',
        subBuilder: Node.$_createMessage)
    ..pPM<Skipped>(2, _omitFieldNames ? '' : 'skipped',
        subBuilder: Skipped.$_createMessage)
    ..aOB(3, _omitFieldNames ? '' : 'needsPassword')
    ..aOB(4, _omitFieldNames ? '' : 'signed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Nodes clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Nodes copyWith(void Function(Nodes) updates) =>
      super.copyWith((message) => updates(message as Nodes)) as Nodes;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Nodes() / Nodes.new instead')
  static Nodes create() => Nodes._();
  static $pb.GeneratedMessage $_createMessage() => Nodes._();
  @$core.override
  Nodes createEmptyInstance() => Nodes._();
  @$core.pragma('dart2js:noInline')
  static Nodes getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Nodes>(Nodes.$_createMessage);
  static Nodes? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Node> get nodes => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<Skipped> get skipped => $_getList(1);

  @$pb.TagNumber(3)
  $core.bool get needsPassword => $_getBF(2);
  @$pb.TagNumber(3)
  set needsPassword($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNeedsPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearNeedsPassword() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get signed => $_getBF(3);
  @$pb.TagNumber(4)
  set signed($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSigned() => $_has(3);
  @$pb.TagNumber(4)
  void clearSigned() => $_clearField(4);
}

class Node extends $pb.GeneratedMessage {
  factory Node({
    $core.String? name,
    $core.String? protocol,
    $core.List<$core.int>? options,
    $core.String? server,
    $core.String? warning,
    $core.String? username,
    $core.String? password,
  }) {
    final result = Node._();
    if (name != null) result.name = name;
    if (protocol != null) result.protocol = protocol;
    if (options != null) result.options = options;
    if (server != null) result.server = server;
    if (warning != null) result.warning = warning;
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    return result;
  }

  Node._();

  factory Node.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Node()..mergeFromBuffer(data, registry);
  factory Node.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Node()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Node',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Node.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'protocol')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'options', $pb.PbFieldType.OY)
    ..aOS(4, _omitFieldNames ? '' : 'server')
    ..aOS(5, _omitFieldNames ? '' : 'warning')
    ..aOS(6, _omitFieldNames ? '' : 'username')
    ..aOS(7, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Node clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Node copyWith(void Function(Node) updates) =>
      super.copyWith((message) => updates(message as Node)) as Node;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Node() / Node.new instead')
  static Node create() => Node._();
  static $pb.GeneratedMessage $_createMessage() => Node._();
  @$core.override
  Node createEmptyInstance() => Node._();
  @$core.pragma('dart2js:noInline')
  static Node getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Node>(Node.$_createMessage);
  static Node? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get protocol => $_getSZ(1);
  @$pb.TagNumber(2)
  set protocol($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProtocol() => $_has(1);
  @$pb.TagNumber(2)
  void clearProtocol() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get options => $_getN(2);
  @$pb.TagNumber(3)
  set options($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOptions() => $_has(2);
  @$pb.TagNumber(3)
  void clearOptions() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get server => $_getSZ(3);
  @$pb.TagNumber(4)
  set server($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasServer() => $_has(3);
  @$pb.TagNumber(4)
  void clearServer() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get warning => $_getSZ(4);
  @$pb.TagNumber(5)
  set warning($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasWarning() => $_has(4);
  @$pb.TagNumber(5)
  void clearWarning() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get username => $_getSZ(5);
  @$pb.TagNumber(6)
  set username($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUsername() => $_has(5);
  @$pb.TagNumber(6)
  void clearUsername() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get password => $_getSZ(6);
  @$pb.TagNumber(7)
  set password($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPassword() => $_has(6);
  @$pb.TagNumber(7)
  void clearPassword() => $_clearField(7);
}

class Skipped extends $pb.GeneratedMessage {
  factory Skipped({
    $core.String? label,
    $core.String? reason,
  }) {
    final result = Skipped._();
    if (label != null) result.label = label;
    if (reason != null) result.reason = reason;
    return result;
  }

  Skipped._();

  factory Skipped.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Skipped()..mergeFromBuffer(data, registry);
  factory Skipped.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Skipped()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Skipped',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Skipped.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Skipped clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Skipped copyWith(void Function(Skipped) updates) =>
      super.copyWith((message) => updates(message as Skipped)) as Skipped;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Skipped() / Skipped.new instead')
  static Skipped create() => Skipped._();
  static $pb.GeneratedMessage $_createMessage() => Skipped._();
  @$core.override
  Skipped createEmptyInstance() => Skipped._();
  @$core.pragma('dart2js:noInline')
  static Skipped getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Skipped>(Skipped.$_createMessage);
  static Skipped? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class ParseEntriesRequest extends $pb.GeneratedMessage {
  factory ParseEntriesRequest({
    $core.String? text,
    $core.String? format,
    $core.bool? wantLines,
  }) {
    final result = ParseEntriesRequest._();
    if (text != null) result.text = text;
    if (format != null) result.format = format;
    if (wantLines != null) result.wantLines = wantLines;
    return result;
  }

  ParseEntriesRequest._();

  factory ParseEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParseEntriesRequest()..mergeFromBuffer(data, registry);
  factory ParseEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParseEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParseEntriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: ParseEntriesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aOS(2, _omitFieldNames ? '' : 'format')
    ..aOB(3, _omitFieldNames ? '' : 'wantLines')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParseEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParseEntriesRequest copyWith(void Function(ParseEntriesRequest) updates) =>
      super.copyWith((message) => updates(message as ParseEntriesRequest))
          as ParseEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ParseEntriesRequest() / ParseEntriesRequest.new instead')
  static ParseEntriesRequest create() => ParseEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ParseEntriesRequest._();
  @$core.override
  ParseEntriesRequest createEmptyInstance() => ParseEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ParseEntriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ParseEntriesRequest>(
          ParseEntriesRequest.$_createMessage);
  static ParseEntriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get format => $_getSZ(1);
  @$pb.TagNumber(2)
  set format($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFormat() => $_has(1);
  @$pb.TagNumber(2)
  void clearFormat() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get wantLines => $_getBF(2);
  @$pb.TagNumber(3)
  set wantLines($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWantLines() => $_has(2);
  @$pb.TagNumber(3)
  void clearWantLines() => $_clearField(3);
}

class Entries extends $pb.GeneratedMessage {
  factory Entries({
    $core.int? count,
    $core.int? skipped,
    $core.Iterable<$core.String>? lines,
  }) {
    final result = Entries._();
    if (count != null) result.count = count;
    if (skipped != null) result.skipped = skipped;
    if (lines != null) result.lines.addAll(lines);
    return result;
  }

  Entries._();

  factory Entries.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Entries()..mergeFromBuffer(data, registry);
  factory Entries.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Entries()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Entries',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Entries.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..aI(2, _omitFieldNames ? '' : 'skipped')
    ..pPS(3, _omitFieldNames ? '' : 'lines')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Entries clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Entries copyWith(void Function(Entries) updates) =>
      super.copyWith((message) => updates(message as Entries)) as Entries;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Entries() / Entries.new instead')
  static Entries create() => Entries._();
  static $pb.GeneratedMessage $_createMessage() => Entries._();
  @$core.override
  Entries createEmptyInstance() => Entries._();
  @$core.pragma('dart2js:noInline')
  static Entries getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Entries>(Entries.$_createMessage);
  static Entries? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get skipped => $_getIZ(1);
  @$pb.TagNumber(2)
  set skipped($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSkipped() => $_has(1);
  @$pb.TagNumber(2)
  void clearSkipped() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get lines => $_getList(2);
}

class CheckRulesRequest extends $pb.GeneratedMessage {
  factory CheckRulesRequest({
    RuleSpec? rules,
  }) {
    final result = CheckRulesRequest._();
    if (rules != null) result.rules = rules;
    return result;
  }

  CheckRulesRequest._();

  factory CheckRulesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRulesRequest()..mergeFromBuffer(data, registry);
  factory CheckRulesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRulesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckRulesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckRulesRequest.$_createMessage)
    ..aOM<RuleSpec>(1, _omitFieldNames ? '' : 'rules',
        subBuilder: RuleSpec.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRulesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRulesRequest copyWith(void Function(CheckRulesRequest) updates) =>
      super.copyWith((message) => updates(message as CheckRulesRequest))
          as CheckRulesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckRulesRequest() / CheckRulesRequest.new instead')
  static CheckRulesRequest create() => CheckRulesRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckRulesRequest._();
  @$core.override
  CheckRulesRequest createEmptyInstance() => CheckRulesRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckRulesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckRulesRequest>(
          CheckRulesRequest.$_createMessage);
  static CheckRulesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  RuleSpec get rules => $_getN(0);
  @$pb.TagNumber(1)
  set rules(RuleSpec value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRules() => $_has(0);
  @$pb.TagNumber(1)
  void clearRules() => $_clearField(1);
  @$pb.TagNumber(1)
  RuleSpec ensureRules() => $_ensure(0);
}

class CheckRulesResponse extends $pb.GeneratedMessage {
  factory CheckRulesResponse() => CheckRulesResponse._();

  CheckRulesResponse._();

  factory CheckRulesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRulesResponse()..mergeFromBuffer(data, registry);
  factory CheckRulesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRulesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckRulesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckRulesResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRulesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRulesResponse copyWith(void Function(CheckRulesResponse) updates) =>
      super.copyWith((message) => updates(message as CheckRulesResponse))
          as CheckRulesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckRulesResponse() / CheckRulesResponse.new instead')
  static CheckRulesResponse create() => CheckRulesResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckRulesResponse._();
  @$core.override
  CheckRulesResponse createEmptyInstance() => CheckRulesResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckRulesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckRulesResponse>(
          CheckRulesResponse.$_createMessage);
  static CheckRulesResponse? _defaultInstance;
}

class CheckRuleSetRequest extends $pb.GeneratedMessage {
  factory CheckRuleSetRequest({
    $core.List<$core.int>? data,
  }) {
    final result = CheckRuleSetRequest._();
    if (data != null) result.data = data;
    return result;
  }

  CheckRuleSetRequest._();

  factory CheckRuleSetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRuleSetRequest()..mergeFromBuffer(data, registry);
  factory CheckRuleSetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRuleSetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckRuleSetRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CheckRuleSetRequest.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRuleSetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRuleSetRequest copyWith(void Function(CheckRuleSetRequest) updates) =>
      super.copyWith((message) => updates(message as CheckRuleSetRequest))
          as CheckRuleSetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CheckRuleSetRequest() / CheckRuleSetRequest.new instead')
  static CheckRuleSetRequest create() => CheckRuleSetRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckRuleSetRequest._();
  @$core.override
  CheckRuleSetRequest createEmptyInstance() => CheckRuleSetRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckRuleSetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckRuleSetRequest>(
          CheckRuleSetRequest.$_createMessage);
  static CheckRuleSetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
}

class RuleSetInfo extends $pb.GeneratedMessage {
  factory RuleSetInfo({
    $core.List<$core.int>? data,
    $core.int? rules,
  }) {
    final result = RuleSetInfo._();
    if (data != null) result.data = data;
    if (rules != null) result.rules = rules;
    return result;
  }

  RuleSetInfo._();

  factory RuleSetInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuleSetInfo()..mergeFromBuffer(data, registry);
  factory RuleSetInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuleSetInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RuleSetInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: RuleSetInfo.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aI(2, _omitFieldNames ? '' : 'rules')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuleSetInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuleSetInfo copyWith(void Function(RuleSetInfo) updates) =>
      super.copyWith((message) => updates(message as RuleSetInfo))
          as RuleSetInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RuleSetInfo() / RuleSetInfo.new instead')
  static RuleSetInfo create() => RuleSetInfo._();
  static $pb.GeneratedMessage $_createMessage() => RuleSetInfo._();
  @$core.override
  RuleSetInfo createEmptyInstance() => RuleSetInfo._();
  @$core.pragma('dart2js:noInline')
  static RuleSetInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RuleSetInfo>(
          RuleSetInfo.$_createMessage);
  static RuleSetInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get rules => $_getIZ(1);
  @$pb.TagNumber(2)
  set rules($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRules() => $_has(1);
  @$pb.TagNumber(2)
  void clearRules() => $_clearField(2);
}

class CanonEntriesRequest extends $pb.GeneratedMessage {
  factory CanonEntriesRequest({
    $core.Iterable<$core.String>? lines,
  }) {
    final result = CanonEntriesRequest._();
    if (lines != null) result.lines.addAll(lines);
    return result;
  }

  CanonEntriesRequest._();

  factory CanonEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanonEntriesRequest()..mergeFromBuffer(data, registry);
  factory CanonEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanonEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanonEntriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CanonEntriesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'lines')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanonEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanonEntriesRequest copyWith(void Function(CanonEntriesRequest) updates) =>
      super.copyWith((message) => updates(message as CanonEntriesRequest))
          as CanonEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CanonEntriesRequest() / CanonEntriesRequest.new instead')
  static CanonEntriesRequest create() => CanonEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() => CanonEntriesRequest._();
  @$core.override
  CanonEntriesRequest createEmptyInstance() => CanonEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static CanonEntriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanonEntriesRequest>(
          CanonEntriesRequest.$_createMessage);
  static CanonEntriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get lines => $_getList(0);
}

class CanonEntriesResponse extends $pb.GeneratedMessage {
  factory CanonEntriesResponse({
    $core.Iterable<Canon>? canon,
  }) {
    final result = CanonEntriesResponse._();
    if (canon != null) result.canon.addAll(canon);
    return result;
  }

  CanonEntriesResponse._();

  factory CanonEntriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanonEntriesResponse()..mergeFromBuffer(data, registry);
  factory CanonEntriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanonEntriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanonEntriesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: CanonEntriesResponse.$_createMessage)
    ..pPM<Canon>(1, _omitFieldNames ? '' : 'canon',
        subBuilder: Canon.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanonEntriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanonEntriesResponse copyWith(void Function(CanonEntriesResponse) updates) =>
      super.copyWith((message) => updates(message as CanonEntriesResponse))
          as CanonEntriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CanonEntriesResponse() / CanonEntriesResponse.new instead')
  static CanonEntriesResponse create() => CanonEntriesResponse._();
  static $pb.GeneratedMessage $_createMessage() => CanonEntriesResponse._();
  @$core.override
  CanonEntriesResponse createEmptyInstance() => CanonEntriesResponse._();
  @$core.pragma('dart2js:noInline')
  static CanonEntriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanonEntriesResponse>(
          CanonEntriesResponse.$_createMessage);
  static CanonEntriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Canon> get canon => $_getList(0);
}

class Canon extends $pb.GeneratedMessage {
  factory Canon({
    $core.String? line,
    $core.String? entry,
    $core.String? error,
  }) {
    final result = Canon._();
    if (line != null) result.line = line;
    if (entry != null) result.entry = entry;
    if (error != null) result.error = error;
    return result;
  }

  Canon._();

  factory Canon.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Canon()..mergeFromBuffer(data, registry);
  factory Canon.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Canon()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Canon',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Canon.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'line')
    ..aOS(2, _omitFieldNames ? '' : 'entry')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Canon clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Canon copyWith(void Function(Canon) updates) =>
      super.copyWith((message) => updates(message as Canon)) as Canon;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Canon() / Canon.new instead')
  static Canon create() => Canon._();
  static $pb.GeneratedMessage $_createMessage() => Canon._();
  @$core.override
  Canon createEmptyInstance() => Canon._();
  @$core.pragma('dart2js:noInline')
  static Canon getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Canon>(Canon.$_createMessage);
  static Canon? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get line => $_getSZ(0);
  @$pb.TagNumber(1)
  set line($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLine() => $_has(0);
  @$pb.TagNumber(1)
  void clearLine() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get entry => $_getSZ(1);
  @$pb.TagNumber(2)
  set entry($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEntry() => $_has(1);
  @$pb.TagNumber(2)
  void clearEntry() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class WatchRequest extends $pb.GeneratedMessage {
  factory WatchRequest() => WatchRequest._();

  WatchRequest._();

  factory WatchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchRequest()..mergeFromBuffer(data, registry);
  factory WatchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WatchRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchRequest copyWith(void Function(WatchRequest) updates) =>
      super.copyWith((message) => updates(message as WatchRequest))
          as WatchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WatchRequest() / WatchRequest.new instead')
  static WatchRequest create() => WatchRequest._();
  static $pb.GeneratedMessage $_createMessage() => WatchRequest._();
  @$core.override
  WatchRequest createEmptyInstance() => WatchRequest._();
  @$core.pragma('dart2js:noInline')
  static WatchRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WatchRequest>(
          WatchRequest.$_createMessage);
  static WatchRequest? _defaultInstance;
}

enum WatchEvent_Event { status, speed, heartbeat, autoTest, notSet }

class WatchEvent extends $pb.GeneratedMessage {
  factory WatchEvent({
    StatusResponse? status,
    SpeedSample? speed,
    Heartbeat? heartbeat,
    AutoTest? autoTest,
  }) {
    final result = WatchEvent._();
    if (status != null) result.status = status;
    if (speed != null) result.speed = speed;
    if (heartbeat != null) result.heartbeat = heartbeat;
    if (autoTest != null) result.autoTest = autoTest;
    return result;
  }

  WatchEvent._();

  factory WatchEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchEvent()..mergeFromBuffer(data, registry);
  factory WatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, WatchEvent_Event> _WatchEvent_EventByTag = {
    1: WatchEvent_Event.status,
    2: WatchEvent_Event.speed,
    3: WatchEvent_Event.heartbeat,
    4: WatchEvent_Event.autoTest,
    0: WatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: WatchEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4])
    ..aOM<StatusResponse>(1, _omitFieldNames ? '' : 'status',
        subBuilder: StatusResponse.$_createMessage)
    ..aOM<SpeedSample>(2, _omitFieldNames ? '' : 'speed',
        subBuilder: SpeedSample.$_createMessage)
    ..aOM<Heartbeat>(3, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: Heartbeat.$_createMessage)
    ..aOM<AutoTest>(4, _omitFieldNames ? '' : 'autoTest',
        subBuilder: AutoTest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchEvent copyWith(void Function(WatchEvent) updates) =>
      super.copyWith((message) => updates(message as WatchEvent)) as WatchEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WatchEvent() / WatchEvent.new instead')
  static WatchEvent create() => WatchEvent._();
  static $pb.GeneratedMessage $_createMessage() => WatchEvent._();
  @$core.override
  WatchEvent createEmptyInstance() => WatchEvent._();
  @$core.pragma('dart2js:noInline')
  static WatchEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchEvent>(WatchEvent.$_createMessage);
  static WatchEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  WatchEvent_Event whichEvent() => _WatchEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  StatusResponse get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(StatusResponse value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  StatusResponse ensureStatus() => $_ensure(0);

  @$pb.TagNumber(2)
  SpeedSample get speed => $_getN(1);
  @$pb.TagNumber(2)
  set speed(SpeedSample value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSpeed() => $_has(1);
  @$pb.TagNumber(2)
  void clearSpeed() => $_clearField(2);
  @$pb.TagNumber(2)
  SpeedSample ensureSpeed() => $_ensure(1);

  @$pb.TagNumber(3)
  Heartbeat get heartbeat => $_getN(2);
  @$pb.TagNumber(3)
  set heartbeat(Heartbeat value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartbeat() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartbeat() => $_clearField(3);
  @$pb.TagNumber(3)
  Heartbeat ensureHeartbeat() => $_ensure(2);

  @$pb.TagNumber(4)
  AutoTest get autoTest => $_getN(3);
  @$pb.TagNumber(4)
  set autoTest(AutoTest value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAutoTest() => $_has(3);
  @$pb.TagNumber(4)
  void clearAutoTest() => $_clearField(4);
  @$pb.TagNumber(4)
  AutoTest ensureAutoTest() => $_ensure(3);
}

class AutoTest extends $pb.GeneratedMessage {
  factory AutoTest({
    $core.String? id,
    TestResult? result,
    $fixnum.Int64? atMs,
  }) {
    final result$ = AutoTest._();
    if (id != null) result$.id = id;
    if (result != null) result$.result = result;
    if (atMs != null) result$.atMs = atMs;
    return result$;
  }

  AutoTest._();

  factory AutoTest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoTest()..mergeFromBuffer(data, registry);
  factory AutoTest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AutoTest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AutoTest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: AutoTest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOM<TestResult>(2, _omitFieldNames ? '' : 'result',
        subBuilder: TestResult.$_createMessage)
    ..aInt64(3, _omitFieldNames ? '' : 'atMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoTest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AutoTest copyWith(void Function(AutoTest) updates) =>
      super.copyWith((message) => updates(message as AutoTest)) as AutoTest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AutoTest() / AutoTest.new instead')
  static AutoTest create() => AutoTest._();
  static $pb.GeneratedMessage $_createMessage() => AutoTest._();
  @$core.override
  AutoTest createEmptyInstance() => AutoTest._();
  @$core.pragma('dart2js:noInline')
  static AutoTest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AutoTest>(AutoTest.$_createMessage);
  static AutoTest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  TestResult get result => $_getN(1);
  @$pb.TagNumber(2)
  set result(TestResult value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasResult() => $_has(1);
  @$pb.TagNumber(2)
  void clearResult() => $_clearField(2);
  @$pb.TagNumber(2)
  TestResult ensureResult() => $_ensure(1);

  @$pb.TagNumber(3)
  $fixnum.Int64 get atMs => $_getI64(2);
  @$pb.TagNumber(3)
  set atMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAtMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearAtMs() => $_clearField(3);
}

class Heartbeat extends $pb.GeneratedMessage {
  factory Heartbeat() => Heartbeat._();

  Heartbeat._();

  factory Heartbeat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heartbeat()..mergeFromBuffer(data, registry);
  factory Heartbeat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heartbeat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Heartbeat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: Heartbeat.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heartbeat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heartbeat copyWith(void Function(Heartbeat) updates) =>
      super.copyWith((message) => updates(message as Heartbeat)) as Heartbeat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Heartbeat() / Heartbeat.new instead')
  static Heartbeat create() => Heartbeat._();
  static $pb.GeneratedMessage $_createMessage() => Heartbeat._();
  @$core.override
  Heartbeat createEmptyInstance() => Heartbeat._();
  @$core.pragma('dart2js:noInline')
  static Heartbeat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Heartbeat>(Heartbeat.$_createMessage);
  static Heartbeat? _defaultInstance;
}

/// The same fields as TestRequest.
class TestStreamRequest extends $pb.GeneratedMessage {
  factory TestStreamRequest({
    $core.Iterable<$core.String>? ids,
    $core.String? method,
    $core.String? url,
    $core.int? timeoutMs,
  }) {
    final result = TestStreamRequest._();
    if (ids != null) result.ids.addAll(ids);
    if (method != null) result.method = method;
    if (url != null) result.url = url;
    if (timeoutMs != null) result.timeoutMs = timeoutMs;
    return result;
  }

  TestStreamRequest._();

  factory TestStreamRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestStreamRequest()..mergeFromBuffer(data, registry);
  factory TestStreamRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestStreamRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestStreamRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestStreamRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..aOS(2, _omitFieldNames ? '' : 'method')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aI(4, _omitFieldNames ? '' : 'timeoutMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestStreamRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestStreamRequest copyWith(void Function(TestStreamRequest) updates) =>
      super.copyWith((message) => updates(message as TestStreamRequest))
          as TestStreamRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestStreamRequest() / TestStreamRequest.new instead')
  static TestStreamRequest create() => TestStreamRequest._();
  static $pb.GeneratedMessage $_createMessage() => TestStreamRequest._();
  @$core.override
  TestStreamRequest createEmptyInstance() => TestStreamRequest._();
  @$core.pragma('dart2js:noInline')
  static TestStreamRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestStreamRequest>(
          TestStreamRequest.$_createMessage);
  static TestStreamRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get method => $_getSZ(1);
  @$pb.TagNumber(2)
  set method($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMethod() => $_has(1);
  @$pb.TagNumber(2)
  void clearMethod() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get timeoutMs => $_getIZ(3);
  @$pb.TagNumber(4)
  set timeoutMs($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTimeoutMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearTimeoutMs() => $_clearField(4);
}

class TestEvent extends $pb.GeneratedMessage {
  factory TestEvent({
    $core.String? id,
    TestResult? result,
  }) {
    final result$ = TestEvent._();
    if (id != null) result$.id = id;
    if (result != null) result$.result = result;
    return result$;
  }

  TestEvent._();

  factory TestEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestEvent()..mergeFromBuffer(data, registry);
  factory TestEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'splitroute.v1'),
      createEmptyInstance: TestEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOM<TestResult>(2, _omitFieldNames ? '' : 'result',
        subBuilder: TestResult.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestEvent copyWith(void Function(TestEvent) updates) =>
      super.copyWith((message) => updates(message as TestEvent)) as TestEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestEvent() / TestEvent.new instead')
  static TestEvent create() => TestEvent._();
  static $pb.GeneratedMessage $_createMessage() => TestEvent._();
  @$core.override
  TestEvent createEmptyInstance() => TestEvent._();
  @$core.pragma('dart2js:noInline')
  static TestEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestEvent>(TestEvent.$_createMessage);
  static TestEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  TestResult get result => $_getN(1);
  @$pb.TagNumber(2)
  set result(TestResult value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasResult() => $_has(1);
  @$pb.TagNumber(2)
  void clearResult() => $_clearField(2);
  @$pb.TagNumber(2)
  TestResult ensureResult() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');

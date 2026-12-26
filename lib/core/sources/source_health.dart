/// Health status of a single site source after a one-tap probe.
///
/// The probe runs a real search against the site and, when a result comes
/// back, fetches that item's detail page. A site whose search works but
/// whose detail interface returns nothing (the classic "接口没有返回影片
/// 详情" failure) is reported as [SiteHealthStatus.detailBroken] so it can
/// be filtered out together with fully unreachable sites.
enum SiteHealthStatus {
  /// Search returned results and the detail page has playable sources.
  ok,

  /// Search request failed (network error, HTTP error or timeout).
  unreachable,

  /// Search worked but the detail interface returned nothing playable.
  detailBroken,

  /// Search worked but returned no results for the probe keywords.
  /// Not treated as dead: the site may simply not carry those titles.
  empty,
}

class SiteHealthResult {
  const SiteHealthResult({
    required this.siteKey,
    required this.status,
    required this.elapsedMs,
    this.detail = '',
    this.resultCount = 0,
    this.checkedAt,
  });

  final String siteKey;
  final SiteHealthStatus status;

  /// Total probe wall time (search + detail) in milliseconds.
  final int elapsedMs;

  /// Human readable reason, e.g. the error text or `详情无播放源`.
  final String detail;

  /// Number of search results returned by the probe keyword.
  final int resultCount;

  final DateTime? checkedAt;

  /// True when the site is confirmed broken and safe to bulk
  /// disable/remove. [SiteHealthStatus.empty] is deliberately excluded.
  bool get isDead =>
      status == SiteHealthStatus.unreachable ||
      status == SiteHealthStatus.detailBroken;

  String get label => switch (status) {
        SiteHealthStatus.ok => '正常',
        SiteHealthStatus.unreachable => '挂了',
        SiteHealthStatus.detailBroken => '详情挂了',
        SiteHealthStatus.empty => '无结果',
      };

  String get elapsedLabel =>
      elapsedMs >= 1000 ? '${(elapsedMs / 1000).toStringAsFixed(1)}s' : '${elapsedMs}ms';
}

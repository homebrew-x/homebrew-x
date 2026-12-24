require 'download_strategy'
require 'json'
require 'uri'

# Tencent serves QQ's downloads from a CDN bucket that rejects unsigned
# requests. The download page asks this tRPC endpoint for a `sign` and `t`
# query, which is computed server-side and expires ten minutes after `t`, so it
# has to be fetched right before downloading rather than being part of the cask
# `url`.
class QQUrlSignDownloadStrategy < CurlDownloadStrategy
  SIGN_URL =
    'https://im.qq.com/http2rpc/gotrpc/noauth/trpc.qqntv2.urlsign.UrlSign/GetSign'

  OIDB_HEADER = { uint32_command: '0x9b8e', uint32_service_type: 1 }.to_json

  private def _fetch(url:, resolved_url:, timeout: nil)
    deadline = Time.now + timeout if timeout

    signed_url = _signed_url(url, timeout: timeout)

    signed_uri =
      begin
        URI(signed_url)
      rescue URI::Error
        nil
      end
    unless signed_uri.is_a?(URI::HTTPS)
      details = "unusable signed URL: #{signed_url[0, 200]}"
      raise CurlDownloadStrategyError.new(url, details)
    end

    remaining = deadline - Time.now if deadline
    if remaining&.negative?
      raise Timeout::Error, "Signing #{url} used up the download timeout"
    end

    ensure_no_insecure_redirect!(url:, resolved_url: signed_url)
    # curl does not retry a connection reset without `--retry-all-errors`.
    curl_download '--retry-all-errors',
                  signed_url,
                  to: temporary_path,
                  try_partial: @try_partial,
                  timeout: remaining
  end

  private def _signed_url(url, timeout: nil)
    ohai "Fetching signed URL for #{url}"

    # Curl, rather than `Net::HTTP`, so that the request honours the proxy,
    # certificate and retry settings Homebrew applies to downloads, including an
    # `all_proxy` SOCKS proxy that `Net::HTTP` ignores.
    sign_args = [
      *curl_fail_with_body_args,
      '--silent',
      '--show-error',
      '--get',
      '--data-urlencode',
      "url=#{url}",
      '--header',
      "x-oidb: #{OIDB_HEADER}",
    ]
    result = curl_output(*sign_args, SIGN_URL, timeout: timeout)

    body = result.stdout.to_s[0, 200]

    unless result.success?
      stderr = result.stderr.to_s[0, 200]
      details = "signing request failed: #{stderr}"
      details += " (#{body})" unless body.empty?
      raise CurlDownloadStrategyError.new(url, details)
    end

    signed_url = _parse_signed_url(result.stdout)
    return signed_url if signed_url

    raise CurlDownloadStrategyError.new(
            url,
            "unexpected signing response: #{body}",
          )
  end

  private def _parse_signed_url(body)
    parsed = JSON.parse(body)
    return unless parsed.is_a?(Hash)

    data = parsed['data']
    return unless data.is_a?(Hash)

    signed_url = data['url']
    signed_url if signed_url.is_a?(String) && !signed_url.empty?
  rescue JSON::ParserError
    nil
  end
end

cask 'qq' do
  arch arm: 'arm64', intel: 'x86_64'

  version '7.0.6_261216_01,9.9.38,0c113845,3.2.36,261216,01,9.9.38,1f13231a'
  sha256 arm:
           '1096150b09fcbfb8866ac41fd918fb40f8023eb201d898287612fd78ca30a138',
         intel:
           '1096150b09fcbfb8866ac41fd918fb40f8023eb201d898287612fd78ca30a138',
         arm64_linux:
           '79a8ba0caea226d2cc44249551e8092c3ecde0dd8b1ce22d898c7d618d5089b4',
         x86_64_linux:
           'c7867a1c505f3e7f4466d5551c96825238972ab6c7fe6e75e7555df72f44626c'

  on_macos do
    url "https://qqdl.gtimg.cn/qqfile/QQNTV2/#{version.csv.second}/release/#{version.csv.third}/QQ_#{version.csv.first}.dmg",
        using: QQUrlSignDownloadStrategy

    auto_updates true

    app 'QQ.app'

    uninstall quit: 'com.tencent.qq'

    zap trash: [
          '~/Library/Application Scripts/com.tencent.qq',
          '~/Library/Application Scripts/FN2V63AD2J.com.tencent.localserver2',
          '~/Library/Application Scripts/FN2V63AD2J.com.tencent.ScreenCapture2',
          '~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.tencent.qq.sfl*',
          '~/Library/Caches/com.tencent.qq',
          '~/Library/Containers/com.tencent.qq',
          '~/Library/Containers/com.tencent.qq.share',
          '~/Library/Containers/FN2V63AD2J.com.tencent.localserver2',
          '~/Library/Containers/FN2V63AD2J.com.tencent.ScreenCapture2',
          '~/Library/Group Containers/FN2V63AD2J.com.tencent',
          '~/Library/Preferences/com.tencent.qq.plist',
          '~/Library/Saved Application State/com.tencent.qq.savedState',
          '~/Library/WebKit/com.tencent.qq',
        ]
  end

  on_linux do
    url "https://qqdl.gtimg.cn/qqfile/QQNTV2/#{version.csv[6]}/release/#{version.csv[7]}/QQ_#{version.csv.fourth}_#{version.csv.fifth}_#{arch}_#{version.csv[5]}.AppImage",
        using: QQUrlSignDownloadStrategy

    app_image "QQ_#{version.csv.fourth}_#{version.csv.fifth}_#{arch}_#{version.csv[5]}.AppImage",
              target: 'QQ.AppImage'

    zap trash: %w[~/.cache/QQ ~/.config/QQ]
  end

  livecheck do
    # The CDN URL serves a stale config on some networks.
    url 'https://im.qq.com/proxy/domain/cdn-go.cn/qq-web/im.qq.com_new/latest/rainbow/pcConfig.json'
    strategy :json do |json|
      macos =
        json
          .dig('macOS', 'downloadUrl')
          .to_s
          .match(
            %r{QQNTV2/(\d+(?:\.\d+)+)/release/(\h+)/QQ[._-]v?(\d+(?:[._]\d+)+)\.dmg}i,
          )
      linux_regex =
        %r{QQNTV2/(\d+(?:\.\d+)+)/release/(\h+)/QQ_(\d+(?:\.\d+)+)_(\d+)_(?:arm64|x86_64)_(\d+)\.AppImage}i
      linux_x64 =
        json.dig('Linux', 'x64DownloadUrl', 'appimage').to_s.match(linux_regex)
      linux_arm =
        json.dig('Linux', 'armDownloadUrl', 'appimage').to_s.match(linux_regex)
      next if macos.nil? || linux_x64.nil? || linux_arm.nil?
      # `version` carries one set of Linux fields for both architectures.
      next if linux_x64.captures != linux_arm.captures

      linux = linux_x64

      [
        macos[3],
        macos[1],
        macos[2],
        linux[3],
        linux[4],
        linux[5],
        linux[1],
        linux[2],
      ].join(',')
    end
  end

  name 'QQ'
  desc 'Instant messaging tool'
  homepage 'https://im.qq.com/index/#/macos'
end

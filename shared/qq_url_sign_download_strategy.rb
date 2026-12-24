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

    begin
      URI(signed_url)
    rescue URI::Error
      details = "unusable signed URL: #{signed_url[0, 200]}"
      raise CurlDownloadStrategyError.new(url, details)
    end

    remaining = deadline - Time.now if deadline
    if remaining&.negative?
      raise Timeout::Error, "Signing #{url} used up the download timeout"
    end

    ensure_no_insecure_redirect!(url:, resolved_url: signed_url)
    curl_download signed_url,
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

require 'download_strategy'
require 'json'
require 'net/http'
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

    remaining = deadline - Time.now if deadline
    if remaining&.negative?
      raise Timeout::Error, "Signing #{url} used up the download timeout"
    end

    curl_download signed_url,
                  to: temporary_path,
                  try_partial: @try_partial,
                  timeout: remaining
  end

  private def _signed_url(url, timeout: nil)
    response = _sign(url, timeout: timeout)

    signed_url = _parse_signed_url(response)
    return signed_url if signed_url

    details =
      "unexpected signing response #{response.code}: #{response.body.to_s[0, 200]}"
    raise CurlDownloadStrategyError.new(url, details)
  end

  private def _parse_signed_url(response)
    return unless response.is_a?(Net::HTTPSuccess)

    parsed = JSON.parse(response.body)
    return unless parsed.is_a?(Hash)

    data = parsed['data']
    return unless data.is_a?(Hash)

    signed_url = data['url']
    signed_url if signed_url.is_a?(String) && !signed_url.empty?
  rescue JSON::ParserError
    nil
  end

  private def _sign(url, timeout: nil)
    uri = URI(SIGN_URL)
    uri.query = URI.encode_www_form(url: url)

    request = Net::HTTP::Get.new(uri)
    request['x-oidb'] = OIDB_HEADER

    ohai "Fetching signed URL for #{url}"

    http_options = { use_ssl: true }
    http_options[:open_timeout] = timeout if timeout
    http_options[:read_timeout] = timeout if timeout

    Net::HTTP.start(uri.host, uri.port, **http_options) do |http|
      http.request(request)
    end
  end
end

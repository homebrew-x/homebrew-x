require 'download_strategy'
require 'json'
require 'net/http'
require 'uri'

# Tencent serves QQ's DMG from a CDN bucket that rejects unsigned requests.
# The download page asks this tRPC endpoint for a `sign` and `t` query, which is
# computed server-side and expires ten minutes after `t`, so it has to be
# fetched right before downloading rather than being part of the cask `url`.
class QQUrlSignDownloadStrategy < CurlDownloadStrategy
  SIGN_URL =
    'https://im.qq.com/http2rpc/gotrpc/noauth/trpc.qqntv2.urlsign.UrlSign/GetSign'

  OIDB_HEADER = { uint32_command: '0x9b8e', uint32_service_type: 1 }.to_json

  private def _fetch(url:, resolved_url:, timeout: nil)
    curl_download _signed_url(url),
                  to: temporary_path,
                  try_partial: true,
                  timeout: timeout
  end

  private def _signed_url(url)
    uri = URI(SIGN_URL)
    uri.query = URI.encode_www_form(url: url)

    request = Net::HTTP::Get.new(uri)
    request['x-oidb'] = OIDB_HEADER

    ohai "Fetching signed URL for #{url}"

    response =
      Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

    signed_url = JSON.parse(response.body).dig('data', 'url')

    raise CurlDownloadStrategyError, url if signed_url.nil?

    signed_url
  end
end

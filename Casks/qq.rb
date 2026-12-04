require_relative '../shared/qq_url_sign_download_strategy.rb'

# Both livechecks read `pcConfig.json` through the `im.qq.com` proxy because
# the CDN URL serves a stale config on some networks, whose download URL does
# not exist anymore.

cask 'qq' do
  arch arm: 'arm64', intel: 'x86_64'

  on_macos do
    version '7.0.5_261202_01,9.9.38,618e80d9'
    sha256 'd2ed08f2488d3f0c8841b71a0fb07a8e9e2de5d5644e94c9b880916c18e36b65'

    url "https://qqdl.gtimg.cn/qqfile/QQNTV2/#{version.csv.second}/release/#{version.csv.third}/QQ_#{version.csv.first}.dmg",
        using: QQUrlSignDownloadStrategy
    livecheck do
      url 'https://im.qq.com/proxy/domain/cdn-go.cn/qq-web/im.qq.com_new/latest/rainbow/pcConfig.json'
      regex(
        %r{QQNTV2/(\d+(?:\.\d+)+)/release/(\h+)/QQ[._-]v?(\d+(?:[._]\d+)+)\.dmg}i,
      )
      strategy :json do |json, regex|
        match = json.dig('macOS', 'downloadUrl')&.match(regex)
        next if match.blank?

        "#{match[3]},#{match[1]},#{match[2]}"
      end
    end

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
    version '3.2.36,261202,01,9.9.38,94678ac2'
    sha256 arm64_linux:
             '379561fe7c3b8c5355ca2bff445141f371acec1686d9ca96ee2a933099667394',
           x86_64_linux:
             '83a97e48c1807520ce200b2947b2961ce18f1fad72995e641e43bace49848de7'

    url "https://qqdl.gtimg.cn/qqfile/QQNTV2/#{version.csv.fourth}/release/#{version.csv.fifth}/QQ_#{version.csv.first}_#{version.csv.second}_#{arch}_#{version.csv.third}.AppImage",
        using: QQUrlSignDownloadStrategy
    livecheck do
      url 'https://im.qq.com/proxy/domain/cdn-go.cn/qq-web/im.qq.com_new/latest/rainbow/pcConfig.json'
      regex(
        %r{QQNTV2/(\d+(?:\.\d+)+)/release/(\h+)/QQ_(\d+(?:\.\d+)+)_(\d+)_x86_64_(\d+)\.AppImage}i,
      )
      strategy :json do |json, regex|
        match = json.dig('Linux', 'x64DownloadUrl', 'appimage')&.match(regex)
        next if match.blank?

        "#{match[3]},#{match[4]},#{match[5]},#{match[1]},#{match[2]}"
      end
    end

    app_image "QQ_#{version.csv.first}_#{version.csv.second}_#{arch}_#{version.csv.third}.AppImage",
              target: 'QQ.AppImage'

    zap trash: %w[~/.cache/QQ ~/.config/QQ]
  end

  name 'QQ'
  desc 'Instant messaging tool'
  homepage 'https://im.qq.com/index/#/macos'
end

cask 'ryujinx' do
  version '1.4.0'
  sha256 '93d324e89101a29c00b499e53798c6d0732e416e08aeaf76b5ca484497864e94'

  url "https://git.ryujinx.app/projects/Ryubing/releases/download/#{version}/ryujinx-#{version}-macos_universal.app.tar.gz"
  name 'Ryujinx'
  desc 'Experimental Nintendo Switch Emulator'
  homepage 'https://ryujinx.app'

  livecheck do
    url 'https://git.ryujinx.app/api/v1/repos/projects/Ryubing/releases?limit=1'
    strategy :json do |json|
      json.first&.dig('tag_name')
    end
  end

  app 'Ryujinx.app'

  zap trash: [
        '~/Library/Preferences/org.ryujinx.Ryujinx.plist',
        '~/Library/Saved Application State/org.ryujinx.Ryujinx.savedState',
      ]
end

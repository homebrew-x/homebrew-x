cask 'ryujinx' do
  arch arm: 'arm64', intel: 'x64'

  version '1.4.0'
  sha256 arm:
           '93d324e89101a29c00b499e53798c6d0732e416e08aeaf76b5ca484497864e94',
         intel:
           '93d324e89101a29c00b499e53798c6d0732e416e08aeaf76b5ca484497864e94',
         arm64_linux:
           '40db3270222e707d86cebf8e34a742633a56d43d835925be2c9490373ffd8628',
         x86_64_linux:
           '2f7ec35dc40308b16f5356264544ea1a763090ec19d707d951c1f9df30cd9218'

  on_macos do
    url "https://git.ryujinx.app/projects/Ryubing/releases/download/#{version}/ryujinx-#{version}-macos_universal.app.tar.gz"

    app 'Ryujinx.app'

    zap trash: [
          '~/Library/Preferences/org.ryujinx.Ryujinx.plist',
          '~/Library/Saved Application State/org.ryujinx.Ryujinx.savedState',
        ]
  end

  on_linux do
    url "https://git.ryujinx.app/projects/Ryubing/releases/download/#{version}/ryujinx-#{version}-#{arch}.AppImage"

    app_image "ryujinx-#{version}-#{arch}.AppImage", target: 'Ryujinx.AppImage'

    zap trash: %w[~/.cache/Ryujinx ~/.config/Ryujinx ~/.local/share/Ryujinx]
  end

  name 'Ryujinx'
  desc 'Experimental Nintendo Switch Emulator'
  homepage 'https://ryujinx.app'

  livecheck do
    url 'https://git.ryujinx.app/api/v1/repos/projects/Ryubing/releases?limit=1'
    strategy :json do |json|
      json.first&.dig('tag_name')
    end
  end
end

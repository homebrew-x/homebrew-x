cask 'ryujinx@canary' do
  arch arm: 'arm64', intel: 'x64'

  version '1.4.19'
  sha256 arm: '7807f04f90c9fe3bdddb6f3ea5f88ebd42cf42baf58a1756c28ddfc853394598',
         arm64_linux: 'e26826000dcc05275fa29e16432bb5942428cf0810046c376fe62d63e5aa409d',
         x86_64_linux: '2b9f422fa4cf6c4ab49bf72ede21df82fb80fa45d98165d824295638c7ae6793'

  on_macos do
    depends_on arch: :arm64

    url "https://git.ryujinx.app/Ryubing/Canary/releases/download/#{version}/ryujinx-canary-#{version}-macos_arm64.app.tar.gz"

    app 'Ryujinx.app'

    zap trash: [
          '~/Library/Preferences/org.ryujinx.Ryujinx.plist',
          '~/Library/Saved Application State/org.ryujinx.Ryujinx.savedState',
        ]
  end

  on_linux do
    url "https://git.ryujinx.app/Ryubing/Canary/releases/download/#{version}/ryujinx-canary-#{version}-#{arch}.AppImage"

    app_image "ryujinx-canary-#{version}-#{arch}.AppImage", target: 'Ryujinx.AppImage'

    zap trash: %w[~/.cache/Ryujinx ~/.config/Ryujinx ~/.local/share/Ryujinx]
  end

  name 'Ryujinx Canary'
  desc 'Experimental Nintendo Switch Emulator (Canary)'
  homepage 'https://ryujinx.app/'

  livecheck do
    url 'https://git.ryujinx.app/api/v1/repos/Ryubing/Canary/releases?limit=1'
    strategy :json do |json|
      json.first&.dig('tag_name')
    end
  end
end

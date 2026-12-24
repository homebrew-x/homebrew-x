cask 'ryujinx@canary' do
  arch arm: 'arm64', intel: 'x64'

  version '1.4.18'
  sha256 arm:
           'c2b010d6f681ec24f58bdca9434c8401751ca2f81b01e3f3165ebfd157de282f',
         arm64_linux:
           '646fa68a1d835bef49b6a90f49dc58adb5f29af58c5a2869e87322c32e18cffe',
         x86_64_linux:
           '7074cd98c7d83ed0d654baa1eb503170b4b2a0302c2da3bca66445cadd0ea80b'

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

    app_image "ryujinx-canary-#{version}-#{arch}.AppImage",
              target: 'Ryujinx.AppImage'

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

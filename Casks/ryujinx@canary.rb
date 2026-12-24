cask 'ryujinx@canary' do
  version '1.4.18'
  sha256 'c2b010d6f681ec24f58bdca9434c8401751ca2f81b01e3f3165ebfd157de282f'

  url "https://git.ryujinx.app/Ryubing/Canary/releases/download/#{version}/ryujinx-canary-#{version}-macos_arm64.app.tar.gz"
  name 'Ryujinx Canary'
  desc 'Experimental Nintendo Switch Emulator (Canary)'
  homepage 'https://ryujinx.app/'

  livecheck do
    url 'https://git.ryujinx.app/api/v1/repos/Ryubing/Canary/releases?limit=1'
    strategy :json do |json|
      json.first&.dig('tag_name')
    end
  end

  depends_on arch: :arm64
  depends_on :macos

  app 'Ryujinx.app'

  zap trash: [
        '~/Library/Preferences/org.ryujinx.Ryujinx.plist',
        '~/Library/Saved Application State/org.ryujinx.Ryujinx.savedState',
      ]
end

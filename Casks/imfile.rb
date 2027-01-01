cask 'imfile' do
  arch arm: '-arm64'

  version '2.3.8'
  sha256 arm: 'cfb3ebe1bf72f9be90d22b67e41a316c74104b9280c93e3852d519267d1d57d8',
         intel: 'fbe76c38b3da76c5d044208c69dfe5451c2a93205a460219f56e394b7243f82e'

  url "https://github.com/imfile-io/imfile-desktop/releases/download/v#{version}/imFile-#{version}#{arch}.dmg"
  name 'imFile'
  desc 'Open-source download manager'
  homepage 'https://imfile.org/'

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app 'imFile.app'

  zap trash: [
        '~/Library/Application Support/imFile',
        '~/Library/Caches/io.imFile',
        '~/Library/Logs/imFile',
        '~/Library/Preferences/io.imFile.plist',
        '~/Library/Saved Application State/io.imFile.savedState',
      ]
end

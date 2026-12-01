cask 'imfile' do
  arch arm: '-arm64'

  version '2.3.5'
  sha256 arm:
           'e74ab2f41b1cbbc313b73b2f6cfb0ccb0f565ed4d9c7a824c925ea9c7b6e1ed6',
         intel:
           'eb5c5bc4a20ffe90f3a51e8ba6f32307569f99dfd5d0b7244cf67b8f232fc20b'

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

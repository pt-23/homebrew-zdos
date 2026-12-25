# Homebrew cask for zDOS, in the tap repo github.com/pt-23/homebrew-zdos:
#
#   brew tap pt-23/zdos && brew trust pt-23/zdos
#   brew install --cask pt-23/zdos/zdos
#
# The zips come from pt-23/zdos-releases (public) because the source repo
# is private. After each release, bump version and both sha256 values
# (dist/SHA256SUMS.txt from `npm run dist`).
cask "zdos" do
  arch arm: "arm64", intel: "x64"

  version "0.0.5"
  sha256 arm:   "035a47ff5702c5b8ffb861c03aa4ea9060cb863b3f58e9f16c1101eaae902333",
         intel: "e58c53aec702cdee0738b3ff51d37310d39e119162d9cd03fe484703ec7da69f"

  url "https://github.com/pt-23/zdos-releases/releases/download/v#{version}/zDOS-mac-#{arch}.zip"
  name "zDOS"
  desc "Zero Dollar Operating System: a company's work as a map of AI agent sessions"
  homepage "https://github.com/pt-23/zdos-releases"

  livecheck do
    url :url
    strategy :github_latest
  end

  # Agent sessions run in tmux, and their status hooks run as `node <hook>.cjs`.
  depends_on formula: "tmux"
  depends_on formula: "node"
  depends_on :macos

  app "zDOS.app"
  binary "#{appdir}/zDOS.app/Contents/Resources/cli/zdos"

  # Not notarized yet: without this, Gatekeeper refuses the first launch.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/zDOS.app"]
  end

  # Only the app's own data. Workspaces live in each folder's .zdos, and
  # ~/.ai-mind (agent, skill and bookmark libraries) is shared with other
  # apps, so neither is touched.
  zap trash: "~/Library/Application Support/zDOS"

  caveats <<~EOS
    zDOS runs your agent CLI inside tmux. Install one if you haven't:
      Claude Code (recommended): https://docs.claude.com/en/docs/claude-code

    Then open the app, or, in any folder:
      zdos
  EOS
end

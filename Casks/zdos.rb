# Homebrew cask for zDOS, in the tap repo github.com/pt-23/homebrew-zdos:
#
#   brew tap pt-23/zdos && brew trust pt-23/zdos
#   brew install --cask pt-23/zdos/zdos
#
# The zips come from pt-23/zdos-releases (public) because the source repo
# is private. After each release, bump version and both sha256 values
# (dist/SHA256SUMS.txt from `npm run dist`).
cask "zdos" do
  version "0.0.9"
  sha256 "16ceacb3d27faa36dce7af2d7c3bad7eaa4b7f33db8b87ea10f26ada87538cd4"

  url "https://github.com/pt-23/zdos-releases/releases/download/v#{version}/zDOS-mac-arm64.zip"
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
  depends_on arch: :arm64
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

# Homebrew formula template, rendered by packaging/release into dist/merkhain.rb
# from the GoReleaser archives and SHA256SUMS. Release finalization publishes
# the verified formula to merkhain/homebrew-tap (docs/development/distribution.md).
class Merkhain < Formula
  desc "Durable, private, collaborative memory for coding agents"
  homepage "https://merkhain.com"
  version "0.0.13"

  on_macos do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.13/merkhain_0.0.13_darwin_arm64.tar.gz"
      sha256 "f261897fb6403ba6845069060425b7bdfb31475ce985869053f4bc45821e65fb"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.13/merkhain_0.0.13_darwin_amd64.tar.gz"
      sha256 "f12402e343a1c8537d9e7ab22793ff719f790870a27886136535650e30fc76bf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.13/merkhain_0.0.13_linux_arm64.tar.gz"
      sha256 "d99f1d82ffad6557945628994cf10dd1627438101e9f603f6ab50a23374168c6"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.13/merkhain_0.0.13_linux_amd64.tar.gz"
      sha256 "2901433303ac087e2af8e9e8c05de12c204f72a59f55bb94b88b1dcf78b64fed"
    end
  end

  def install
    bin.install "merkhain"
    if OS.mac?
      (share/"merkhain").install "share/launchd/ai.merkhain.local.plist"
    else
      (share/"merkhain").install Dir["share/systemd/*"]
    end
  end

  # The launcher runs serve local and activates the next `brew upgrade`
  # itself (merkhain supervise; docs/guide/upgrade.md).
  service do
    run [opt_bin/"merkhain", "supervise", "local", "--install-path", opt_bin/"merkhain"]
    keep_alive successful_exit: false
    # Without it launchd throttles the service's CPU and disk I/O, and the
    # agents' hooks then wait for its database writes.
    process_type :interactive
    environment_variables PATH: std_service_path_env
    log_path var/"log/merkhain-local.log"
    error_log_path var/"log/merkhain-local.log"
  end

  def caveats
    <<~EOS
      `merkhain setup` registers its own background service (`ai.merkhain.local` on macOS,
      `merkhain-local.service` on Linux) and applies `brew upgrade` updates automatically.
      If you set up merkhain with `merkhain setup`, do not also run `brew services start`
      or `brew services restart` (which starts a second supervisor); use `brew services`
      only if you chose it instead of `merkhain setup` (or after `merkhain setup uninstall`).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/merkhain version")
    ENV["MERKHAIN_HOME"] = testpath.to_s
    assert_match "merkhain.db", shell_output("#{bin}/merkhain config")
  end
end

# Homebrew formula template, rendered by packaging/release into dist/merkhain.rb
# from the GoReleaser archives and SHA256SUMS. Release finalization publishes
# the verified formula to merkhain/homebrew-tap (docs/development/distribution.md).
class Merkhain < Formula
  desc "Durable, private, collaborative memory for coding agents"
  homepage "https://merkhain.com"
  version "0.0.12"

  on_macos do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.12/merkhain_0.0.12_darwin_arm64.tar.gz"
      sha256 "247e97ba03225c02e869eb33fe690eec3e201920a30b6304b4adc723dda1c277"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.12/merkhain_0.0.12_darwin_amd64.tar.gz"
      sha256 "6f06d9a51684df0e6a1dbda73dcb11d70055ecc1bc1f1dc9fd363c40bef9fdf3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.12/merkhain_0.0.12_linux_arm64.tar.gz"
      sha256 "e784ab70a3964ca31141b315da652ee1853bd2032a24dfb1933788713a8e31b4"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.12/merkhain_0.0.12_linux_amd64.tar.gz"
      sha256 "1b0f4ee80ed68d4c82ae4c7cccacb872e31f48f8ece5f6e2f0fcc9546f704fed"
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

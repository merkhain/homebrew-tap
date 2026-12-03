# Homebrew formula template, rendered by packaging/release into dist/merkhain.rb
# from the GoReleaser archives and SHA256SUMS. Release finalization publishes
# the verified formula to merkhain/homebrew-tap (docs/development/distribution.md).
class Merkhain < Formula
  desc "Durable, private, collaborative memory for coding agents"
  homepage "https://merkhain.com"
  version "0.0.11"

  on_macos do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.11/merkhain_0.0.11_darwin_arm64.tar.gz"
      sha256 "58c66b0c766bec98da7ef172e73fe42f10afdbff688b7f869de72059e6284176"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.11/merkhain_0.0.11_darwin_amd64.tar.gz"
      sha256 "879ea8fb2b488a7a649751dd7f9bf1bb41aeb44d4f27cc64f00a7328cc0c2ed2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/merkhain/releases/releases/download/v0.0.11/merkhain_0.0.11_linux_arm64.tar.gz"
      sha256 "23e00bd717b717f9dadaa48fcf6aa9601d399939442d38b921cbc88b46b7a56b"
    end
    on_intel do
      url "https://github.com/merkhain/releases/releases/download/v0.0.11/merkhain_0.0.11_linux_amd64.tar.gz"
      sha256 "7c27dcf353bc5ba994cad4d1bd8f390d8f10aa47633e71237a68d943e8067092"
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

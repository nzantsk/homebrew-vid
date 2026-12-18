class VidWalletAgent < Formula
  desc "Pair a coding agent with a Virtual ID wallet"
  homepage "https://github.com/nzantsk/homebrew-vid"
  version "0.1.0"

  on_macos do
    depends_on macos: :sonoma
    on_arm do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.1.0/vid-wallet-agent-macos-arm64.tar.gz"
      sha256 "d71225c2f50c55cd98d2e75c0e40105f4b011d0dc4b4877d4e1ca70ad2f8991b"
    end
    on_intel do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.1.0/vid-wallet-agent-macos-x86_64.tar.gz"
      sha256 "06fb67af4929c61795ddae6e1bb7b514a1c5ac3f2f53b83db7301947f9829d48"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.1.0/vid-wallet-agent-linux-arm64.tar.gz"
      sha256 "5ab29e2bc9bda4f49346584a80738707b8c1d80191ec336107d9a666ae3ba159"
    end
    on_intel do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.1.0/vid-wallet-agent-linux-x86_64.tar.gz"
      sha256 "b1a7f8edb21c22f7f759f7f75dc05dec654625b1942272a435cef60c7866ef58"
    end
  end

  depends_on "curl"
  depends_on "node"
  depends_on "qrencode"

  def install
    libexec.install "vid-wallet-agent", "vid-wallet-verify.mjs"
    (bin/"vid-wallet-agent").write_env_script libexec/"vid-wallet-agent",
                                             PATH: "#{Formula["curl"].opt_bin}:#{Formula["qrencode"].opt_bin}:$PATH"
    inreplace "vid-wallet-qual" do |script|
      script.sub!(/^bin=.*$/, %Q(bin="#{opt_bin}"))
      script.sub!('exec node "$bin/vid-wallet-verify.mjs"', %Q(exec "#{Formula["node"].opt_bin}/node" "#{opt_libexec}/vid-wallet-verify.mjs"))
    end
    bin.install "vid-wallet-qual"
    bin.install "vid-wallet-dashboard" if OS.mac?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vid-wallet-agent --version")
    assert_match "approve", shell_output("#{bin}/vid-wallet-qual approve --help")
    assert_predicate bin/"vid-wallet-dashboard", :executable? if OS.mac?
  end
end

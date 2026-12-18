class VidWalletAgent < Formula
  desc "Pair a coding agent with a Virtual ID wallet"
  homepage "https://github.com/nzantsk/homebrew-vid"
  version "0.2.0"

  on_macos do
    depends_on macos: :sonoma
    on_arm do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.2.0/vid-wallet-agent-macos-arm64.tar.gz"
      sha256 "1ff0793505a57db894357771718c1e0561bde08cd67e3fac3107b11725bc7de0"
    end
    on_intel do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.2.0/vid-wallet-agent-macos-x86_64.tar.gz"
      sha256 "78d64342075a2006c2dafeb9564e4edea4a52b64162598f34dcf953506bfbfa8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.2.0/vid-wallet-agent-linux-arm64.tar.gz"
      sha256 "2d671dfc24a7b5c7b12759663ff15fb42054526384ae6cd84bef64acade1f9e9"
    end
    on_intel do
      url "https://github.com/nzantsk/homebrew-vid/releases/download/v0.2.0/vid-wallet-agent-linux-x86_64.tar.gz"
      sha256 "cea306419ec853a31bebd3c92ce87b880721107daa66a8adf5b4114c7cb0a565"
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

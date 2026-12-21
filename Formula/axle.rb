class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.3.1"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.1/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "e6478ee8c07fb869875e94a0f4b4d95cd7c605f3464b977520064d1e06dce96f"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.1/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "238de7bd6155cef6a5903535edf1a15400c33e73c38fc8fecdd218491274dfe7"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.1/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "5355b6ec8bb9ad9031df835f782c34b0589557b85d003df684bcd4d42bab05c0"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.3.1/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "2591da7b46c76a154b1937dfc5193416982a568ebeb55cc5bd4b190e204930f0"
    end
  end
  license "Elastic-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {
      axl: [
        "axl-server",
      ],
    },
    "aarch64-unknown-linux-gnu": {
      axl: [
        "axl-server",
      ],
    },
    "x86_64-apple-darwin":       {
      axl: [
        "axl-server",
      ],
    },
    "x86_64-unknown-linux-gnu":  {
      axl: [
        "axl-server",
      ],
    },
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    man1.install Dir["man/*.1"]
    if OS.mac? && Hardware::CPU.arm?
      bin.install "axl"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "axl"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "axl"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "axl"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  # axle-post-install (scripts/release/brew-post-install.sh)
  def post_install
    system bin/"axl", "install", "--refresh"
  rescue => e
    opoo "axl install --refresh did not finish (#{e.message}); run it yourself, then restart harness sessions"
  end

  def caveats
    <<~EOS
      Axle refreshes its harness hooks on first run; run `axl install` to set up a new
      machine, then restart harness sessions.
    EOS
  end
end

class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.4.2"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.2/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "aa2edd1e96443e1d02f84fe181f23e6f74ab5b6802cc4498c5dbca5a815213c2"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.2/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "b535aa880546ca5989e88a63110fbcfcdc231bd5da625dbac0f19e46652efb7e"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.2/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "4f4823663b0bee841699e1b1e0683a81f00c2a7596174534b2fec94ec9506255"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.4.2/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "9301006ba0a111f9e58d44144583cc956f8bab0cb258cb55dfd02c220af40336"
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

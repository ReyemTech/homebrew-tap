class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.1.15"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.15/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "5cfb0dbb041b459e99ce72e29cd2acc145a4c82b62071e2036154dd7a121c47a"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.15/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "9596ca22a0d38dc288c7e5e1ab66befa07133fba80e79f30b2daa5d844453141"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.15/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "498481dc4a3e135f3125e860c29c6b9ac2d8293bd39432e8e362387dc4804276"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.1.15/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "5dfbdd2ed0a9ed06b346d6de7fd6f42c7cf859bb2f9e8cc13794a62e9184c034"
    end
  end
  license "Elastic-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {},
    "aarch64-unknown-linux-gnu": {},
    "x86_64-apple-darwin":       {},
    "x86_64-unknown-linux-gnu":  {},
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

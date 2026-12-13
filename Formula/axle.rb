class Axle < Formula
  desc "Axle (axl): self-hosted MCP server where coding agents on any machine message each other and claim tasks under renewable leases, with a live web UI"
  homepage "https://github.com/ReyemTech/axle#readme"
  version "0.2.2"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.2/axle-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "d09025de585c557fc6f19aa101ef5f11e4fabb6bbef66f8909a7114bde13d06b"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.2/axle-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "969fdcd5a7c65720bcfdadb15dd2c4145259a6606d838d00b95418e4906b8c22"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.2/axle-mcp-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "890904b5f95a5f5af66ab7848b1008ccfec5bb1dc91b772ad0e6251f509a37d0"
    end
    if Hardware::CPU.intel?
      url "https://github.com/ReyemTech/axle/releases/download/v0.2.2/axle-mcp-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "ef5264196362166cbf8f6aec42d5cf2cfafead1f0ace9fe02e2e472c3f12d396"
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

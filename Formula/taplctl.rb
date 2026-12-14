class Taplctl < Formula
  include Language::Python::Virtualenv

  desc "Codex workflow harness backed by repo-local SQLite state"
  homepage "https://github.com/qkdxorjs1002/tapl"
  url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-3.2.0-py3-none-any.whl"
  version "3.2.0"
  sha256 "6c23210e150ebccf595369ba6038f3425e08b151907b378b772a75ddbd9aa636"
  license "MIT"
  head "https://github.com/qkdxorjs1002/tapl.git", branch: "main"

  depends_on "python@3.12"

  conflicts_with "taplctl-pre", because: "both install the taplctl executable"

  # taplctl-mcp-runtime-begin
  on_macos do
    on_arm do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-mcp-runtime-3.2.0-macos-arm64.tar.gz"
        sha256 "51f295c89740cd9c59fd961a8367fa6c50298e2ec7d0721cecbeeeed2b25e2a7"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-semantic-runtime-3.2.0-macos-arm64.tar.gz"
        sha256 "c9a828c87c55d1f3187b38e5845a89f91a93b3d93e2536807c50feafb9a06884"
      end
    end
    on_intel do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-mcp-runtime-3.2.0-macos-x86_64.tar.gz"
        sha256 "03c6b3d90f875ac9f3cf95fbbb741eb6b7fc031c3506758ec4a68676281b3fe6"
      end
    end
  end
  on_linux do
    on_arm do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-mcp-runtime-3.2.0-linux-arm64.tar.gz"
        sha256 "e3c045ffc41007d7906c55b8fd5536b3331e2b5992a53e9dbccfc377ac58b489"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-semantic-runtime-3.2.0-linux-arm64.tar.gz"
        sha256 "b257fe7ccdeeb415447419b41e2bbb6c659eaacaa019608b903ae7acb05269e9"
      end
    end
    on_intel do
      resource "mcp-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-mcp-runtime-3.2.0-linux-x86_64.tar.gz"
        sha256 "27b6c8516afb7ea8a064e983cfc9d76c495b727ea277b1b36befac286342a03f"
      end
      resource "semantic-runtime" do
        url "https://github.com/qkdxorjs1002/tapl/releases/download/3.2.0/taplctl-semantic-runtime-3.2.0-linux-x86_64.tar.gz"
        sha256 "4eed7c0a6597eebe8dafe4ee24c77a69524bdc75a72b7cf9c5c02ae9c493ca86"
      end
    end
  end

  def semantic_supported?
    return Hardware::CPU.arm? && MacOS.version >= :sonoma if OS.mac?

    quiet_system Formula["python@3.12"].opt_bin/"python3.12", "-c",
                 "import os, sys; v = os.confstr('CS_GNU_LIBC_VERSION').split()[1]; sys.exit(tuple(map(int, v.split('.'))) < (2, 28))"
  end

  def install_semantic_runtime(pip_install)
    unless semantic_supported?
      opoo "Semantic search is unsupported on this platform. Text search remains available."
      return
    end

    resource("semantic-runtime").stage do
      wheels = Pathname.glob("*.whl")
      raise "Could not find semantic wheels" if wheels.empty?

      system *pip_install, *wheels
    end

    # Homebrew runs post_install with a temporary HOME. Keep models across upgrades.
    models = var/"tapl/models"
    models.mkpath
    libexec.install_symlink models => "tapl-models"
  rescue StandardError => e
    opoo "Could not install semantic search dependencies (#{e.message}). Text search remains available."
  end
  # taplctl-mcp-runtime-end

  # Preserve the Developer ID signatures on runtime wheel dylibs.
  preserve_rpath

  def install
    wheel = Pathname.glob("*.whl").first
    raise "Could not find taplctl wheel" unless wheel

    wheelhouse = buildpath/"wheelhouse"
    wheelhouse.mkpath
    resource("mcp-runtime").stage { wheelhouse.install Dir["*.whl"] }

    dependency_wheels = wheelhouse.glob("*.whl")
    raise "Could not find dependency wheels" if dependency_wheels.empty?
    virtualenv_create(libexec, "python3.12", system_site_packages: false)
    pip_install = ["python3.12", "-m", "pip", "--python=#{libexec}/bin/python", "install",
                   "--no-index", "--no-deps", "--no-compile"]
    system *pip_install, *dependency_wheels
    system *pip_install, wheel
    bin.install_symlink libexec/"bin/taplctl"
    bin.install_symlink libexec/"bin/tapl-mcp"
    bin.install_symlink libexec/"bin/tapl-hook"
    install_semantic_runtime(pip_install)
  end

  # taplctl-service-restart-begin
  def prepare_semantic_model
    return unless (libexec/"tapl-models").symlink?

    system libexec/"bin/python", "-I", "-B", "-m", "taplctl.semantic_setup"
  rescue StandardError
    opoo "Semantic search setup failed. Text search remains available."
  end

  def post_install
    prepare_semantic_model

    if OS.mac?
      quiet_system "/bin/launchctl", "kill", "SIGTERM", "gui/#{Process.uid}/#{plist_name}"
    elsif OS.linux?
      systemctl = which("systemctl")
      if systemctl
        quiet_system systemctl, "--user", "daemon-reload"
        quiet_system systemctl, "--user", "try-restart", service_name
      end
    end
  end
  # taplctl-service-restart-end

  service do
    run [opt_bin/"taplctl", "viewer", "--service"]
    run_at_load true
    keep_alive successful_exit: false
    restart_delay 5
    log_path var/"log/taplctl-viewer.log"
    error_log_path var/"log/taplctl-viewer.log"
  end

  test do
    # taplctl-mcp-smoke-begin
    assert_path_exists bin/"tapl-mcp"
    assert_path_exists bin/"tapl-hook"
    system libexec/"bin/python", "-c",
           "from mcp.server import MCPServer; from taplctl.mcp_server import create_server; assert create_server()"
    if semantic_supported?
      system libexec/"bin/python", "-c", "import numpy, onnxruntime, sqlite_vec, tokenizers"
    end
    # taplctl-mcp-smoke-end

    assert_match(/\Ataplctl \d+\.\d+\.\d+(?:(?:a|b|rc)\d+)?\z/, shell_output("#{bin}/taplctl --version").strip)
    system bin/"taplctl", "install", "repo", "--repo", testpath, "--taplctl-command", bin/"taplctl", "--json"
    assert_path_exists testpath/".codex/hooks.json"
    assert_path_exists testpath/".tapl/config.toml"
    assert_path_exists testpath/".tapl/tapl.db"
  end
end

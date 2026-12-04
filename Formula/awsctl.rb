class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.2/awsctl_darwin_arm64.tar.gz"
  version "0.1.2"
  sha256 "735dbe380d6dc603f739d62bff884b196f94120c2880ed22d5bf2d85a264138f"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.2", shell_output("#{bin}/awsctl --version").strip
  end
end

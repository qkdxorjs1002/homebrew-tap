class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.3/awsctl_darwin_arm64.tar.gz"
  version "0.1.3"
  sha256 "8d987f0f59c797e29d65eb7d515270824fc4e1659b22ca3c384e2331178d9eb8"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.3", shell_output("#{bin}/awsctl --version").strip
  end
end

class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.8/awsctl_darwin_arm64.tar.gz"
  version "0.1.8"
  sha256 "a34ae5d37c0ad88035b48df50327f51030863e515e81b457febd602c3b480c50"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.8", shell_output("#{bin}/awsctl --version").strip
  end
end

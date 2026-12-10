class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.9/awsctl_darwin_arm64.tar.gz"
  version "0.1.9"
  sha256 "92f3a138aaa809f1ccedd23252dd79735c7a37a6156a9212b6624b1fff9052a3"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.9", shell_output("#{bin}/awsctl --version").strip
  end
end

class Awsctl < Formula
  desc "Terminal interface for local AWS CLI profiles"
  homepage "https://github.com/qkdxorjs1002/awsctl"
  url "https://github.com/qkdxorjs1002/awsctl/releases/download/v0.1.10/awsctl_darwin_arm64.tar.gz"
  version "0.1.10"
  sha256 "e10950208ac97418b44499c142e1d644a4b646beb46e0d4710c1bac1e8074315"

  depends_on :macos
  depends_on arch: :arm64

  deny_network_access! :test

  def install
    bin.install "awsctl"
  end

  test do
    assert_equal "awsctl 0.1.10", shell_output("#{bin}/awsctl --version").strip
  end
end

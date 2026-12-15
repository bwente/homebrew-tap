class HdhrLegacy < Formula
  desc "Scan and register channel lineups for legacy HDHomeRun tuners without Windows"
  homepage "https://github.com/bwente/hdhr-legacy"
  url "https://github.com/bwente/hdhr-legacy/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "294b26bc34443cef3a9d3eaacf1a9e9565fb730b93e3b024ca16ac14605fa14c"
  license "LGPL-2.1-or-later"

  depends_on xcode: ["16.0", :build]
  depends_on "libhdhomerun"
  depends_on :macos

  def install
    # SwiftPM's own sandbox cannot nest inside Homebrew's build sandbox.
    system "swift", "build", "--disable-sandbox", "-c", "release", "--product", "hdhr-legacy"
    bin.install ".build/release/hdhr-legacy"
    doc.install "README.md", "docs/protocol.md", "docs/research.md"
  end

  def caveats
    <<~EOS
      hdhr-legacy only sends data off your network when you run `hdhr-legacy register`
      and type REGISTER to confirm. Start with:
        hdhr-legacy discover
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hdhr-legacy --version")

    # Offline: parse a scan transcript and build the registration payload.
    (testpath/"scan.txt").write <<~EOS
      SCANNING: 599000000 (us-bcast:35)
      LOCK: 8vsb (ss=85 snq=77 seq=100)
      TSID: 0x0ABC
      PROGRAM 1: 9.1 Alpha
      PROGRAM 2: 9.2 Beta
    EOS
    system bin/"hdhr-legacy", "parse", "scan.txt", "--device-id", "1234ABCD", "--out", "lineup.json"
    assert_path_exists testpath/"lineup.json"
    assert_match '{"DeviceID":"1234ABCD","Lineup":[{"VctNumber":"9.1","VctName":"Alpha"',
                 shell_output("#{bin}/hdhr-legacy payload lineup.json")
  end
end

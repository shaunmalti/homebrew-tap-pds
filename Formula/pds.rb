class Pds < Formula
  desc "Search your notes by keyword and meaning, fully local"
  homepage "https://github.com/shaunmalti/pds"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.3.0/pds-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "a545ec0adcdc4dfe86a68f05af594bc65127fe1e5b0ba3deeb3072baac5b0c51"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/shaunmalti/pds/releases/download/v0.3.0/pds-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c4e0c8b67dd60319a06008012ca5e5406ff6fc0a558ec0f4e005ea8d6cdfd57c"
    end
    on_intel do
      url "https://github.com/shaunmalti/pds/releases/download/v0.3.0/pds-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f32ae968f053cf96e3ac403343aa2985606334ac2da2a2b541d25771c9e3ea4e"
    end
  end

  def install
    bin.install "pds"
    pkgshare.install "pds.sh"
    doc.install "THIRD-PARTY-LICENSES.txt"
  end

  def caveats
    <<~EOS
      Add a folder of notes to get started:
        pds --add ~/notes

      pds searches Markdown files. To search LaTeX, reStructuredText, Org or
      plain text as well, see: pds --types

      For the pdo and pdi commands, add this to ~/.zshrc or ~/.bashrc:
        source #{opt_pkgshare}/pds.sh
    EOS
  end

  test do
    (testpath/"notes/a.md").write "# Bread\n\nLet the dough rise overnight.\n"
    # Keyword search only, so the test does not download the model.
    args = ["--root", testpath/"notes", "--db", testpath/"index.db", "-q", "-l", "-p"]
    assert_match "a.md:", shell_output("#{bin}/pds #{args.join(" ")} dough")
  end
end

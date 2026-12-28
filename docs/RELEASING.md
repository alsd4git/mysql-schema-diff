# Preparing a GitHub release

Keep the executable name `SqlCompare.sh`. The [installation guide](../README.md#installation) covers
the verified release archive and the development checkout. No Homebrew tap is required.

## Verify the candidate

From a clean checkout of the candidate commit, run the following commands.
The script archives committed files from HEAD. It requires Git, Bash, tar
and either sha256sum or shasum, in addition to the CLI requirements.

```bash
output=$(mktemp -d)
bash scripts/check-archive.sh "$output"
ls -l "$output"
```

The check extracts the archive into a temporary directory, runs the installed
command's help and tests equal, different and invalid inputs with synthetic
SQL. Expected exit codes are 0, 1 and 2 respectively. The archive and its
checksum remain in the output directory.

## Check macOS compatibility

Review the separate macOS workflow on the exact candidate before tagging.
It runs on Intel by default. Select Apple Silicon in **Run workflow** for
ARM coverage. After two attempts without an available runner, run the
archive check above locally on Apple Silicon and record the commit, platform
and result. Investigate actual test failures before releasing. The tag job
does not wait for a hosted Mac.

## Publish only after approval

1. Agree on the version and move the unreleased changes under a dated
   `## [X.Y.Z] - YYYY-MM-DD` heading in the changelog. Merge the reviewed
   preparation PR and verify CI on the exact commit.
2. Push the approved annotated `vX.Y.Z` tag on that commit. The CI workflow
   verifies the extracted archive on Linux and Windows Git Bash, checks
   the changelog and main ancestry, and publishes the tarball and checksum.
3. Download both files from the GitHub release into a new directory. Check
   `sha256sum -c mysql-schema-diff.tar.gz.sha256` or
   `shasum -a 256 -c mysql-schema-diff.tar.gz.sha256` before extracting.
   Run `tar -xzf mysql-schema-diff.tar.gz`, then
   `./mysql-schema-diff/SqlCompare.sh --help` and
   `bash mysql-schema-diff/tests/test-sql-compare.sh`.
4. Link the verified release from the README. Keep Git Bash instructions
   and describe optional comparison tools separately.

# Contributing to Gembil

You need macOS 27 and the Command Line Tools with Swift 6 (`xcode-select --install`). Run `swift test` before you send a change. Write interface text, code comments, names and commit messages in English.

`README.md` is the main version. If you change it, update the translations too (`README.id.md`, `README.ja.md`, `README.ko.md`, `README.zh-CN.md`), or say in the pull request that they still need it.

## Releasing (maintainers)

1. Set the version in `Resources/Info.plist` and describe it in `CHANGELOG.md`.
2. Push a tag with the same version, for example `v0.4.0`.

GitHub Actions then tests the app, builds `Gembil.dmg`, signs the update and publishes the release. Installed copies of Gembil read `appcast.xml` from the newest release.

## Update key (once)

Gembil only installs updates that are signed with one private key. Keep it secret, and keep a copy in a password manager: without it, nobody can update from inside the app any more.

1. Run `swift package resolve`, then `.build/artifacts/sparkle/Sparkle/bin/generate_keys --account gembil`. The private key is stored in your Keychain and the public key is shown.
2. Check that the public key is the `SUPublicEDKey` in `Resources/Info.plist`. Without it, Gembil works but never looks for updates, and the release workflow stops.
3. Export the private key with `generate_keys --account gembil -x <file>`. Add its content as the repository secret `SPARKLE_PRIVATE_KEY` (**Settings → Secrets and variables → Actions**), then delete the file.

A fork needs its own key and `SUFeedURL`.

## License

By contributing, you agree that your code is published under the [PolyForm Noncommercial License 1.0.0](LICENSE), and that Molabi Lab, the owner of this repository, may also offer it under other terms, including commercial ones.

# DirectDesk — Windows evaluation preview

Brand: DirectDesk. Preview release label: 1.0.0-preview.1. Upstream engine and protocol version: RustDesk 1.5.5.

This is a modified RustDesk client, not an independent implementation or an endorsed upstream release. Original copyright notices and the GNU AGPL-3.0 license remain applicable. See LICENCE and the upstream project https://github.com/rustdesk/rustdesk. Corresponding source and modifications are available at https://github.com/axe247/directdesk/tree/branding.

## Reproduce the Windows x64 preview

Check out the branding branch and recursively initialize submodules. Run `python res/directdesk/prepare.py` from the repository root before building. It validates the original hbb_common gitlink and applies the specific product-name change, then generates the Windows icons from the approved two-screen design without extra packages. The upstream submodule SHA is preserved in Git; the script is the corresponding source of the branding change. Build with the GitHub Actions workflow directdesk-branding.yml, which derives from the verified baseline build.

## Scope

- Dedicated DirectDesk app identity, Windows package names, icons, UI header and colors, MSI branding and distinct MSI UpgradeCode.
- The upstream version remains 1.5.5 in the application and MSI to avoid unsupported changes to protocol/version compatibility.
- Original authorization and consent mechanisms are retained. The preview does not accept unsigned custom configuration.
- The upstream network configuration is retained. No DirectDesk production server, publisher certificate, production privacy policy or own signed update channel has been established.
- The preview does not offer upstream RustDesk releases as DirectDesk updates. Security fixes must be integrated and tested before any release.

## Validation

Use only a disposable authorized test VM. Check startup, application identity, icon, installation/uninstallation, approval and authentication for connections, file transfer, service start/stop, and upgrade compatibility. Do not use the unsigned preview in production. Review the upstream privacy policy before using upstream services.

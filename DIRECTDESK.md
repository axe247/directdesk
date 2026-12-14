# DirectDesk — Windows evaluation preview

Brand: DirectDesk. Preview release label: 1.0.0-preview.3. Upstream engine and protocol version: RustDesk 1.5.5.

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

## Preview 2: redesigned home

DirectDesk replaces the stock two-pane home window with a compact brand header,
two responsive access panels, explicit copy/reveal/refresh controls for the
one-time password, a full-width device browser, direct file transfer, and a
compact installation notice with access to the full warning. Existing
authorization, connection, service and password controllers remain in use.
Restricted incoming-only clients retain their original compact layout.
A permanent password is never retrieved or displayed; its settings remain
available via the existing security settings.

## Preview 3: settings

The existing settings tab availability and PageController are retained. The
desktop settings use a horizontal section selector, section/keyword search,
light and dark surfaces and consistent controls. Existing option-backed
checkboxes use switches with the same getters, setters, fixed-policy guards,
fake values and lock state. Security groups put access/password and 2FA first;
permission and network security options are kept intact. Two columns appear at
wide window sizes. Search navigates to a section, not individual option rows.
The real trusted-device management dialog remains conditional on existing 2FA
and trusted-device options; no mock devices or new authentication modes.

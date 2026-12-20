# Change Log

All major changes to this project will be documented here.
## 2026-12-20
    - Ship root.hints in the image instead of downloading it at startup (#104)
    - Fix the missing Pi-hole versions in /build_date.info

## 2026-12-19
    - Remove the unbound cron jobs: they never ran and would have stopped unbound (#104)
    - Fix root.hints staying empty after a failed download (#104)

## 2025-12+31
    - replace cloudfrared with dnscrypt-proxy due to https://developers.cloudflare.com/changelog/2025-11-11-cloudflared-proxy-dns/

## 2025-10.01
    - update the action and refactor the build
## 2025-09-30
    - Unbound can now be install via apk
## 2025-08-23
    - Update to 2025.08.0
    - Update unbound to 1.23.1
## 2025-04-05
    - Update vedev to 2025.04.0
    - Fix FTLCONF Env 
## 2024-05-06

- Updated Cloudflared to latest version (2024.4.1)

## 2024-03-24

- Adding Unbound
- Update Readme

### 2023-11-18

- Update version log

## 2022-12-07

### Changed

- Fix the deletion of default config file

## 2022-11-27

### Changed

- Initial Release

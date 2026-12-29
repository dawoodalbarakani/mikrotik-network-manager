# RouterOS Connection Engine Design

## Intent
Provide a real, bounded connection test for saved RouterOS v6/v7 profiles, proving API authentication and reading device identity/resource details directly from the router.

## Goals
- Native Dart TCP and TLS sockets; RouterOS length-prefixed sentence framing.
- Modern password login and legacy challenge-response fallback.
- API and API-SSL with platform trust validation; never accept invalid certificates implicitly.
- Explicit connection/command timeouts and bounded word sizes.
- Persist an explicit TLS flag through SQLite schema migration.
- Keep credentials exclusively in OS secure storage.
- EasyLoading host configured once at MaterialApp root for transient network operations; page-level progress remains local.

## Non-goals
No persistent socket, automatic reconnect, parallel commands, background sync, REST API, certificate bypass, or long-lived Connected claim after the one-shot test closes its socket.

## Approaches
- Third-party RouterOS client: less code, but transport/auth/TLS behavior is insufficiently verified for the current security requirements.
- Raw Dart Socket/SecureSocket implementation: selected; direct protocol control, strict TLS defaults, no new runtime abstraction layer beyond the testable client.

## Boundaries
The presentation ViewModel orchestrates a domain connection-tester interface. The data adapter uses a protocol client. SQLite stores only `use_tls`; password retrieval stays behind the existing credential-store abstraction. A successful one-shot check is labelled Verified, not live Connected.

# RouterOS Connection Engine Design

## Intent
Implement a real RouterOS v6 API client first, then extend the verified transport to RouterOS v7 in a separate phase. The v6 client must authenticate and execute API commands against a router, not simulate a successful connection.

## Goals
- Native Dart TCP and TLS sockets; RouterOS length-prefixed sentence framing.
- RouterOS v6.43+ plaintext login and pre-v6.43 legacy MD5 challenge-response fallback.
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
The presentation ViewModel orchestrates a domain connection-tester interface. The data adapter uses a protocol client. SQLite stores only `use_tls`; password retrieval stays behind the existing credential-store abstraction. A successful one-shot check is labelled Verified, not live Connected. The client also exposes an authenticated session for real sequential API commands.

# App with OIDC

A reverse-proxy-fronted app that signs in through an OIDC provider.

What to notice:

- **One bind address.** The app listens on the host address you give it, so only the reverse proxy reaches it.
- **Secrets are files.** The client secret is mounted from a root-owned file outside the repo. The `.env.example` lists names only.
- **Break-glass stays on.** Local password login stays enabled until OIDC is proven from a browser and from the native client. Then decide whether to keep it.
- **Sign-up is off.** Only users the provider admits can get in.
- **Rollback.** Set `OIDC_AUTH_ENABLED=false` and run `docker compose up -d`. Local login still works.

Provider side, in plain steps:

1. Create an application and an OIDC provider. Use the slug in the URL above.
2. Add the app's redirect URLs, for example `https://app.example.com/login`.
3. If the app reads group claims, add the scope mapping that sends them.
4. Bind the family group to `app-users` and the admin account to `app-admins`.

Test from the native app on a device that has never signed in, over cellular, before you call it done. See [ADR 0001](../../docs/adr/0001-oidc-in-the-app-not-a-gate.md).

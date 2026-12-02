# 0001 OIDC in the app, not a gate in front of it

Status: Accepted. Edge scoping decided 2026-07-26. Identity provider decision 2026-10-28. Confirmed working with a phone client 2026-11-08.

## Context

Family members use these apps from browsers and from native phone clients. There are two ways to put identity in front of a self-hosted app. You can put a gate in front of the whole hostname (an edge access policy or proxy forward auth), or you can have the app speak OIDC to a provider itself.

In July 2026 I put an edge access policy in front of a password manager's whole hostname. Browsers worked. The mobile apps couldn't sign in from any network, with a generic error. The apps ask for JSON at the token endpoint and got a redirect to the gate's login page instead, because a native client can't complete an interactive login redirect. The request died at the edge, so nothing showed in the proxy or the app logs. It looked like a DNS or TLS fault and cost about six rounds of wrong debugging.

At first I parked the identity provider. For two adults, an edge policy with social login and MFA looked like enough. Then more family apps arrived, and I wanted one place to say who can open which service.

## Decision

- Family apps sign in with **native OIDC** against one provider. People sign in with a social account, only approved addresses get through, and one group grants the family apps.
- **No forward auth** for family services. No gate in front of them.
- The edge access policy stays only on admin-only web tools: the automation UI, the git server, and the admin path of the password manager. The policy covers `/admin`. The app's own login and its API paths are left alone.
- Apps keep one local admin account as a break-glass path where they allow it. The provider's own admin account is kept for recovery and protected with a passkey.
- Before any new gate goes live, test it from a native app on a device that has never signed in, over cellular. A browser test proves nothing about apps.

## Consequences

- Phone clients work, because the app handles its own session.
- Adding or removing a person is one change in the provider. Sessions already open in an app last until that app ends them.
- Each app needs real OIDC support. Some need small fixes. One app rejected logins because the provider sent `email_verified` as false. Sign-up is off in that app, so it's safe to stop requiring it.
- Group assignment from claims isn't supported everywhere. One app puts new users in a default household instead.
- Apps with no OIDC support don't get family access. They stay admin-only.

## What would change our mind

- A must-have app with no OIDC support and no native client. Then a path-scoped gate is the fallback.
- An edge product that passes native clients cleanly, proven with the cellular test above.
- More than one household of users. Then group claims and per-app roles need a real design.

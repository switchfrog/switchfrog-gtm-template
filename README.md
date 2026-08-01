# Switchfrog GTM template

This template loads the Switchfrog browser SDK from `https://api.switchfrog.com/sdk/v1.js` for one project publishable key.

## Readiness status

This is installation guidance, not live GTM acceptance evidence. Direct hosted-SDK execution against a
nonproduction Preview API project is recorded as accepted, but it did not use GTM. The current template
has not been proven by a signed-in GTM Preview run that reaches `https://api.switchfrog.com`, observes
accepted activity, and completes GTM cleanup.

## Import

1. In a nonproduction GTM **Web** container, open Templates and import `template.tpl` from this directory.
2. Add the Switchfrog tag. Supply Publishable key, User ID, and Account ID through GTM variables. Use a nonproduction `sf_pk_` key and an exact registered HTTPS origin for an isolated test.
3. Before publishing, register the page's exact origin (scheme, host, and port) under Websites in the [Switchfrog dashboard](https://switchfrog.com).
4. Preview the container, open the registered page, and confirm accepted project activity in the project's Activity or Sessions view before treating the tag as installed.

The template requires a project publishable key and accepts optional simple User ID and Account ID GTM inputs. It does not accept an SDK URL. The SDK and browser activity use the fixed Switchfrog origin at `https://api.switchfrog.com`.

The GTM sandbox cannot read page `data-*` attributes directly. Bind GTM variables to all template fields, including identity. `data-user-id` and `data-account-id` remain the direct hosted-SDK script contract; they are not a way to populate this custom template.

Blank or whitespace-only identity values send no identity. Identity requires at least one usable identifier; the missing side is `null`. Identity values are unverified. Use internal identifiers only, and do not send direct personal information such as email addresses.

After loading the SDK, each tag execution gets one project-scoped client with `Switchfrog.init(publishableKey)`. It calls `client.start()` without identity or `client.identify({ userId, accountId })` with identity. It does not pass identity to `init`. Repeated initialization reuses the same project-scoped client, and repeated `start()` calls are idempotent. Each identity-bearing execution still sends an identify request. Multiple Switchfrog projects can run on the same page.

## Trigger and lifecycle policy

Do not fire the Switchfrog tag on GTM's Initialization trigger. Use the Consent Initialization trigger to establish default consent where required, then fire Switchfrog after the authenticated application shell and identity variables are ready. For an SPA, use a deliberate identity-ready custom event and fire it again when account context changes. A page-load or static trigger does not automatically observe a later SPA account change.

Do not use tag sequencing as an identity queue. GTM evaluates variables when the tag fires; the template checks its narrow permissions, injects the fixed SDK, and calls one client method only after the SDK load callback. It has no retry loop or internal queue. Same-key script loads may share GTM's script cache and the SDK's project-scoped client, while each identity-bearing execution can still initiate an identify request. `gtmOnSuccess` means initiation only, not API acceptance or identity persistence.

BFCache restores can resume a page without a new page-load trigger. If a restored page needs a fresh Switchfrog action, emit a deliberate GTM event from the application's `pageshow` handling when `event.persisted` is true. Do not assume the tag or SDK initializes again on every restore.

Each tag execution initiates one client method after the SDK loads. Repeated executions can forward current GTM values, but do not prove identity persistence. GTM tag success means start or identity initiation, not server acceptance or persistence. Confirm accepted activity in the project's Activity or Sessions view.

## Content security policy

With a strict CSP, use [GTM's CSP guidance](https://developers.google.com/tag-platform/security/guides/csp) for the inline container code and allow `https://www.googletagmanager.com` for the GTM container. Allow
`https://api.switchfrog.com` in `script-src` or `script-src-elem` for the SDK and in `connect-src`
for SDK requests.

## Consent

Configure [Additional Consent Checks](https://support.google.com/tagmanager/answer/10718549) for this tag according to the site's policy. For security or fraud-prevention tools that use Google Consent Mode, consider the `security_storage` category only if the site's policy supports that classification. Set default consent on Consent Initialization before the Switchfrog tag can fire when consent must block it. The template does not read or set consent itself.

## Template permissions and publication

The template requests only execute access to `Switchfrog.init` and `inject_script` access to the exact `https://api.switchfrog.com/sdk/v1.js` URL. It requests no DOM, data-layer, cookie, network-fetch, template-storage, or global read/write permission. See Google's [custom-template permissions policy](https://developers.google.com/tag-platform/tag-manager/templates/policies) and [template API reference](https://developers.google.com/tag-platform/tag-manager/templates/api).

The public source repository is [switchfrog/switchfrog-gtm-template](https://github.com/switchfrog/switchfrog-gtm-template), and Gallery publication is authorized. Until a [Community Template Gallery](https://developers.google.com/tag-platform/tag-manager/templates/gallery) listing is confirmed, install the template by manual import.

## Removal

Pause or delete the Switchfrog tag in Google Tag Manager. This prevents future page loads from injecting the SDK and does not remove historical Switchfrog activity.

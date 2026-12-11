# Install Switchfrog with Google Tag Manager

Choose the template that matches the SDK major in your Site’s installation instructions.

| SDK | Template | Installation guide |
| --- | --- | --- |
| v2 | [Versioned manual-import file](v2/template.tpl) | [SDK v2 with Google Tag Manager](https://docs.switchfrog.com/sdk/integrations/google-tag-manager) |
| v1 | [Root template](template.tpl) | [SDK v1 with Google Tag Manager](https://docs.switchfrog.com/v1/integrations/tag-managers-and-cms#google-tag-manager) |

## Import SDK v2

1. In your Switchfrog Site, open **Settings → Installation**. Confirm that the Site offers SDK v2 and that the exact website origin is registered.
2. [Download the SDK v2 template from Switchfrog Docs](https://docs.switchfrog.com/integrations/gtm/template-v2.tpl). In your GTM Web container, open **Templates → Tag Templates → New**, choose **Import** in the Template Editor menu, select the file and save.
3. Create a tag using **Switchfrog SDK v2**. Select **Start collection** and enter the Site’s publishable key. This template loads the production SDK. For a staging Site or a proxy, follow the [Custom HTML instructions](https://docs.switchfrog.com/sdk/integrations/google-tag-manager#custom-html).
4. If a consent manager controls analytics, have it set the initial consent state before the tag can fire. Require `analytics_storage` for Start and identity actions. Fire Start on grant, **Stop collection** on withdrawal, and Start again on regrant. The Stop tag must be able to fire while consent is denied. Use Tag Assistant Preview to verify all three transitions before publishing your container.

Choose one installer per page. The v2 manual-import file has its own versioned path. The root template and Gallery version history continue to target SDK v1.

## Install SDK v1

The remaining steps apply to the root v1 template. GTM consent checks can gate its initial firing. If your installation needs to handle withdrawal after startup on the same page, use the [held v1 consent setup](https://docs.switchfrog.com/v1/guides/consent#apply-the-current-decision) as the page’s only Switchfrog installation.

## Get your publishable key

1. Sign up at [switchfrog.com](https://switchfrog.com) and complete onboarding.
2. Create a Site if onboarding asks, using the website where Switchfrog should run.
3. In the Site's **Settings → Installation** tab, choose **Google Tag Manager** and copy the publishable key.

![Switchfrog Site Install screen with Google Tag Manager selected and the publishable key ready to copy](docs/images/01-switchfrog-site-install.png)

Register the website's exact HTTPS origin under **Websites** before testing, for example `https://app.example.com`. Do not include a path.

## Import and configure the template

1. Open **Templates** in your GTM Web container.
2. Select **New**.
3. Open **More Actions**.
4. Choose **Import**.
5. Select [`template.tpl`](template.tpl).
6. Save the template.

![GTM Tag Templates list showing the imported Switchfrog template](docs/images/02-template-imported.png)

7. Create a tag and choose **Switchfrog**.
8. Enter the publishable key.
9. In **User ID**, select the GTM variable that contains the current user's stable ID.
10. In **Account ID**, select the GTM variable that contains the current account, organization, workspace, or tenant ID.
11. Choose a trigger that fires after those variables are available. Reuse an existing authenticated or identity-ready trigger when possible. Never use **Initialization**.
12. Save the tag.

Mapping identity is strongly recommended. Without identity variables, Switchfrog activity cannot be attributed to a specific user or account. Prefer stable opaque IDs. Email is supported as User ID when your privacy policy and consent choices permit sending it to Switchfrog.

These GTM values are browser-observed, not verified. They do not prove that the browser belongs to the reported user or account. For logged-out sites or diagnostic installs, **User ID** and **Account ID** may remain unset. Activity without identity values is unattributed.

![GTM Switchfrog tag editor with the user and account Data Layer Variables selected](docs/images/03-configure-tag.png)

### If those variables do not exist

Ask an engineer or agent to push both current values with one GTM event:

```js
window.dataLayer = window.dataLayer || [];
window.dataLayer.push({
  event: "switchfrog_identity_ready",
  switchfrog_user_id: currentUser.id,
  switchfrog_account_id: currentAccount.id,
});
```

In GTM, create Data Layer Variables for `switchfrog_user_id` and `switchfrog_account_id`, select them in the Switchfrog tag, and trigger the tag on the custom event `switchfrog_identity_ready`.

## Test, then publish

1. Select **Preview**.
2. Connect Tag Assistant to the registered page.
3. Confirm **Switchfrog** appears under **Tags Fired**.
4. Check the Site's Activity or Sessions view for accepted Switchfrog activity.

![Illustrative Switchfrog Activity example data, not activity produced by this documentation key](docs/images/04-activity-example.png)

*Illustrative example data only. It does not show activity from the documentation key.*

5. After both checks pass, the customer selects **Submit**.
6. The customer selects **Publish** to publish the container change.

## If it does not work

- Confirm the publishable key starts with `sf_pk_`.
- Confirm the registered origin is the exact HTTPS origin, such as `https://app.example.com`, with no path.
- Confirm the GTM trigger fired in Tag Assistant.
- Confirm consent or your Content Security Policy (CSP) did not block the tag.
- Allow `https://api.switchfrog.com` where your consent or CSP policy requires it.

## Remove Switchfrog

Pause or remove the Switchfrog tag, then **Submit** and **Publish** the container change. Use **Preview** again to confirm the tag no longer fires. Historical Switchfrog activity remains.

## Technical reference

The template always loads `https://api.switchfrog.com/sdk/v1.js`.

**User ID** and **Account ID** are optional, browser-observed, unverified identifiers. Prefer stable opaque IDs. Email is supported as User ID when the site's privacy policy and consent choices permit sending it to Switchfrog. For initial SPA identity readiness, emit an application-ready custom event after the authenticated shell and identity are ready. In-place logout, user switching, account switching, reset, and session rotation are unsupported.

Set GTM Additional Consent Checks according to the site's policy. If you set default consent, do so on **Consent Initialization** before the Switchfrog tag can fire. The Switchfrog tag itself must never use **Initialization**.

The template requests only these permissions:

- `access_globals` execute access to `Switchfrog.init`.
- `inject_script` access to `https://api.switchfrog.com/sdk/v1.js`.

It requests no DOM, data-layer, cookie, network-fetch, template-storage, or global read/write permissions.

Manual imports do not receive Gallery updates. Gallery publication is authorized, but Switchfrog is not yet claimed as listed in the [Community Template Gallery](https://developers.google.com/tag-platform/tag-manager/templates/gallery).

<details>
<summary>Have an agent install this for you</summary>

```text
Install Switchfrog using https://github.com/switchfrog/switchfrog-gtm-template and official Google Tag Manager documentation. Inspect the application and GTM Web container for existing variables that expose browser-observed IDs for the current signed-in user and for the current account, organization, workspace, or tenant. Reuse those variables and an existing authenticated or identity-ready trigger when they are reliable. If either variable is missing, add the documented switchfrog_identity_ready data-layer push and create only the missing Data Layer Variables. Map the variables to the Switchfrog User ID and Account ID fields. Prefer stable opaque IDs; email is supported as User ID when the site's privacy policy and consent choices permit it. Preserve the site's consent and Content Security Policy. Use only a user-controlled signed-in session. Verify the tag in Tag Assistant and confirm attributed Switchfrog activity. Stop before accepting legal terms, changing the Community Template Gallery submission, or publishing a production container.
```
</details>

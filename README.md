# Install Switchfrog with Google Tag Manager

This template loads Switchfrog through a Google Tag Manager (GTM) Web container. Manual import is available now; a Community Template Gallery listing is pending.

## Get your publishable key

1. Sign up at [switchfrog.com](https://switchfrog.com) and complete onboarding.
2. Create a Site if onboarding asks, using the website where Switchfrog should run.
3. In the Site's **Install** screen, choose **Google Tag Manager** and copy the publishable key.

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

7. Create a tag.
8. Choose **Switchfrog**.
9. Enter the publishable key.
10. Leave **User ID** and **Account ID** blank for the basic setup.

![GTM Switchfrog tag editor showing the example key field, blank User ID and Account ID fields, and All Pages trigger](docs/images/03-configure-tag.png)

11. Choose a trigger. Use **Page View - All Pages** only when that GTM container and page scope are already the authenticated product surface where Switchfrog should always run. Otherwise, use an application-emitted custom event after the authenticated shell and identity are ready. Never use **Initialization**.
12. Save the tag.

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

**User ID** and **Account ID** are optional, unverified, opaque identifiers. Never use direct personal data such as an email address. For SPA identity changes, emit an application-ready custom event after the authenticated shell and identity are ready.

Set GTM Additional Consent Checks according to the site's policy. If you set default consent, do so on **Consent Initialization** before the Switchfrog tag can fire. The Switchfrog tag itself must never use **Initialization**.

The template requests only these permissions:

- `access_globals` execute access to `Switchfrog.init`.
- `inject_script` access to `https://api.switchfrog.com/sdk/v1.js`.

It requests no DOM, data-layer, cookie, network-fetch, template-storage, or global read/write permissions.

Manual imports do not receive Gallery updates. Gallery publication is authorized, but Switchfrog is not yet claimed as listed in the [Community Template Gallery](https://developers.google.com/tag-platform/tag-manager/templates/gallery).

<details>
<summary>Have an agent install this for you</summary>

```text
Use the current repository and official Google Tag Manager documentation. Sign in only through a user-controlled session. Install the checked-in template in a GTM Web container, leaving User ID and Account ID blank unless the user supplies approved opaque identifiers. Preserve the site's consent policy. Do not use Initialization for the Switchfrog tag. Verify both Tag Assistant (Switchfrog appears under Tags Fired) and accepted Switchfrog activity. Stop before accepting legal terms, submitting to the Community Template Gallery, or publishing a production container.
```
</details>

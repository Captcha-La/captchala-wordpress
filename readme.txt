=== CaptchaLa ===
Contributors: captchala
Tags: captcha, anti-spam, bot-protection, spam-protection, security
Requires at least: 6.0
Tested up to: 7.1
Requires PHP: 8.0
Stable tag: 1.0.1
License: GPLv2 or later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

Smart privacy-first CAPTCHA for WordPress, WooCommerce, and 14+ form plugins. Mandatory server-token anti-replay.

== Description ==

**Homepage:** [https://captcha.la/](https://captcha.la/) · **Dashboard:** [https://dash.captcha.la/](https://dash.captcha.la/) · **Pricing:** [https://captcha.la/pricing](https://captcha.la/pricing)

**CaptchaLa** is a privacy-first CAPTCHA and anti-spam service. This plugin is the official WordPress integration — it ships built-in protection for WordPress core forms, WooCommerce, and the most popular third-party form plugins, with one mandatory mode: server-issued tokens that can't be replayed.

= Why CaptchaLa? =

* **Privacy-first.** No personal-data harvesting, no behavioural ad signals, no tracking.
* **Stronger token contract.** Every page render issues a server-side `sct_` token bound to action + IP; the browser only ever ships back a single-use `pt_` token. Replays, action mismatches, and IP changes are rejected at the SDK boundary.
* **Free tier** for small sites. Paid plans for high-volume traffic and the optional content-moderation add-on.
* **No hand-coded image CAPTCHAs.** The challenge is solved entirely by the CaptchaLa service — this plugin is thin glue.
* **Auto-detected form integrations.** Drop the plugin in and the settings page lights up with the form plugins it found on your site.

= Built-in protection points =

* WordPress core: login, registration, lost-password, comments
* WooCommerce: classic + block checkout, pay-for-order, account creation, my-account login / register / lost-password
* Third-party form plugins (auto-detected): Contact Form 7, WPForms, Gravity Forms, Forminator, Formidable Forms, Fluent Forms, Elementor Pro Forms, Divi Builder forms, BuddyPress, bbPress, Ultimate Member, MemberPress, Easy Digital Downloads, MailPoet

More integrations land in v1.1. See [https://captcha.la/integrations/wordpress](https://captcha.la/integrations/wordpress) for the full target list.

== Installation ==

1. Upload the `captchala` directory to `/wp-content/plugins/`, or install via the WordPress plugin browser.
2. Activate the plugin.
3. Sign up at [https://dash.captcha.la/](https://dash.captcha.la/) and copy your **App Key** and **App Secret**.
4. Open **Settings → CaptchaLa**, paste the keys, click **Test connection**, and save.
5. Toggle the integrations you want protected.

== Frequently Asked Questions ==

= Is CaptchaLa free? =

A free tier covers small sites. High-volume traffic and content-moderation features require a paid plan — see [https://captcha.la/pricing](https://captcha.la/pricing).

= Do I need to install the SDK separately? =

No. The PHP SDK is bundled in the plugin's `vendor/` directory by the build pipeline, so you don't need Composer.

= Does it work with my form plugin? =

CaptchaLa ships first-class integrations for the 14 most-used form plugins on wordpress.org. See [https://captcha.la/integrations/wordpress](https://captcha.la/integrations/wordpress) for the full list and the v1.1 roadmap.

= Does it work with WooCommerce Block Checkout? =

Yes. The Checkout integration covers both the classic shortcode-based checkout and the new block-based checkout.

= Will it block logged-in admins? =

No. By default the plugin skips CAPTCHA for users with `manage_options` or `edit_others_posts`. The toggle is on the settings page.

= How does the server_token flow work? =

On every page render the plugin issues a one-shot `sct_` token from your CaptchaLa account, scoped to the action (login / register / checkout / …). The browser SDK exchanges that token for a `pt_` token after the human challenge passes. The plugin validates the `pt_` token server-side on form submit. Replayed tokens and tokens solved for a different action are rejected.

== External services ==

This plugin connects to the CaptchaLa service ([https://captcha.la](https://captcha.la)), operated by CaptchaLa, to tell humans from bots. It does not work without it.

* When a protected form is shown, the plugin issues a one-time server token on your server with your App Key and App Secret. The form action (for example `login`) and the visitor's IP address are sent with this request.
* In the visitor's browser, the CaptchaLa widget loads from the CaptchaLa service and sends the visitor's challenge interaction to it.
* When a protected form is submitted, the plugin validates the visitor's pass token on your server, sending the pass token with your App Key and App Secret to the CaptchaLa service.

Terms of service: [https://captcha.la/terms](https://captcha.la/terms) · Privacy policy: [https://captcha.la/privacy](https://captcha.la/privacy)

== Screenshots ==

1. Settings page — credentials section with "Test connection" button.
2. Settings page — integration toggles auto-detected from your install.
3. WordPress login form with the CaptchaLa widget rendered.
4. WooCommerce checkout with the CaptchaLa widget above the Place Order button.

== Changelog ==

= 1.0.1 =
* The CAPTCHA token is checked on the server once per form submission; a missing or invalid token is rejected with a readable message.
* WooCommerce: my-account login and register, classic and block checkout work with the widget; each form is checked once.
* The widget keeps the clicked submit button, so forms that depend on it submit normally.
* Bundles CaptchaLa PHP SDK 1.2.9.
* Tested up to WordPress 7.1.

= 1.0.0 =
* Initial release.
* WordPress core: login, register, lost-password, comment.
* WooCommerce: checkout (classic + block), pay-for-order, account creation, login, register, lost-password.
* Third-party: Contact Form 7, WPForms, Gravity Forms, Forminator, Formidable, Fluent Forms, Elementor Pro Forms, Divi, BuddyPress, bbPress, Ultimate Member, MemberPress, Easy Digital Downloads, MailPoet.

== Upgrade Notice ==

= 1.0.1 =
Recommended update: server-side verification on all protected forms and WooCommerce fixes.

= 1.0.0 =
First public release.

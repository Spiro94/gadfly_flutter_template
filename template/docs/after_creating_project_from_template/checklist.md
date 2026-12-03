# Checklist

If you just created a project from the [gadfly_flutter_template](https://github.com/gadfly361/gadfly_flutter_template), then you still have a few manual things to do before the project is ready.

## Step 0: Make sure your computer's setup is ready for development

See [docs/developer_setup/prerequisites.md](http://localhost:8000/developer_setup/prerequisites.html).

## Step 1: Update production supabase

### Create supabase project

Make a new project in supabase

Go to [Supabase.com](https://supabase.com) and create a new project.

### Update your site_url and redirect_urls

If you only have a mobile application, then you can change your site URL to be a deep link to your application like this:

![Supabase site url](images/supabase_site_url.png?raw=true)

If you have an application and a website, then you'd want your site url to be your website, and then add the deep link to your application as an additional redirect url.

### Link your local supabase project with your production account

Sign in to Supabase:

```sh
supabase login
# Follow prompt to sign in
```

Link your supabase project:

```sh
supabase link
# Select your project from list
```

## Step 2: Update your app's configuration file

Go to `app/lib/configurations/*.dart` and replace all the `CHANGE_ME` texts
with your credentials.

For the **production** build use these:

### Supabase Credentials

![Supabase credentials](images/supabase_credentials.png?raw=true)

### Legal pages

Sign-up requires accepting the terms of use and privacy policy. Point
`termsUrl` and `privacyUrl` in `app/lib/shared/util/legal.dart` at your hosted
pages, and bump `termsVersion` / `privacyVersion` whenever they change
materially. The accepted versions are stored in `legal_acceptances`, which
outlives account deletion as proof of consent.

### Sentry Credentials

![Sentry DSN](images/sentry_dsn.png?raw=true)

![Sentry environment](images/sentry_environment.png?raw=true)

### SMTP Server Credentials

You will need to set up an SMTP server with supabase. For example, you can use [mailersend](https://mailersend.com).

![MailerSend SMTP](images/mailersend.png?raw=true)

![Supabase SMTP](images/supabase_smtp.png?raw=true)

## Step 3: android directory

### Deep links on android

Update `app/android/app/src/main/AndroidManifest.xml` to include the following:

```xml
<manifest ...>
  <!-- ... other tags -->
  <application ...>
    <activity ...>
      <!-- ... other tags -->

      <!-- Add this intent-filter for Deep Links -->
      <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <!-- Accepts URIs that begin with YOUR_SCHEME://YOUR_HOST -->
        <!-- CHANGE_ME: change scheme before going to production -->
        <data
          android:scheme="com.gadfly361.gadflyfluttertemplate.deep"
          android:host="deeplink-callback" />
      </intent-filter>

    </activity>
  </application>
</manifest>
```

### Release signing on android

Release builds fall back to the **debug** keys until you create a keystore, so
do this before publishing:

1. Create an upload keystore (see the
   [Flutter docs](https://docs.flutter.dev/deployment/android#sign-the-app)):

   ```sh
   keytool -genkey -v -keystore ~/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `app/android/key.properties` (it is gitignored — never commit it):

   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=<path-to>/upload-keystore.jks
   ```

`app/android/app/build.gradle` will pick it up automatically and sign release
builds with it.

## Step 4: iOS directory

### Deep links in iOS

Update `app/ios/Runner/Info.plist` to include the following:

```xml
<!-- ... other tags -->
<plist>
<dict>
  <!-- ... other tags -->

  <!-- Add this array for Deep Links -->
  <key>CFBundleURLTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeRole</key>
      <string>Editor</string>
      <key>CFBundleURLSchemes</key>
      <array>
      <!-- CHANGE_ME before going to production -->
        <string>com.gadfly361.gadflyfluttertemplate.deep</string>
      </array>
    </dict>
  </array>
  <!-- ... other tags -->
</dict>
</plist>
```

### iOS release settings

- `create_app.sh` sets `ITSAppUsesNonExemptEncryption` to `false` in
  `Info.plist`, because the app only uses HTTPS. If you add custom
  encryption, revisit this.
- Use Swift Package Manager instead of CocoaPods:
  `fvm flutter config --enable-swift-package-manager`. If an
  `app/ios/Podfile` shows up, it's off.
- Set your `DEVELOPMENT_TEAM` in Xcode before archiving.

## Step 5: Supabase directory

### Deep links in supabase

Update the redirect links in `supabase/config.toml` under the `[auth]` section:

```toml
site_url = "env(SITE_URL_HTTP)"
# A list of *exact* URLs that auth providers are permitted to redirect to post authentication.
additional_redirect_urls = [
  # For Web (catch all)
  "env(SITE_URL_HTTPS)",
  # For Mobile (needs to be individually specified)
  "com.gadfly361.gadflyfluttertemplate.deep://deeplink-callback/#/deep/reset-password/",
  "com.gadfly361.gadflyfluttertemplate.deep://deeplink-callback/#/deep/verify-email/",
  # Supabase Auth drops the fragment when matching, so the entries above never match
  "com.gadfly361.gadflyfluttertemplate.deep://deeplink-callback/**",
]
```

Add the same `deeplink-callback/**` wildcard to the production project's
redirect URLs (Authentication → URL Configuration).

Require email confirmation after signup under the `[auth.email] section:

```toml
enable_confirmations = true
```

### Enable Row Level Security (RLS) on every table

Every table in the `public` schema is reachable with the anon key that ships
inside your app. Enable RLS on **every** table you create and add explicit
policies — see `supabase/migrations/20260611000000_rls_policies_example.sql`
for an owner-only example you can copy:

```sql
ALTER TABLE public.your_table ENABLE ROW LEVEL SECURITY;
```

Also double-check in the Supabase dashboard (Database → Tables) that no table
shows the "RLS disabled" warning before going to production.

## Step 6: misc cleanup

### Deep links cleanup

Finally, do a search and replace for `com.gadfly361.gadflyfluttertemplate.deep"` and replace it
with the name of your project. For example `com.my-company.my-application-name.deep` (in
kebab-case).

*Note: make sure to exclude the `docs/` directory in your search and replace. Otherwise it will update this file as well.

### Add your local ip address to `.env` file and source from `.envrc`

Create a `.env` file and add the following to `.env`, but replace the ip address with your own:

```env
# Used in `.vscode/launch.json `
export SITE_HOST="192.168.0.00"

# Used in `supabase/config.toml`
export SITE_URL_HTTP="http://$SITE_HOST:3000"
export SITE_URL_HTTPS="https://$SITE_HOST:3000"

# Used in `supabase/functions/`
export EDGE_FUNCTION_SECRET="my-edge-function-secret" # needs to match `supabase/seed.sql`
```

**Note**: The reason we have both a `.env` file and `.envrc` file is because supabase's `config.toml` file expects environment variables in `.env`, while direnv expects environment variables in `.envrc`. So we have decided to define our environment variables in `.env` and source them from `.envrc`. As a consequence, we are only ignoring `.env` from version control.

_Reminder, be sure to download the [VSCode direnv extension](https://marketplace.visualstudio.com/items?itemName=mkhl.direnv)._

# Signing the Android app

Three keys are involved:

| Key | Who holds it | For |
|---|---|---|
| Test key | The repository's secret `TEST_KEYSTORE_BASE64` | Builds from CI that install over each other |
| Upload key | The owner only | Proves to Google that an upload comes from the owner |
| Play signing key | Google | Signs what people install |

Losing the upload key is not the end: the owner can ask Google for a new one.

## Make the upload key

No Java needed on your computer. Open
[Google Cloud Shell](https://shell.cloud.google.com), a terminal in the browser,
signed in with your own account, and paste:

```bash
keytool -genkeypair -v -keystore upload.jks -alias upload \
  -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Between Prayers"
```

It asks for a password twice and shows nothing while you type. Choose a long one
and save it in a password manager. Then:

```bash
base64 -w0 upload.jks > upload.txt && cloudshell download upload.jks && cloudshell download upload.txt
```

On GitHub: Settings, Secrets and variables, Actions, New repository secret.

| Name | Value |
|---|---|
| `UPLOAD_KEYSTORE_BASE64` | Everything in `upload.txt` |
| `UPLOAD_KEYSTORE_PASSWORD` | The password |

Keep `upload.jks` somewhere safe, such as a private drive. Then delete
`upload.txt` from the computer, and both files from Cloud Shell:
`rm upload.jks upload.txt`. Never put the key or its password in the repository,
a chat or an email.

## Tell Firebase about Google's key

After the first upload: Play Console, Test and release, App integrity, App
signing. Copy the SHA-1 under "App signing key certificate". It is public.

1. Firebase, Project settings, Between Prayers Android, Add fingerprint.
2. Google Cloud, APIs and services, Credentials, the Android key: add
   `com.abdelrahmannazeh.betweenprayers` with the same SHA-1.

Without both, Google sign-in and backup fail in the app from Play.

## Build on your own computer

Put `storeFile`, `storePassword`, `keyAlias=upload` and `keyPassword` in
`android/key.properties`, which Git ignores, then run
`flutter build appbundle --release`.

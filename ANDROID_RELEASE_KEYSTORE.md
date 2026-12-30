# Android Release Keystore

The repository includes a manual-only workflow named **Generate Encrypted Android Release Keystore**.

## One-time setup

1. Generate an RSA private key and matching public key on a trusted device. Keep the private key offline and never upload or commit it.

~~~sh
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out keystore-private.pem
openssl pkey -in keystore-private.pem -pubout -out keystore-public.pem
~~~

2. In GitHub, open **Settings → Secrets and variables → Actions → Variables**.
3. Create a repository variable named KEYSTORE_ENCRYPTION_PUBLIC_KEY and paste the complete contents of keystore-public.pem.
4. Open **Actions → Generate Encrypted Android Release Keystore → Run workflow**.
5. Download the encrypted-android-release-keystore artifact and keep a backup.

## Decrypt on a trusted device

Extract the downloaded archive, then run:

~~~sh
tar -xzf encrypted-release-keystore.tar.gz
openssl pkeyutl -decrypt -inkey keystore-private.pem -in aes-key.enc -out aes-key.txt -pkeyopt rsa_padding_mode:oaep -pkeyopt rsa_oaep_md:sha256
openssl enc -d -aes-256-cbc -pbkdf2 -in release-signing.jks.enc -out release-signing.jks -pass file:aes-key.txt
openssl enc -d -aes-256-cbc -pbkdf2 -in release-store-password.txt.enc -out release-store-password.txt -pass file:aes-key.txt
~~~

The decrypted password file contains the keystore password. Keep it private. Delete temporary decrypted files from shared devices after creating a secure offline backup.

## Critical signing-key rules

- Generate the release keystore once and preserve the original encrypted bundle, RSA private key and decrypted signing backup in separate secure locations.
- Do not rerun the generation workflow to replace a key already used to sign a release. A different keystore cannot sign updates as the same Android app identity.
- The artifact contains encrypted files only. The repository variable holds a public key, not the private decryption key.
- This workflow creates a signing keystore; it does not yet connect that keystore to the APK/AAB build workflow.
- Never place the keystore, its password, or the RSA private key in the public repository, application assets, source code or build logs.

#!/usr/bin/env node
/**
 * Registers Bundle ID + In-App Purchase capability and creates an App Store
 * provisioning profile for QuietScreen using the existing distribution certificate.
 * Zero cost, uses ASC API key only.
 *
 * Requires: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_PATH, ASC_CERTIFICATE_ID,
 *           CERT_P12_PATH, CERT_PASSWORD
 * Run with NODE_PATH pointing to a directory containing @expo/apple-utils.
 */
const fs = require('node:fs');
const path = require('node:path');
const {
  Token,
  BundleId,
  BundleIdPlatform,
  CapabilityType,
  CapabilityTypeOption,
  Profile,
  ProfileType,
} = require('@expo/apple-utils');

const BUNDLE_ID = process.env.APP_BUNDLE_ID || 'com.quietscreen.ios';
const CERT_ID = process.env.ASC_CERTIFICATE_ID;

async function main() {
  const token = new Token({
    key: fs.readFileSync(process.env.ASC_KEY_PATH, 'utf8'),
    issuerId: process.env.ASC_ISSUER_ID,
    keyId: process.env.ASC_KEY_ID,
  });
  const context = { token };

  let bundle = await BundleId.findAsync(context, { identifier: BUNDLE_ID });
  if (!bundle) {
    console.log('Registering Bundle ID', BUNDLE_ID);
    bundle = await BundleId.createAsync(context, {
      identifier: BUNDLE_ID,
      name: 'QuietScreen',
      platform: BundleIdPlatform.IOS,
    });
  }
  console.log('Bundle ID:', bundle.id, bundle.attributes.identifier);

  await bundle.updateBundleIdCapabilitiesWithTokenAsync([
    { capabilityType: CapabilityType.IN_APP_PURCHASE, option: CapabilityTypeOption.ON },
  ]);
  const caps = await bundle.getBundleIdCapabilitiesAsync();
  console.log('Capabilities:', caps.map((c) => c.attributes?.capabilityType).join(', '));

  if (!CERT_ID) throw new Error('ASC_CERTIFICATE_ID is required (existing iOS Distribution certificate ID)');

  const profile = await Profile.createAsync(context, {
    name: `QuietScreen App Store ${Date.now().toString(36)}`,
    bundleId: bundle.id,
    certificates: [CERT_ID],
    devices: [],
    profileType: ProfileType.IOS_APP_STORE,
  });
  const info = await Profile.infoAsync(context, { id: profile.id });
  const content = info.attributes?.profileContent || profile.attributes?.profileContent;
  if (!content) throw new Error('profileContent missing');
  const profileBuf = Buffer.from(content, 'base64');
  const outDir = path.join(__dirname, '..', 'build');
  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(path.join(outDir, 'profile.mobileprovision'), profileBuf);
  console.log('Profile:', profile.id, info.attributes?.profileState, info.attributes?.name, 'bytes', profileBuf.length);
  console.log('CERT_P12_BASE64=' + fs.readFileSync(process.env.CERT_P12_PATH).toString('base64'));
  console.log('PROFILE_BASE64=' + profileBuf.toString('base64'));
  console.log('ASC_KEY_BASE64=' + fs.readFileSync(process.env.ASC_KEY_PATH).toString('base64'));
  console.log('CERT_PASSWORD=' + process.env.CERT_PASSWORD);
  console.log('KEYCHAIN_PASS=quietscreen-ci-2026');
}

main().catch((e) => {
  console.error('ERROR:', e.message);
  if (e.body) console.error(JSON.stringify(e.body, null, 2));
  process.exit(1);
});

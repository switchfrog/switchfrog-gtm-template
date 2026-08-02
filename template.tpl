___TERMS_OF_SERVICE___
By creating or modifying this file you agree to Google Tag Manager's Community Template Gallery Developer Terms of Service available at https://developers.google.com/tag-manager/gallery-tos (or such other URL as Google may provide), as modified from time to time.

___INFO___
{
  "type": "TAG",
  "id": "cvt_switchfrog",
  "version": 1,
  "categories": ["ANALYTICS"],
  "displayName": "Switchfrog",
  "description": "Loads the Switchfrog browser SDK for a project publishable key.",
  "containerContexts": ["WEB"]
}

___TEMPLATE_PARAMETERS___
[
  {
    "type": "TEXT",
    "name": "publishableKey",
    "displayName": "Publishable key",
    "simpleValueType": true,
    "alwaysInSummary": true,
    "valueValidators": [{ "type": "NON_EMPTY" }]
  },
  {
    "type": "TEXT",
    "name": "userId",
    "displayName": "User ID",
    "simpleValueType": true,
    "help": "Recommended. Choose a GTM variable that resolves to the current user's stable ID. Prefer an opaque internal ID; email is supported when your privacy policy and consent allow it."
  },
  {
    "type": "TEXT",
    "name": "accountId",
    "displayName": "Account ID",
    "simpleValueType": true,
    "help": "Recommended. Choose a GTM variable that resolves to the current account, organization, workspace, or tenant ID."
  }
]

___SANDBOXED_JS_FOR_WEB_TEMPLATE___
const injectScript = require('injectScript');
const callInWindow = require('callInWindow');
const makeString = require('makeString');
const queryPermission = require('queryPermission');

const sdkUrl = 'https://api.switchfrog.com/sdk/v1.js';
const sdkCacheToken = 'switchfrog-sdk-v1';
const publishableKeyAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';

function trimmed(value) {
  return makeString(value || '').trim();
}

function fail() {
  data.gtmOnFailure();
}

function isSafePublishableKey(value) {
  if (value.indexOf('sf_pk_') !== 0 || value.length <= 6) {
    return false;
  }

  for (let index = 6; index < value.length; index++) {
    if (publishableKeyAlphabet.indexOf(value.charAt(index)) === -1) {
      return false;
    }
  }

  return true;
}

function identityValue(value) {
  const rawValue = value === null || value === undefined ? '' : makeString(value);
  return rawValue.trim() ? rawValue : null;
}

function injectSdk(identity) {
  injectScript(sdkUrl, function() {
    const client = callInWindow('Switchfrog.init', publishableKey);
    const method = identity === null ? 'start' : 'identify';

    if (!client || typeof client[method] !== 'function') {
      fail();
      return;
    }

    identity === null ? client.start() : client.identify(identity);
    data.gtmOnSuccess();
  }, data.gtmOnFailure, sdkCacheToken);
}

const publishableKey = trimmed(data.publishableKey);
const userId = identityValue(data.userId);
const accountId = identityValue(data.accountId);
const identity = userId === null && accountId === null ? null : {
  userId: userId,
  accountId: accountId,
};

if (!isSafePublishableKey(publishableKey)) {
  fail();
  return;
}

if (!queryPermission('access_globals', 'execute', 'Switchfrog.init')) {
  fail();
  return;
}

if (!queryPermission('inject_script', sdkUrl)) {
  fail();
  return;
}

injectSdk(identity);

___WEB_PERMISSIONS___
[
  {
    "instance": {
      "key": { "publicId": "access_globals", "versionId": "1" },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "key" },
                  { "type": 1, "string": "read" },
                  { "type": 1, "string": "write" },
                  { "type": 1, "string": "execute" }
                ],
                "mapValue": [
                  { "type": 1, "string": "Switchfrog.init" },
                  { "type": 8, "boolean": false },
                  { "type": 8, "boolean": false },
                  { "type": 8, "boolean": true }
                ]
              }
            ]
          }
        }
      ]
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": { "publicId": "inject_script", "versionId": "1" },
      "param": [
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [{ "type": 1, "string": "https://api.switchfrog.com/sdk/v1.js" }]
          }
        }
      ]
    },
    "isRequired": true
  }
]

___TESTS___
scenarios:
- name: Rejects a blank publishable key
  code: |-
    runCode({
      publishableKey: ' ',
    });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
    assertApi('injectScript').wasNotCalled();
- name: Rejects an unsafe publishable key
  code: |-
    runCode({
      publishableKey: 'sf_pk_unsafe<script',
    });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
    assertApi('injectScript').wasNotCalled();
- name: Starts the scoped client without identity
  code: |-
    let startCalls = 0;
    mock('callInWindow', () => ({
      start: () => startCalls++,
    }));
    mock('injectScript', (url, onSuccess) => onSuccess());
    runCode({
      publishableKey: ' sf_pk_example ',
    });
    assertApi('callInWindow').wasCalledWith('Switchfrog.init', 'sf_pk_example');
    assertThat(startCalls).isEqualTo(1);
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Identifies the scoped client with identity
  code: |-
    let identifyPayload;
    mock('callInWindow', () => ({
      identify: (payload) => identifyPayload = payload,
    }));
    mock('injectScript', (url, onSuccess) => onSuccess());
    runCode({
      publishableKey: 'sf_pk_example',
      userId: 'user-raw',
    });
    assertApi('callInWindow').wasCalledWith('Switchfrog.init', 'sf_pk_example');
    assertThat(identifyPayload).isEqualTo({ userId: 'user-raw', accountId: null });
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Requests scoped init execution permission
  code: |-
    mock('callInWindow', () => ({
      start: () => {},
    }));
    mock('injectScript', (url, onSuccess) => onSuccess());
    runCode({
      publishableKey: 'sf_pk_example',
    });
    assertApi('queryPermission').wasCalledWith(
      'access_globals',
      'execute',
      'Switchfrog.init',
    );
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Requests fixed SDK script injection permission
  code: |-
    mock('callInWindow', () => ({
      start: () => {},
    }));
    mock('injectScript', (url, onSuccess) => onSuccess());
    runCode({
      publishableKey: 'sf_pk_example',
    });
    assertApi('queryPermission').wasCalledWith(
      'inject_script',
      'https://api.switchfrog.com/sdk/v1.js',
    );
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Fails when script loading fails
  code: |-
    mock('injectScript', (url, onSuccess, onFailure) => onFailure());
    runCode({
      publishableKey: 'sf_pk_example',
    });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
- name: Fails when the selected client method is unavailable
  code: |-
    mock('callInWindow', () => ({}));
    mock('injectScript', (url, onSuccess) => onSuccess());
    runCode({
      publishableKey: 'sf_pk_example',
    });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
setup: ''

___NOTES___
User and account IDs are optional browser-observed identifiers. Map existing GTM variables when available; leaving both blank creates unattributed activity. Prefer stable opaque identifiers. Email is supported as User ID when the customer's privacy policy and consent allow it. Each tag execution initializes one project-scoped client, then initiates start without identity or identify with identity. Repeated executions for one project and executions for different projects are supported. Tag success reports initiation after SDK load, not server acceptance.

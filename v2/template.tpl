___TERMS_OF_SERVICE___
By creating or modifying this file you agree to Google Tag Manager's Community Template Gallery Developer Terms of Service available at https://developers.google.com/tag-manager/gallery-tos (or such other URL as Google may provide), as modified from time to time.

___INFO___
{
  "type": "TAG",
  "id": "cvt_switchfrog_v2",
  "version": 1,
  "categories": ["ANALYTICS"],
  "displayName": "Switchfrog SDK v2",
  "description": "Loads the Switchfrog browser SDK for a project publishable key.",
  "containerContexts": ["WEB"]
}

___TEMPLATE_PARAMETERS___
[
  {
    "type": "SELECT",
    "name": "tagType",
    "displayName": "Tag type",
    "simpleValueType": true,
    "alwaysInSummary": true,
    "defaultValue": "start",
    "selectItems": [
      {
        "value": "start",
        "displayValue": "Start collection"
      },
      {
        "value": "stop",
        "displayValue": "Stop collection"
      }
    ],
    "help": "Start collection loads the SDK, initializes it on first use and starts or resumes collection. Stop collection stops collection on this page and never loads the SDK. GTM consent settings decide when each tag fires: require analytics_storage on Start collection and identity tags."
  },
  {
    "type": "TEXT",
    "name": "publishableKey",
    "displayName": "Publishable key",
    "simpleValueType": true,
    "alwaysInSummary": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ],
    "enablingConditions": [
      {
        "paramName": "tagType",
        "paramValue": "start",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "SELECT",
    "name": "identityAction",
    "displayName": "Identity action",
    "simpleValueType": true,
    "defaultValue": "none",
    "selectItems": [
      {
        "value": "none",
        "displayValue": "Leave identity unchanged"
      },
      {
        "value": "setIdentity",
        "displayValue": "Set the current user or account"
      },
      {
        "value": "resetIdentity",
        "displayValue": "Sign out, keeping the Session"
      },
      {
        "value": "resetSession",
        "displayValue": "Sign out and begin a new Session"
      }
    ],
    "help": "Choose an explicit action when your application knows its current auth state. Use resetSession only for an application sign-out, never for an anonymous page load.",
    "enablingConditions": [
      {
        "paramName": "tagType",
        "paramValue": "start",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "userId",
    "displayName": "User ID",
    "simpleValueType": true,
    "help": "Required for Set identity. Map the current user's stable ID. Choose the sign-out action when the user signs out.",
    "enablingConditions": [
      {
        "paramName": "tagType",
        "paramValue": "start",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "accountId",
    "displayName": "Account ID",
    "simpleValueType": true,
    "help": "Used only by Set identity. Map the current account, organization, workspace, or tenant. A blank value is omitted. With a User ID, a blank Account ID clears the workspace.",
    "enablingConditions": [
      {
        "paramName": "tagType",
        "paramValue": "start",
        "type": "EQUALS"
      }
    ]
  }
]

___SANDBOXED_JS_FOR_WEB_TEMPLATE___
const injectScript = require('injectScript');
const callInWindow = require('callInWindow');
const copyFromWindow = require('copyFromWindow');
const makeString = require('makeString');
const queryPermission = require('queryPermission');
const storage = require('templateStorage');

const sdkUrl = 'https://api.switchfrog.com/sdk/v2.js';
const sdkCacheToken = 'switchfrog-sdk-v2';
const publishableKeyAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';

function trimmed(value) {
  return value === null || value === undefined ? '' : makeString(value).trim();
}
function isSafePublishableKey(value) {
  if (value.indexOf('sf_pk_') !== 0 || value.length <= 6) return false;
  for (let index = 6; index < value.length; index++) {
    if (publishableKeyAlphabet.indexOf(value.charAt(index)) === -1) return false;
  }
  return true;
}
let finished = false;
function success() {
  if (!finished) { finished = true; data.gtmOnSuccess(); }
}
function failure() {
  if (!finished) { finished = true; data.gtmOnFailure(); }
}

const tagType = data.tagType || 'start';
if (tagType !== 'start' && tagType !== 'stop') {
  failure();
  return;
}
if (!queryPermission('access_template_storage')) { failure(); return; }
const stopGeneration = storage.getItem('stopGeneration') || 0;
if (tagType === 'stop') {
  storage.setItem('stopGeneration', stopGeneration + 1);
  if (!queryPermission('access_globals', 'read', '__switchfrogGtm.major') ||
      !queryPermission('access_globals', 'execute', 'Switchfrog.stop')) {
    failure();
    return;
  }
  // Stop never loads the SDK. Without the v2 SDK on the page there is nothing to stop.
  if (copyFromWindow('__switchfrogGtm.major') === 2) callInWindow('Switchfrog.stop');
  success();
  return;
}

const publishableKey = trimmed(data.publishableKey);
const action = data.identityAction || 'none';
const userId = trimmed(data.userId);
const accountId = trimmed(data.accountId);
const identity = {userId: userId};
if (accountId) identity.accountId = accountId;
if (!isSafePublishableKey(publishableKey) ||
    (action !== 'none' && action !== 'setIdentity' &&
     action !== 'resetIdentity' && action !== 'resetSession') ||
    (action === 'setIdentity' && !userId)) {
  failure();
  return;
}
if (!queryPermission('access_globals', 'execute', '__switchfrogGtm.init') ||
    !queryPermission('access_globals', 'read', '__switchfrogGtm.major') ||
    !queryPermission('inject_script', sdkUrl)) {
  failure();
  return;
}

function applyIdentity(client) {
  if (action === 'setIdentity') client.setIdentity(identity, success, failure);
  else if (action === 'resetIdentity') client.resetIdentity(success, failure);
  else if (action === 'resetSession') client.resetSession(success, failure);
  else success();
}
// The SDK keeps its first init, so each firing can call init. start() resumes after a stop.
function startCollection() {
  if (finished) return;
  if ((storage.getItem('stopGeneration') || 0) !== stopGeneration) { success(); return; }
  if (copyFromWindow('__switchfrogGtm.major') !== 2) { failure(); return; }
  let initFailed = false;
  const client = callInWindow('__switchfrogGtm.init', publishableKey, undefined, function() {
    initFailed = true;
    failure();
  }, 2);
  if (initFailed) return;
  if (!client || typeof client.start !== 'function' || typeof client.setIdentity !== 'function' ||
      typeof client.resetIdentity !== 'function' || typeof client.resetSession !== 'function') {
    failure();
    return;
  }
  if (client.start() !== true) { failure(); return; }
  applyIdentity(client);
}
const installedMajor = copyFromWindow('__switchfrogGtm.major');
if (installedMajor !== undefined && installedMajor !== 2) {
  failure();
  return;
}
injectScript(sdkUrl, startCollection, failure, sdkCacheToken);

___WEB_PERMISSIONS___
[
  {
    "instance": {
      "key": {
        "publicId": "access_globals",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "__switchfrogGtm.init"
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": true
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "__switchfrogGtm.major"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "Switchfrog.stop"
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": false
                  },
                  {
                    "type": 8,
                    "boolean": true
                  }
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
      "key": {
        "publicId": "inject_script",
        "versionId": "1"
      },
      "param": [
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "https://api.switchfrog.com/sdk/v2.js"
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
      "key": {
        "publicId": "access_template_storage",
        "versionId": "1"
      },
      "param": []
    },
    "isRequired": true
  }
]

___TESTS___
scenarios:
- name: Rejects a blank publishable key
  code: |-
    runCode({ publishableKey: ' ' });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('injectScript').wasNotCalled();
- name: Rejects an unsafe publishable key
  code: |-
    runCode({ publishableKey: 'sf_pk_bad<script' });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('injectScript').wasNotCalled();
- name: Rejects an unknown tag type
  code: |-
    runCode({ tagType: 'pause', publishableKey: 'sf_pk_example' });
    assertApi('gtmOnFailure').wasCalled();
    assertApi('injectScript').wasNotCalled();
    assertApi('callInWindow').wasNotCalled();
- name: Starts collection without an identity action
  code: |-
    let starts = 0;
    let identityCalls = 0;
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => ({
      start: () => { starts++; return true; },
      setIdentity: () => { identityCalls++; },
      resetIdentity: () => { identityCalls++; },
      resetSession: () => { identityCalls++; },
    }));
    mock('injectScript', (url, complete) => complete());
    runCode({ publishableKey: ' sf_pk_example ' });
    assertThat(starts).isEqualTo(1);
    assertThat(identityCalls).isEqualTo(0);
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Sets identity only on an explicit action
  code: |-
    let identity;
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => ({
      start: () => true,
      setIdentity: (value, complete) => { identity = value; complete(false); },
      resetIdentity: () => {},
      resetSession: () => {},
    }));
    mock('injectScript', (url, complete) => complete());
    runCode({ publishableKey: 'sf_pk_example', identityAction: 'setIdentity', userId: 'user' });
    assertThat(identity).isEqualTo({ userId: 'user' });
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: Signs out only on an explicit action
  code: |-
    let resetCalls = 0;
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => ({
      start: () => true,
      setIdentity: () => {},
      resetIdentity: (complete) => { resetCalls++; complete(false); },
      resetSession: () => {},
    }));
    mock('injectScript', (url, complete) => complete());
    runCode({ publishableKey: 'sf_pk_example', identityAction: 'resetIdentity' });
    assertThat(resetCalls).isEqualTo(1);
    assertApi('gtmOnSuccess').wasCalled();
- name: Cuts the Session only on an explicit application sign-out
  code: |-
    let resetCalls = 0;
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => ({
      start: () => true,
      setIdentity: () => {},
      resetIdentity: () => {},
      resetSession: (complete) => { resetCalls++; complete(false); },
    }));
    mock('injectScript', (url, complete) => complete());
    runCode({ publishableKey: 'sf_pk_example', identityAction: 'resetSession' });
    assertThat(resetCalls).isEqualTo(1);
    assertApi('gtmOnSuccess').wasCalled();
- name: Stops collection when the SDK is on the page
  code: |-
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => undefined);
    runCode({ tagType: 'stop' });
    assertApi('callInWindow').wasCalledWith('Switchfrog.stop');
    assertApi('injectScript').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Stop never loads the SDK
  code: |-
    mock('copyFromWindow', () => undefined);
    runCode({ tagType: 'stop' });
    assertApi('callInWindow').wasNotCalled();
    assertApi('injectScript').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Rejects a frozen v1 bridge
  code: |-
    mock('copyFromWindow', () => 1);
    runCode({ publishableKey: 'sf_pk_example' });
    assertApi('callInWindow').wasNotCalled();
    assertApi('gtmOnFailure').wasCalled();
- name: Fails once when loading fails
  code: |-
    mock('copyFromWindow', () => 2);
    mock('injectScript', (url, complete, failure) => { failure(); failure(); });
    runCode({ publishableKey: 'sf_pk_example' });
    assertApi('callInWindow').wasNotCalled();
    assertApi('gtmOnFailure').wasCalled();
- name: Fails when the current facade is unavailable
  code: |-
    mock('copyFromWindow', () => 2);
    mock('callInWindow', () => ({}));
    mock('injectScript', (url, complete) => complete());
    runCode({ publishableKey: 'sf_pk_example' });
    assertApi('gtmOnFailure').wasCalled();
setup: ''

___NOTES___
This code-mode installation injects the keyless /sdk/v2.js loader. Use one Switchfrog installation per page. Start collection, the default tag type, loads the SDK, calls Switchfrog.init() with the publishable key on first use and then Switchfrog.start(). Repeat inits keep the first configuration, and a Start collection firing after Stop collection resumes collection. Stop collection calls Switchfrog.stop() when the SDK is on the page and never loads it. The template has no consent logic: GTM consent settings decide when each tag fires. Require analytics_storage on Start collection and identity tags, fire Start collection on the consent manager's consent event, and fire Stop collection when analytics consent is withdrawn. The default identity action leaves identity unchanged. Configure setIdentity when the application knows the current user or account. Blank identifiers are omitted. Use resetIdentity for a known sign-out. Use resetSession only at application sign-out when a new Session is wanted. For anonymous page loads, use the default identity action. A new Session begins without identity. Tags fired together each apply their own explicit action. The fixed loader cache token lets GTM share script injection across fires. Completion or expected cancellation settles a tag once.

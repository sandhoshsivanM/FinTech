# ADR 0009: Ask Khazana answers questions from tools that run on the device, through a relay that stores nothing

- **Status:** proposed (2026-11-15)

## Context
People want to ask questions about their money in plain words. For example:
"How much did I spend on food last month?" or "Which subscriptions went up?"

The usual way to build that is server-side RAG: embed every record, store the
vectors and search them on the server. That is ruled out here.
- **P2 and ADR 0006:** online records reach the server only as AES-256-GCM
  ciphertext. The server has no key, so it can't embed what it can't read.
- **Our own copy:** the store listing and in-app FAQ say the server cannot
  read balances, transactions or notes.
- **Traceable numbers:** insights are deterministic so that "every number is
  traceable to a real aggregate" (WealthOS plan §insights). A model that does
  arithmetic over raw rows would break that.

Readable data exists only on the user's devices.

## Decision
- **Retrieval is a set of read-only tools that run on the device.** They live
  in `@khazana/domain` (`src/assistant/`) and are pure functions over the
  decrypted store:
  - `spendByCategory`, `spendByMerchant`
  - `searchTransactions` (at most 25 rows)
  - `balances`, `recurring`, `safeToSpend`, `anomalies`, `budgetStatus`

  They reuse the existing insight and report code. Every figure in an answer
  is computed by this code, not by the model.
- **The model only picks the tools and writes the sentence.** The flow:
  1. The app sends the question and the tool schemas to the relay.
  2. Claude answers with tool calls.
  3. The app runs those tools locally and sends back only their results.
  4. This repeats until Claude writes the answer.

  Answers cite `record_id`s, and the app shows those transactions from the
  local store so the user can check each one.
- **Minimise what leaves the device.** Before a tool result is sent:
  - **Aliased:** account names ("Account A").
  - **Removed:** account and card numbers, UPI IDs, phone numbers and email
    addresses.
  - **Capped:** rows (25) and size (16 KB per result).
  - **Excluded:** notes and attachment text, unless the user turns on a
    separate "Include notes" switch.

  The raw ledger is never sent.
- **The Assistant service is a stateless relay** (`backend/services/Assistant`).
  - **Stores nothing:** no database, no queue, no cache of conversations. The
    app holds the conversation and sends it with each turn.
  - **Checks every request:**
    - The tool list must match the allow-listed schemas exactly, so a client
      can't add tools.
    - At most 8 model turns per question.
    - The `X-Khazana-Assistant-Consent` header must carry the current consent
      version (`Assistant:ConsentVersion`).
  - **Auth:** DPoP-bound tokens only (ADR 0004).
  - **Logs:** never request or response bodies. Only token counts, latency,
    the tool names called and the stop reason. The log-pattern CI test covers
    this service too.
- **Consent first, revocable everywhere.**
  - The first use shows exactly what will be shared, with a sample payload.
    The feature stays off until the user agrees.
  - The choice is an encrypted synced setting, so turning it off on one
    device turns it off on all of them.
  - When the consent text changes, the version changes, and the relay
    refuses old versions until the user agrees again.
- **Free first** (ADR 0003): `IAssistantModel`, selected by
  `Providers:Assistant`.
  - `Fake`: scripted tool calls for development and self-testing. Startup
    refuses it in Production.
  - `Disabled`: the default. The endpoint returns 503 and the app hides the
    feature.
  - `Anthropic`: Claude through the official C# SDK. Startup refuses it unless
    an API key is configured **and** `Providers:Assistant:ZdrConfirmed` is
    `true`, meaning a zero-data-retention agreement is in place with
    Anthropic, so the model provider keeps nothing either.
- **Its own rate limit.** A new gateway policy, `assistant`, allows 60 turns
  per user per hour. One question can take several turns, so the `costly`
  policy (10 an hour) would allow about one question an hour.
- **Online only** (ADR 0007). The offline app has no network and never
  bundles the assistant; a build check enforces this.

## What crosses which boundary
| Data | Device | Relay (memory only) | Model provider (ZDR) | Stored anywhere new |
|---|---|---|---|---|
| Full ledger, notes, attachments | yes | no | no | no |
| Question text | yes | yes | yes | no |
| Tool results (aggregates, ≤25 aliased rows) | yes | yes | yes | no |
| Account numbers, UPI, phone, email | yes | no | no | no |
| Token counts, latency, tool names | n/a | logged | n/a | logs only |

## Alternatives rejected
- **Server-side RAG with embeddings.** Needs readable data on the server,
  which breaks P2, ADR 0006 and the published copy.
- **Fully on-device model** (WebLLM, on-device mobile models). Nothing leaves
  the device, but answers are weak on small models, the downloads are several
  hundred MB, and it fails on older phones. Kept as a possible future
  `IAssistantModel` that runs on the client.
- **Templates only, no model.** Fits the no-LLM rule, but can't handle the
  phrasing real users type. The tools here are that template engine; the
  model only routes questions to them.
- **Vector search on the device for v1.** Lexical and fuzzy matching on
  merchant and category covers the v1 questions. Local embeddings are a later
  option and change nothing in this ADR.

## Consequences
- **The privacy statements change.** "The server cannot read your data" stays
  true for stored data. Text the user shares is a new, opt-in exception.
  - Copy to update: the store listing, the online FAQ and privacy bullets, the
    privacy page and the legal copy. "The only network traffic is with the
    Khazana server" also stops being true.
  - These change **in the same PR as the feature**, as `onlineCopy.tsx`
    requires.
- **Prompt injection.** Merchant names and imported text could carry
  instructions. They reach the model only inside tool results, marked as
  data. The model has no tools that write anything and no tools beyond the
  allow-list.
- **Cost.** Every question is paid. The `assistant` rate limit and the
  8-turn cap bound it. Prompt caching of the system prompt and tool list
  keeps repeat turns cheap.
- **What the provider can see.** In memory, for the life of a request: the
  question and small aggregates, from one source IP via the relay. It cannot
  link them to a Khazana user: no user id or device id is forwarded.
- **The Flutter client follows later** with the same tools in
  `khazana_domain`, sharing the relay and the consent version.

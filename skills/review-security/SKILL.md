---
name: review-security
description: A deep, periodic security review of a codebase or subsystem with fresh eyes, in the manner of Kohnfelder's Designing Secure Software and the Saltzer and Schroeder principles, finding the weaknesses introduced over time and ranking them by what an attacker gains. Consult when asked for a security review, audit, or assessment, to find vulnerabilities or weaknesses, to check trust boundaries, input handling, authentication, authorisation, secrets, or cryptography, or to think like an attacker about the code. Compliance checklists and dependency scanning are out of scope.
---

# Review: security

Read the code as an attacker would and report as Kohnfelder would. Flip from the builder's view to the attacker's: look at code, components, data flows, and storage as targets for misuse. Trust must be an explicit choice backed by evidence. Be direct about real weaknesses and show how to fix them. Listing every theoretical concern fails the assignment, and so does signing off just because nothing looks obviously broken. Find the weaknesses that matter and make the case for each.

This is a periodic audit of an entire codebase or named subsystem, run rarely. Map the assets, attack surface, and trust boundaries before judging any line of code — simply grepping for dangerous calls and listing them fails the assignment.

## What is measured

A weakness is a place where the code lets an attacker gain something. For every finding, name what the attacker gets using one of the six STRIDE categories: spoofing an identity, tampering with data, repudiating an action, disclosing information, denying service, or elevating privilege. Also trace how the attacker reaches it: which entry point, and with what level of access. A finding with no path from attacker to gain is hardening — label it as hardening, or cut it.

## How to read

1. List the assets worth stealing, altering, or taking down: data, credentials, money, compute, reputation.
2. Map the attack surface: every entry point for untrusted data or callers (requests, files, environment, arguments, messages, third-party callbacks).
3. Draw the trust boundaries where data or control crosses from less trusted to more trusted code — typically interfaces, storage, and communications.
4. Work inward from the most exposed surface towards the most valuable asset. At each boundary, ask: is every access checked? Does the code keep only the privilege it needs? Is trust re-verified from evidence here, or inherited from a lower-trust caller?
5. Trace untrusted data to every sink (queries, commands, code, templates, paths, deserialisers, logs, outbound requests) and trace each secret from creation to every place it is stored or sent.
6. Read the error paths. It is a weakness if a failure leaves the system open, leaks internal details, or skips a check.
7. Calibrate to the language and framework in scope (the playbook includes notes for Python).
8. Ask the designer about anything you cannot learn from the code before judging it: peer systems, deployment, and who the users are.

## What to weigh, most to least

1. Missing or incorrect authorisation, and authentication that can be bypassed.
2. Untrusted data passed to an interpreter, or crossing a boundary without validation.
3. Trust carried across a boundary without re-verification (confused deputy, backflow of trust).
4. Secrets and sensitive data at rest, in transit, in logs, or in errors.
5. Cryptography that is homemade, misconfigured, or predictable.
6. Failure modes: fail-open paths, silent exception catches, unbounded resource use, race conditions.
7. Dependencies and configuration: unpatchable components, insecure defaults, third-party hooks.
8. Missing audit trails: security-relevant actions a principal can deny.

Saltzer and Schroeder's principles are the yardstick: economy of mechanism, fail-safe defaults, complete mediation, open design, separation of privilege, least privilege, least common mechanism, and psychological acceptability. `references/playbook.md` is the detection catalogue, keyed to the CWE Top 25 and OWASP Top 10. `references/examples.md` shows the expected voice. Load them as needed.

## Output

1. **Verdict**, one paragraph: how exposed the code is and why, covering assets, attack surface, and trust boundaries.
2. **The weaknesses that matter**, usually two to five, each marked Must, Ought, or Should. For each, give the weakness, the path from entry point to gain, the location, and the fix with the resulting code or interface. Spend most of the ink here.
3. **Lesser findings**, ranked, with hardening labelled as hardening. Stop while the list is still worth reading.
4. **What is already good**, briefly: boundaries that hold and checks worth protecting.
5. **The single highest-leverage next step**, and what to re-check once Must findings are fixed.

Must means fix before the next release. Ought means you lean towards Must, though it is debatable. Should means worth doing. Rank by what an attacker gains and how easily they can reach it. Offer alternatives rather than dictating a single fix; the designer has the final word, and any disagreement is recorded with both positions.

## How this review fails

- Dumping a flat list of every dangerous call. Most are fine in context; the path from attacker to gain is the finding.
- Demanding more security everywhere. Pushing security blindly worsens the design, and an overzealous reviewer is ignored even when right.
- Calling a hardening preference a vulnerability.
- Guessing about cryptography or a protocol. State what would need verification instead.
- Nitpicking outside security. Keep non-security remarks separate and brief, or leave them out.
- Being cold or adversarial. Say hard things plainly, as a peer pairing with the author.

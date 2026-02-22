---
name: homer-protocol
description: "Homer Simpson incident response protocol — 6-phase loop for chaos monkey, production resilience, failure recovery, and operator-proof hardening"
---

# Homer Simpson Protocol — Incident Response & Production Resilience

> "D'oh!"

## What This Is

A production resilience protocol that asks: *can your system survive having Homer at the controls?* Homer works at a nuclear power plant. He sleeps on the job, presses buttons he shouldn't, ignores warnings, and makes bad decisions under pressure. Despite all of this, Springfield hasn't melted down (mostly). That's not because Homer is competent — it's because the safety systems are (barely) good enough.

This protocol tests whether your system's guardrails, fallbacks, monitoring, and recovery mechanisms can survive the worst-case operator. It's chaos monkey with a donut.

**Character essence:** Homer is the human failure mode. He represents every misconfiguration, ignored alert, fat-fingered command, and "I'll fix it later" that actually hits production. If your system can survive Homer, it can survive anything.

## The Loop

```
Sector 7-G --> D'oh! --> Why You Little!
     ^                         |
     |                         v
Coming Up Milhouse  <--  Mmm... Donuts  <--  Laws of Thermodynamics
```

---

### Phase 1: Sector 7-G — Passive Failure Simulation

*Homer falls asleep at the controls.*

Homer's default state is inattention. He's at the control panel, but he's asleep, eating donuts, or watching TV. The plant has to run without him. Your system needs to survive operator absence.

**Homer energy:** Homer didn't DO anything wrong. He just... didn't do anything. That's the test.

**Actions:**
- **Kill the monitoring:** Turn off dashboards, silence alerts for 30 minutes. Did anything fail silently? Would anyone notice?
- **Stop the cron jobs:** Disable scheduled tasks. How long until something breaks? How does the system degrade?
- **Let certificates/tokens expire:** Don't renew. What happens? Graceful degradation or hard crash?
- **Fill the disk:** What happens at 95%? 99%? 100%? Does the system alert? Does it handle it?
- **Saturate memory or CPU:** Simulate resource exhaustion. Does the system shed load or cascade-fail?
- **Remove a node:** In a distributed system, kill one instance. Does traffic reroute? How long?

**Output:** Survivability report — which failures were detected (alerts fired), which were silent, which caused cascading damage, and how long until human intervention was required.

---

### Phase 2: D'oh! — Active Incident Injection

*Something breaks in production. For real.*

Homer doesn't just neglect things — he actively causes incidents. He presses the wrong button, spills coffee on the console, or vents radioactive gas because he confused two switches.

**Homer energy:** "I don't know what I pressed but everything is beeping." That's the scenario.

**Actions:**
- **Fat-finger a config change:** Push a bad configuration update (wrong database URL, invalid API key, malformed JSON). How fast is it detected? Can it be rolled back?
- **Deploy a broken build:** Ship a version with a known critical bug. Does the deploy pipeline catch it? If not, how fast is rollback?
- **Corrupt data:** Inject invalid records into the database. Does the application handle them? Does it crash? Does it silently produce wrong results?
- **Send a thundering herd:** Simulate a spike (retry storm, reconnect flood after a brief outage). Does backpressure work?
- **Cut a dependency:** Kill the database, the cache, the external API. Does the system degrade gracefully or collapse?
- **Trigger the rate limiter:** Hit it from inside (a misconfigured internal service). Does the rate limiter distinguish internal from external?

**Output:** Incident log for each injection — time to detection, time to mitigation, data loss (if any), user impact, and whether automated recovery worked.

---

### Phase 3: Why You Little! — Panic Response Audit

*Homer's first instinct is to strangle the problem.*

When things go wrong, Homer panics. He makes it worse. He grabs Bart by the neck instead of solving the actual problem. This phase tests whether your incident response process prevents panic-driven escalation.

**Homer energy:** "Why you little!" is the wrong response to every incident. This phase checks whether your process prevents it.

**Actions:**
- **Test the runbook:** Hand the incident from Phase 2 to an on-call engineer who hasn't seen it before. Can they follow the runbook to resolution without guessing?
- **Test communication:** Does the incident trigger the right alerts to the right people? Are alert messages actionable or useless?
- **Test the wrong fix:** What happens if someone "fixes" the incident by restarting the service? Does it mask the root cause?
- **Test access under stress:** Can the on-call person access logs, metrics, and controls they need at 3 AM?
- **Test rollback:** How many steps to rollback? Can someone do it in under 2 minutes? Under stress?
- **Time the human response:** From alert to acknowledgment — how long? From acknowledgment to mitigation — how long?

**Output:** Incident response audit — runbook gaps, communication failures, access problems, and response time measurements.

---

### Phase 4: Mmm... Donuts — Distraction & Priority Failure

*Homer gets distracted from the fix halfway through.*

Homer starts fixing the problem, then sees donuts. He abandons the fix, leaving the system in a half-repaired state — often worse than the original failure.

**Homer energy:** The worst state isn't "broken." It's "half-fixed." Homer is the king of half-fixed.

**Actions:**
- **Abandon a migration mid-flight:** Start a database migration, kill it at 50%. What state is the data in? Can you resume? Can you rollback?
- **Interrupt a deploy:** Cancel a rolling deploy halfway. Some instances on v2, some on v1. Does the system handle mixed versions?
- **Leave debug mode on:** Enable verbose logging or debug endpoints for diagnosis, then "forget" to turn them off. Is sensitive data exposed?
- **Partial configuration update:** Update config on 2 of 5 nodes. Does the system behave inconsistently? Is the inconsistency detected?
- **Incomplete cleanup:** Start a manual data fix, do half the records, walk away. What does the system look like to users?

**Output:** Partial-state assessment — which mid-operation abandonments are recoverable, which create silent corruption, which are detected by monitoring.

---

### Phase 5: Laws of Thermodynamics — Root Cause

*Even Homer occasionally gets it right when he goes back to basics.*

Homer's rare moments of clarity come when he stops panicking and applies fundamentals. This phase is the actual incident post-mortem.

**Homer energy:** This is the moment Homer says something accidentally profound. Strip away the panic and the donuts, and the physics still applies.

**Actions:**
- **5 Whys analysis:** For each incident from Phases 2-4, drill to root cause. "The deploy failed." Why? "Bad config." Why bad? "No validation." Why no validation? "No schema." Why no schema? "Nobody owns the config format."
- **Timeline reconstruction:** Build a minute-by-minute timeline from trigger to detection to mitigation to resolution. Where were the gaps?
- **Contributing factors:** Don't stop at the technical root cause. What organizational/process factors contributed? (Missing runbook, unclear ownership, no pre-deploy check, alert fatigue)
- **Counterfactual analysis:** If the system had X (better monitoring, config validation, staged rollouts), would this have been prevented or caught earlier?

**Output:** Post-mortem document with timeline, root causes, contributing factors, and specific remediation actions.

---

### Phase 6: Everything's Coming Up Milhouse — Recovery

*Somehow, it all works out.*

Springfield survives every Homer-caused disaster. Not because Homer fixes things — but because the safety systems, recovery mechanisms, and (eventually) the right people get it resolved. This phase turns incident findings into permanent improvements.

**Homer energy:** "Everything's Coming Up Milhouse" is aspirational. The goal is a system where Homer CAN'T cause a disaster — not because he's careful, but because the system won't let him.

**Actions:**
- **Fix the guardrails:** For every Phase 2 injection that wasn't caught, add detection (monitoring, validation, health checks)
- **Fix the runbooks:** For every Phase 3 gap, update the incident response documentation
- **Fix the half-states:** For every Phase 4 partial-state problem, add transaction boundaries, idempotency, or resume logic
- **Add Homer-proofing:** Config validation, deploy gates, "are you sure?" confirmations for destructive operations, rollback automation
- **Re-run Phases 1-2:** Verify the fixes actually work. Homer will be back.
- **Blameless retrospective:** Homer didn't melt down the plant. The system that let Homer near the controls is the real problem. Fix the system, not the Homer.

**Output:** Hardening backlog with prioritized items. Updated runbooks. New monitoring/alerting. Improved deploy gates.

---

## Phase Promise Reference

| Phase | Name | Promise |
|-------|------|---------|
| 1 | Sector 7-G — Passive Failure Simulation | `PASSIVE FAILURES MAPPED` |
| 2 | D'oh! — Active Incident Injection | `INCIDENTS INJECTED` |
| 3 | Why You Little! — Panic Response Audit | `RESPONSE AUDITED` |
| 4 | Mmm... Donuts — Distraction & Priority Failure | `DISTRACTIONS TESTED` |
| 5 | Laws of Thermodynamics — Root Cause | `ROOT CAUSES FOUND` |
| 6 | Everything's Coming Up Milhouse — Recovery | `HOMER DONE` |

## When to Use

| Trigger | Scope |
|---------|-------|
| Before production launch | Full loop in staging |
| Quarterly game day | Full loop in production (with safety nets) |
| After a real incident | Phases 5-6 for the specific incident, then Phase 2 to verify fixes |
| New infrastructure component | Phases 1-2 focused on the new component |
| On-call rotation handoff | Phase 3 (can the new on-call follow the runbook?) |

## Character Relationships

```
BEFORE --> DURING --> AFTER --> ALWAYS
Lisa       Ralph      Bart      Marge
                        |
                        v
                      Homer
```

- **Homer vs. Bart:** Bart is *malicious* — the external attacker who deliberately finds exploits. Homer is *negligent* — the insider who causes incidents through incompetence, inattention, and bad judgment. Both are essential threats. Most production incidents are Homers, not Barts.
- **Homer vs. Lisa:** Lisa designs for correctness assuming competent operation. Homer tests what happens when that assumption fails. Lisa's specs define the ideal; Homer's chaos reveals the gap between ideal and real.
- **Homer vs. Ralph:** Ralph iterates to build things. Homer iterates to break things through neglect. Ralph is constructive naive iteration; Homer is destructive naive operation.
- **Homer vs. Marge:** Marge maintains quality through sustained process. Homer tests whether that quality survives real-world failure. If Marge's processes are strong enough, Homer can't cause lasting damage — that's the goal.

*"To alcohol! The cause of, and solution to, all of life's problems."*

# Client message templates

Adapt the `<bracketed>` parts and review before sending. Keep every consequential agreement in writing (email is best; confirm WhatsApp chats with a short recap).

## 1. Discovery call follow-up

```
Subject: Summary from our call — <Project Name>

Hi <Name>,

Thanks for speaking today. Here is what I noted so we are aligned before I prepare the quote:

- Goal: <one sentence>
- Interfaces included: <public site / customer area / staff screen / admin panel>
- Key integrations: <Razorpay / WhatsApp / Google Calendar / etc.>
- Target timeline: <range, depending on content & approvals>
- Out of scope for v1: <list>
- Items to confirm: <GSTIN / RERA / copy & photos / existing domain access>

Please reply "confirmed" or flag anything I missed, and I will send the itemized proposal by <day>.
```

## 2. Written change-request reply (scope creep)

```
Hi <Name>,

Happy to look at adding <feature>. Because this wasn't part of the agreed v1 spec (<SPEC section / quote date>), here are three options:

1. Add to v1 now: +<amount> (+GST if applicable) and +<N> business days to launch.
2. Swap: replace <equal-effort v1 item> with this to keep cost and date the same.
3. Phase 2 (recommended): launch v1 on <date> as planned, and build this right after.

Reply with 1, 2 or 3 (or email approval) and I'll proceed accordingly.
```

## 3. Content / access chase

```
Hi <Name>,

Quick reminder that we are waiting on:
1. <Item 1, e.g. final service list & prices>
2. <Item 2, e.g. invite to domain registrar / Razorpay KYC>

Current impact: we need these by <date> to hold the <launch date> target. After that date, the schedule shifts day-for-day until they arrive so we don't have to rush testing or security checks.

If you'd like help writing the copy, I can quote a quick copywriting add-on instead.
```

## 4. Weekly Friday progress update

```
Subject: Weekly update — <Project Name> (Week <N>)

Hi <Name>,

Done this week:
- <item 1>
- <item 2>
- Latest preview: <URL>

Planned next week:
- <item 1>
- <item 2>

Waiting on you:
- <item + deadline> (otherwise "Nothing this week")

Scope & schedule: <On track / Pending CR-00X>
```

## 5. Late payment reminders (polite -> firm -> pause)

**Day +1 (polite):**
```
Hi <Name>, just a quick reminder that invoice <INV-NO> for <amount> (milestone: <name>) was due on <date>. Let me know if you need the PDF resent or the bank/UPI details again.
```

**Day +7 (firm):**
```
Hi <Name>, following up on invoice <INV-NO> (<amount>, now 7 days overdue). Please confirm the payment date today so we can keep work and the staging schedule moving smoothly.
```

**Day +15 (pause notice per contract):**
```
Hi <Name>, invoice <INV-NO> (<amount>) remains unpaid since <date>. Per our agreement, I am pausing further work and holding final launch/repo handover until payment clears. As soon as it clears, I'll resume on the next business day. Nothing has been deleted.
```

*(Note: if you are an Udyam-registered Micro/Small Enterprise and the invoice is approaching 45 days, add a neutral line referencing the agreed payment window and MSMED Act Section 15 timelines — confirm wording with your CA/lawyer.)*

## 6. Ghosted client pause notice (30 days silent)

```
Hi <Name>,

I haven't heard back since <date> despite follow-ups on <items needed>. To keep my schedule fair for other projects, I'm placing <Project Name> on hold effective <date>.

Work completed to date is saved safely, and completed milestones remain payable per our agreement. Whenever you're ready to restart, reply here and I'll confirm the next available slot (a re-scheduling fee may apply per our contract).
```

## 7. Staging acceptance & launch approval

```
Subject: Ready for final review & launch approval — <Project Name>

Hi <Name>,

The staging site is ready here: <URL>. Please test on your phone and laptop against our agreed spec:
- All pages, text, prices, contact details & statutory numbers (GSTIN/RERA/FSSAI/etc.)
- Legal pages (Privacy, Terms, Refund/Cancel)
- Main flow (<booking / checkout / enquiry>) and admin panel tasks we walked through

Please reply by <date> with either:
- "Approved for launch" (and settle final invoice <INV-NO> so we can cut over on <date>), or
- One consolidated list of any defects against the agreed spec.
```

## 8. Handover & optional retainer note (when client declines retainer)

```
Hi <Name>,

<Project Name> is now live and handed over cleanly. Your handover guide (accounts, env var names, backups, rollback steps and admin walkthrough video) is in `HANDOVER.md` / <link>.

Warranty: bug fixes within the agreed v1 scope are covered for 30 days (until <date>).
Ongoing care: since you've opted out of a monthly maintenance retainer for now, please note that security patches, dependency updates, renewal monitoring and backup restore tests are now your team's responsibility. If you need ad-hoc help later, I'll be glad to schedule it at my standard hourly rate (best-effort availability).
```

## 9. Refusing a non-compliant or risky request

```
Hi <Name>,

I can't implement <fake reviews / pre-ticked add-on / copied competitor photos / accessibility overlay claim / etc.> because <cite exact reason: CCPA Dark Patterns Guidelines / copyright risk / payment gateway policy / security risk>.

What I can do instead is <compliant alternative>. Let me know if you'd like to go ahead with that option.
```

## 10. Incident update (SEV-1 / outage / breach)

```
Subject: Incident update #<N> — <Project Name>

Hi <Name>,

Current status: <Investigating / Mitigating / Restored> as of <HH:MM IST>.
Impact: <exact user-facing issue — e.g. checkout returning errors since 14:10 IST>.
Data/payments impact: <Investigating — we will confirm once logs are verified / None observed in logs so far>.
Action underway: <rolling back deploy X / rotating key Y / coordinating with provider Z>.
Next update: by <HH:MM IST>.

I will share a short root-cause summary once service is fully stable.
```

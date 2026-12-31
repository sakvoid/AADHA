# Rooms and flatmates across India

## Could you live together?

Find a flatmate, compare the real cost of the room and settle the awkward questions before the deposit.

**India-wide Flutter app for Android and iOS, with operations starting in Bengaluru**  
Brand name open for selection. 31 December 2026. Prices, acquisition costs and targets are hypotheses to validate.

<a id="s2"></a>

## 02  Would you sign after one call?

*The idea*

You sleep at 11. Your new flatmate starts the party at 2. You both told the broker you were “pretty chill.” Now you share a kitchen and an 11-month commitment.

### The pitch

The app helps adults across India find a room or a flatmate, compare how they actually live and agree on the awkward details before paying a deposit. Someone with a contact from WhatsApp can use the same comparison privately.

> **The product in one question**
>
> “It’s Tuesday, 11:30 pm. A friend missed the last bus. Can they sleep on the sofa?” Everyone answers separately. The household sees where expectations differ and writes one rule it can live with.

### Where I would start

#### First customer

A resident filling a vacancy in a shared flat. They need a reliable move-in date and fewer repetitive calls. The incoming flatmate needs the real monthly cost and a say in the house rules.

#### First sale

Keep introductions, chat and the comparison free. Test a one-time ₹249 assisted room review, then a ₹99 search pass only where enough rooms are live.

#### First proof

Ask each side separately whether a visit happened, which issue they resolved and whether the arrangement still works after 30 days.

### Inside this plan

- [India launch and competition](#s3)
- [The mobile experience](#s5)
- [The Tuesday test](#s7)
- [Visits, trust and privacy](#s10)
- [Pricing and break-even](#s13)
- [Pilot and advertising](#s15)
- [Build and both app stores](#s17)
- [Metrics and fillable worksheet](#s20)
- [National coverage and local teams](#s22)
- [Brand name shortlist](#s23)
- [Sources and notes](#s24)

<a id="s3"></a>

## 03  Built for India. Bengaluru first.

*Market choice*

Imagine moving from Mangaluru to Pune for a job. You should be able to find a flatmate in Pune before you arrive, even while the first operations team works in Bengaluru.

### What opens across India on day one

People anywhere in India can post a vacancy, search by destination, message a match and run a comparison by private link. Use one national account. Show real availability, the date each room was confirmed and which services are available locally.

Start resident outreach and assisted reviews across Bengaluru. Magicbricks listed Whitefield, Sarjapur Road and Marathahalli among its most-searched localities there in early 2026. Use those leads for outreach and welcome every neighbourhood. Measure actual room demand separately. [Source 1](https://property.magicbricks.com/microsite/research-insights/src/pdf/Rental-Index-Report-JFM26-Updated.pdf#page=11)

### What other apps already advertise

| Product | What its public material already promises |
| --- | --- |
| Dwelo [Source 2](https://play.google.com/store/apps/details?id=in.dwelo.app) | Profiles, lifestyle and budget matching, verified rooms and in-app chat in Bengaluru and Mumbai. |
| FlatBuddie [Source 3](https://flatbuddie.com/) | Mutual swipes, compatibility percentages and a way to search for a home together. Basic matching and chat are advertised as free. |
| matchpod. [Source 4](https://matchpod.in/) | A Bengaluru questionnaire and a breakdown of where two routines align or need discussion. |

### The gap worth testing

Can a household make a better decision when every resident answers independently, the deposit handover is visible and unresolved issues follow them into the visit? Invite a WhatsApp lead to try this before asking them to install anything.

> **A fair comparison**
>
> Give pilot households either a cost sheet alone or the sheet plus five scenarios. Ask both groups what changed their decision. If the prompts add little, simplify them.

<a id="s4"></a>

## 04  Four ways into one decision

*Customer journeys*

Ask “What are you trying to do?” before asking for a photo. A person who already has a lead should reach a useful conversation just as quickly as someone starting from scratch.

#### I need a room

Choose a destination anywhere in India, monthly ceiling, upfront cash limit, dates and neighbourhoods. Save a shortlist, inspect costs and send one specific question. A resident accepts before two-way chat opens.

#### I have a room

Describe one vacancy, the residents staying, the outgoing person and who can approve a replacement. Invite the other residents to confirm their routines. Pause incoming requests once visit slots fill.

#### Let’s rent together

Two seekers compare dates, areas and individual budgets. After mutual interest they can create a shared search brief with room preferences and a maximum total. Add a third person only with consent. This comes after the pilot.

#### I found someone

Send a private link by WhatsApp. An adult guest opens a mobile web page, confirms access and answers five prompts. They can leave without a public profile or app install. No scraping chats or uploading contacts.

### One flat, one live vacancy

If the person leaving posts the room, a remaining resident must accept the handover before publication. Show who answered, who is still pending and whether owner approval is confirmed. Never let one flatmate speak for everyone.

### When the list is empty

Show which condition limited the search. Offer a date alert or a nearby area the user can explicitly add. Keep hard limits intact. A scarce search should never trigger a sales screen.

> **When no room fits**
>
> “No rooms fit ₹18,000 and your move-in dates yet. Save this search, or check a room you found elsewhere.”

<a id="s5"></a>

## 05  Put the room before the swipe

*Android and iOS concept*

The first card should answer three questions in seconds. Can I afford it? Who lives here? What should I ask them?

### Example discovery screen

| Field | Example value |
| --- | --- |
| Room | Private room in a 3 BHK, Baner, Pune |
| Availability | From 10 June. Two residents confirmed today. |
| Cost | ₹17,900 estimated monthly. ₹67,900 to move in. |
| Conversation | Quiet after 11 pm. Ask about overnight guests. |
| Actions | Ask a question or save the room. |

#### The first 90 seconds

Choose an intent, destination and dates. Ask for monthly and upfront limits separately. Add quiet hours, smoking and pets. Save progress and ask the rest when it becomes useful.

#### Read the household

Show the room type, current residents, move-in window and when availability was confirmed. Use real room photos with consent. The example uses a floor plan.

#### Give people control

Save, pass or ask a question using visible buttons. Undo a pass. Offer list view and a three-room comparison. Never rank by portrait appeal or popularity.

#### Keep the layout calm

Use four tabs for Discover, Saved, Chats and Me. Use large tap targets, screen-reader labels and text alongside colour. Test on a small Android phone and a compact iPhone with large text, screen readers and weak data.

Build the lifestyle profile gradually. Ask about sleep and wake windows, rotating shifts, work calls, cleaning frequency, shared utensils, guests, smoking and pets. For each, separate “what I do” from “what I can live with”.

> **Example card, fictional figures**
>
> Pune example, private room in a 3 BHK. ₹17,900 estimated monthly, ₹67,900 including the first month. Both residents confirm quiet nights. Overnight guests are still open for discussion.

<a id="s6"></a>

## 06  The ₹15,000 room costs more

*Affordability*

Meera has ₹18,000 a month and ₹70,000 available for move-in. The cheaper room by rent would leave her short on day one. Show that before she spends an evening travelling to a viewing.

| Per-person estimate | Room A | Room B |
| --- | ---: | ---: |
| Rent each month | ₹15,000 | ₹15,500 |
| Maintenance share | ₹1,200 | ₹800 |
| Cook and cleaner | ₹1,000 | ₹900 |
| Power, water, gas and Wi-Fi | ₹1,100 | ₹700 |
| Estimated monthly total | ₹18,300 | ₹17,900 |
| Refundable deposit requested | ₹60,000 | ₹45,000 |
| Furniture buy-in and setup | ₹6,000 | ₹5,000 |
| Cash including first month | ₹84,300 | ₹67,900 |

Illustrative amounts for two fictional rooms. Assume a full first month, zero brokerage and no other fees. Room B leaves ₹2,100 in cash and just ₹100 of monthly headroom. An extra ₹300 utility bill puts it above her limit.

### What the calculator needs to do

#### Separate the money

Show recurring, refundable and non-refundable amounts by payee. Record whether a furniture payment buys an item or pays a fee. Handle brokerage, prorated rent, variable bills and separate due dates.

#### Name the unknowns

A missing deposit stays “Ask resident”. Never fill missing charges with zero. Ask who returns the deposit, what can be deducted and whether the owner recognises the incoming person’s share.

#### Check the commute

Choose a landmark, travel mode and office days. Let users enter a peak-hour estimate after a trial trip. Keep work addresses private. Compare travel time and commuting spend alongside housing costs.

<a id="s7"></a>

## 07  The Tuesday test

*Signature experience*

“Are you clean?” gets two yeses. “Dinner is over and the sink is full. When does it get cleared?” gives the household something it can actually decide.

### Five situations to answer separately

| Topic | Prompt in the app | Choices to start from |
| --- | --- | --- |
| Dishes | It’s 10:45 pm. You cooked. The sink is full and you have an early call. | Wash now, before breakfast, or take turns. |
| Guests | A friend missed the last bus. They want to stay on the sofa tonight. | Message the group, ask first, or no overnight stays. |
| Noise | A work call runs past midnight. Someone gets up at six. | Headset in bedroom, living room, or finish outside. |
| Chores | The cleaner cancels for a week. The bathroom needs attention. | Rotate jobs, split a substitute, or choose fixed chores. |
| Money | One flatmate leaves early. The owner still holds the deposit. Who settles it? | Owner confirms a refund, agreed transfer, or pause and check. |

### Make honest answers easier

Ask what the person did last time, what they can accept at home and what is non-negotiable. Allow “it depends” with a short note. Randomise answer order and avoid making one choice sound morally superior.

Show a preview of what will be shared. Lock answers until everyone submits and agrees to reveal. If someone declines, the group sees “comparison incomplete”. A skipped topic stays open.

> **A good outcome can be a polite no**
>
> If one person needs silent evenings and a resident regularly hosts weeknight gatherings, let either person leave privately. Do not ask them to override the boundary to keep a match alive.

<a id="s8"></a>

## 08  Turn a difference into a rule

*Android and iOS concept*

Everyone agreed that guests were fine. Meera meant a heads-up. Asha meant asking permission. Neel meant weekends only. This is the screen that makes the difference visible.

### Example comparison screen

| Flatmate | What if a friend needs the sofa for one night? |
| --- | --- |
| Meera | A heads-up is fine. |
| Asha | Ask everyone first. |
| Neel | Weekends only. |

**Proposed rule**  
Weekends only, after everyone agrees in the group. No approvals yet. Suggest an edit, ask a question, agree or pass.

#### Before sharing

Confirm who is in the comparison. Show who sees each answer. Allow withdrawal before revealing it. New participants require a fresh round of consent.

#### After the reveal

Separate agreement, open questions and firm conflicts. Show everyone’s own words only with permission. Keep a clear count of unanswered topics.

#### Make one proposal

“Overnight guests on weekends only, after everyone agrees in the group.” Any resident can edit it. A change reopens that rule for approval by all three.

#### Let people walk away

Give equal weight to Ask, Agree and Pass. Keep the reason for a pass private. A rule stays a draft until everyone has explicitly accepted the current version.

For people working shifts, add an optional week view. Highlight only overlaps between requested quiet time and noisy activity. Keep specific work shifts private. A late arrival by itself creates no conflict.

> **Example result**
>
> Dishes, quiet hours and chores align. Guests need a rule. The deposit is waiting on the owner. The guest rule needs three approvals. The deposit needs a written answer from the person holding it.

<a id="s9"></a>

## 09  Fit has to work both ways

*Matching logic*

Compare what I do with what you can live with, then reverse the question. A night owl with headphones can be easier to live with than an early riser who takes calls on speaker.

### 1   Check whether the arrangement is possible

Match on destination and dates. For room searches, require a live listing, acceptable room type and both spending limits. For joint searches, compare budgets and areas first. Exclude explicit conflicts such as a resident pet and a firm no-pet requirement. Put unknown hard conditions in “Needs details” until confirmed.

### 2   Rank the conversations worth having

For a first version, score each direction separately. Give full credit for accepted behaviour, half for a negotiable difference and zero for a known soft mismatch. Use the lower directional result. Residents can mark a genuine dealbreaker before scoring.

| Illustrative pair | Weight | A fits B | B fits A |
| --- | ---: | ---: | ---: |
| Noise and quiet hours | 30 | 30 | 15 |
| Cleaning and chores | 25 | 25 | 25 |
| Guests | 20 | 10 | 10 |
| Shared spending habits | 15 | 15 | 15 |
| Work and common space | 10 | 10 | 10 |
| Total points | 100 | 90 | 75 |

The lower score is 75. The user sees “Talk about late calls and guests”. Treat these weights as a starting hypothesis. Never present 75 as the probability of a happy tenancy.

### 3   Protect the least comfortable resident

For a group, keep the weakest pair visible. Never average away a firm conflict. For missing soft answers, divide points by the sum of answered weights. Show this coverage. If less than 80 of 100 weight points are answered, ask for more before ranking. Rotate ties among recently confirmed rooms.

Keep payment, looks, caste, religion, salary, employer prestige and contact popularity out of ranking. Check which users rarely receive viable results and investigate the underlying constraints.

<a id="s10"></a>

## 10  From first message to handover

*The move*

Both sides can move at their own pace. A chat opens a conversation. A visit confirms the room. Only the people involved can decide whether to move in.

#### 01   Introduce

Send a short note tied to the listing. “I can move on 10 June. Does the ₹5,000 cover the desk, and can I take late calls from the room?” Accept, decline or mute. Limit new requests and close repeated approaches.

#### 02   Plan a visit

Offer two time slots, allow cancellation and confirm on the day. Suggest meeting first in a public place and bringing someone along. Share an optional visit plan with a trusted contact through the phone’s share sheet.

#### 03   Inspect

Check the actual room, windows, locks, water supply, mobile signal, internet, backup power and street noise. Ask about tanker bills, parking, building access, guest restrictions and any unresolved repairs.

#### 04   Confirm terms

Meet the people staying. Independently check who can offer the room, owner consent, rent, notice, lock-in and exit deductions against the written terms. Save open questions and who will answer each one.

#### 05   Hand over

Record the deposit holder, agreed share, due dates, inventory and key count. Let each side mark what it actually received. Keep receipts privately. The app never collects rent, holds deposits or guarantees repayment.

### After move-in, give the household a reason to return

Offer a short house note with accepted rules, a first-week task list and an optional 30-day check-in. Each person can privately flag a surprise, revisit a rule or ask for help. Avoid public flatmate ratings that can invite retaliation.

> **Close the loop when someone moves out**
>
> An existing resident can reopen the room, refresh costs and invite a replacement. Remove former residents’ names, conversations, photos and private answers. Reconfirm every public field before republishing.

<a id="s11"></a>

## 11  Say exactly what was checked

*Trust and safety*

A Bengaluru rental complaint described repeated demands for a visiting pass and other “refundable” fees. One case cannot establish frequency. It does tell us where a warning could help. [Source 5](https://timesofindia.indiatimes.com/city/bengaluru/rental-scam-online-property-enquiry-leaves-bengaluru-woman-rs-21-lakh-poorer/articleshow/134747590.cms)

| Visible label | Evidence required | What remains open |
| --- | --- | --- |
| Phone confirmed | One-time code passed for this number. Recheck after a number change. | Who controls the phone over time. |
| Resident confirmed | A second resident independently confirms the vacancy and terms. | Ownership and authority to rent. |
| Room seen on video | A reviewer saw a live walkthrough with a one-time prompt. Date the label and expire it after 14 days or a material edit. | Legal rights, condition today and future conduct. |
| ID checked, later | With consent, a reviewed provider returns a match result. Keep a reference and expiry. Offer a manual alternative. | Reliability, safety or a criminal background check. |

### Intercept the payment request

Show a persistent warning when a visit is proposed. In the pilot, use an on-device prompt for phrases such as “refundable gate pass”. Keep reporting available even if the detector misses a phrase. Test warnings with local speakers across languages, including mixed scripts.

> **Example warning shown before a visit**
>
> “Do not pay to book a viewing. Visit the flat and independently check who can rent it out before sending money or documents. If you already lost money to cyber fraud, call 1930 promptly and report it at cybercrime.gov.in.” [Source 6](https://mrm-ncrp.mha.gov.in/restoration/)

### What support does next

Offer Block, Report and Save details separately. Pause a suspicious listing pending review, preserve relevant evidence with restricted access and alert affected contacts without naming the reporter. Give the poster an appeal route. Never award trust because someone paid.

<a id="s12"></a>

## 12  Control who can see what

*Privacy and operations*

A room listing can expose where someone sleeps. Treat the exact address, daily schedule and private answers as information people disclose deliberately.

| Audience | Visible information | Default limit |
| --- | --- | --- |
| Signed-in searchers | First name or alias, approximate area, price, room type, coarse household habits, current status. | No phone, map pin, exact work location or detailed schedule. |
| Invited participants | Only the agreed comparison, accepted rules and edits for that group. | Approve each guest. Expire unused links after 48 hours. |
| Confirmed visitor | A meeting point and any address the host explicitly chooses to share. | No automatic unlock. Warn that recipients can copy details. |
| Support reviewer | The report, selected messages and relevant listing history for an assigned case. | Log access. No general browsing of private chats. |

### Minimum safeguards before inviting strangers

Use adult-only onboarding, including for web guests. Publish rules against harassment, sexual solicitation, discrimination, broker impersonation, doxxing and collecting viewing fees. Moderate listings, strip photo location metadata and reject images exposing door numbers or identity documents.

Assign one person to safety and a backup before launch. Route credible threats and suspected fraud for immediate triage, show support hours and pause new introductions if urgent cases are unattended. Blocking must stop chat, further invitations and future discovery.

### Make leaving easy

Allow account and data deletion in the app and on the web. Revoke links immediately. Propose deletion of abandoned comparisons after 30 days. Document justified retention exceptions, access, review dates and backup expiry. Do not collect Aadhaar images or sell user data.

India’s DPDP framework has phased commencement. Before public launch, have Indian counsel review applicable dates, notices, consent, deletion, grievance routes, breach response, vendor contracts and the platform’s role in rental introductions. [Source 7](https://www.meity.gov.in/static/uploads/2025/11/c56ceae6c383460ca69577428d36828b.pdf#page=2) [Source 8](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf#page=24)

<a id="s13"></a>

## 13  What is worth paying for?

*Revenue model*

Residents have a deadline and repeat the same explanations to dozens of people. Start by charging for help preparing a credible listing. Offer assisted reviews in Bengaluru first. Test paid search tools where local supply is useful.

| Offer to test | What the person receives | When to offer it |
| --- | --- | --- |
| Free for both sides | Post or browse, filter essentials, compare costs, run the Tuesday test, chat after consent, arrange visits, report and block. | Always. Include a free resident confirmation route. |
| ₹249 room review | One assisted listing review with a scheduled live walkthrough, cost check, edits and a dated result. No guaranteed approval or placement. | Pilot with residents under a move-out deadline. |
| ₹99 search pass | 14 days of multiple saved searches, custom alert timing and a shared shortlist with notes and exports. One payment, no automatic renewal. | After the free search regularly produces viable rooms. |
| Partner referrals | Later, offer optional quotes for a mover or cleaner after a confirmed decision. Disclose commissions and ask before sharing details. | Only after measuring trust and complaint rates. |

### Make the offer fair

Explain the review criteria, expiry and appeal process before payment. Refund if the team cannot deliver the review, and publish cancellation and rebooking terms. Apply identical evidence standards to free and paid checks. Keep commercial boosts out of compatibility results.

### Test actual willingness to pay

Invite 30 eligible posters to book at ₹249. Count completed, non-refunded orders and log time per case, including failed calls. Ask decliners why. Next, try a lower price with a comparable group. Small samples guide follow-up interviews.

> **Payments on Android and iOS**
>
> Design digital passes and in-app listing upgrades around Google Play Billing on Android and StoreKit in-app purchases on iOS. Check [Apple’s review guidelines, section 3.1](https://developer.apple.com/app-store/review/guidelines/#payments) for the relevant storefront. Check the classification of any mixed human service before selling it. Review exceptions or enrolled programmes separately. Keep rent and deposits outside the app. [Source 9](https://support.google.com/googleplay/android-developer/answer/9858738?hl=en)

<a id="s14"></a>

## 14  Can a ₹99 pass fund ads?

*Unit economics*

Under the assumptions below, a paying searcher contributes about ₹74. At 5% conversion, that leaves only ₹3.71 per eligible searcher before fixed costs. A cheap install could still lose money.

### Illustrative monthly model in rupees

| Assumption or result | Searchers | Room posters |
| --- | ---: | ---: |
| Eligible people in a month | 1,000 | 200 |
| Purchase rate | 5% | 15% |
| Completed orders | 50 | 30 |
| Price per order | ₹99 | ₹249 |
| Gross sales | ₹4,950 | ₹7,470 |
| Fee and refund reserve per order | ₹19.80 | ₹49.80 |
| Direct service cost per order | ₹5 | ₹80 |
| Contribution per order | ₹74.20 | ₹119.20 |
| Total contribution | ₹3,710 | ₹3,576 |

The 20% reserve is a placeholder. Replace it with actual fees and refunds. An ₹80 review could cover 15 minutes at ₹300 per hour plus ₹5 in tools. Count rechecks, cancellations and unpaid support time when replacing these estimates.

> **Monthly result before ads and tax**
>
> ₹12,420 gross sales less ₹2,484 reserve and ₹2,650 direct costs leaves ₹7,286. With ₹10,000 fixed costs, the shortfall is ₹2,714. At the same rates, 1,400 searchers and 280 posters yield ₹10,200.40 contribution, barely above fixed costs.

### What has to change

If the search pass converts at 2%, contribution falls to ₹1.48 per eligible searcher. At 15% conversion, a poster contributes ₹17.88 on average. Measure both sides separately. Include hosting, moderation, verification, founder time, taxes and acquisition costs before claiming profit.

For this model, count only seekers with a budget, dates and at least three live options. An eligible poster has one confirmed vacancy. Count each person once per role per month.

<a id="s15"></a>

## 15  The first 30 days of operations

*Bengaluru pilot*

Run a staffed pilot across Bengaluru while self-service searches and listings are open across India. Get permission to introduce people. Never copy listings, phone numbers or photos out of community groups.

#### Days 1 to 5

Interview 10 incoming flatmates, five people leaving and five staying. Ask them to reconstruct their last search, including a surprise bill, an awkward conversation and the moment they decided. Pay attention to what they did.

#### Days 6 to 10

With permission, approach resident groups across Bengaluru, alumni networks and people leaving PGs. Aim for 20 live rooms across different areas and budgets. Ask a remaining resident to confirm each vacancy.

#### Days 11 to 20

Invite 60 active seekers with overlapping dates and budgets. Manually suggest up to three suitable rooms per person. Ask both sides before an introduction. Split eligible households between the cost sheet and the sheet plus scenarios.

#### Days 21 to 30

Call both sides after visits. Record decisions and issues resolved, including sensible rejections. Reconfirm vacancies every seven days and hide stale ones. Offer a paid review when ready to fulfil it. Continue recruitment to 30 eligible offers if needed.

### A message a resident might forward

> **For a group that permits housing posts**
>
> “Replacing a flatmate in Bengaluru? We’re testing a new flatmate app. We’ll help you put rent, deposit, bills and house rules on one page, then compare answers with people you choose. Posting is free. Reply privately if you’d like to try it.”

### When to invest in another operations team

Aim for 20 live rooms, 60 seekers, 12 confirmed visits and four agreed moves in the Bengaluru pilot. Track other cities separately. If a city has demand but few rooms, recruit residents there before buying seeker ads. Review each move after 30 days.

<a id="s16"></a>

## 16  An ad people can send a flatmate

*Launch creative*

Make the joke about a familiar conflict. Show the screen that would have helped. Keep identities, room photos and conversations fictional unless everyone has opted in.

### A 15-second vertical video

| Time | Picture | Voice or on-screen copy |
| --- | --- | --- |
| 0 to 3 s | A clock hits 11 pm. Someone switches off the bedside lamp. | “Bro, I just wanted to split rent.” |
| 3 to 6 s | At 2 am the wall starts vibrating. Cut to a sink full of dishes. | “Apparently I got a nightclub and a second shift.” |
| 6 to 11 s | Two phones answer the same question. The results disagree. | “Guests after 11? Ask first, or just text?” |
| 11 to 15 s | Show an agreed rule and a room’s full move-in cost. | “Before you pay the deposit, take the Tuesday test.” |

### Try three ways to reach the first users

#### Residents first

Use an approved community post and a short video about replacing a roommate. Link to “List a room”. Measure current, resident-confirmed vacancies per rupee.

#### People searching

Run a second creative showing the ₹15,000 versus ₹15,500 rooms. Link to “Compare costs”. Measure eligible searches, replies and confirmed visits by campaign.

#### People with a lead

Use a free Tuesday test link as the call to action. Count complete comparisons and voluntary new profiles. Let guests leave without enrolling in marketing.

> **A capped learning budget**
>
> After the local supply target, test ₹1,000 per creative across three comparable runs. Stop at ₹3,000 total. Compare costs per eligible user with section 14. Keep sensitive traits and private answers out of ad audiences. Check platform housing-ad rules before launch.

<a id="s17"></a>

## 17  What ships in the first release

*Build priorities*

Start with one vacancy, two residents and one prospective flatmate. Two residents use Android and iOS. A third person opens a browser link. They should finish the entire decision together from the first working prototype.

### A suggested sequence for a small team

| Stage | Build | Ready when |
| --- | --- | --- |
| Prototype | Mobile cost sheet, private invite, five questions, comparison and an editable rule. | A guest can answer without installing or exposing their responses early. |
| Private alpha | Adult onboarding, phone confirmation, profiles, resident invites, room posts, budget and date filters, saves and expiry. | An over-budget or closed room disappears. Unknown charges stay visible. |
| Closed beta | Mutual chat, visit slots, report and block, moderation queue, photo review, deletion, accessibility and analytics. | A real household completes a visit. A blocked person loses all contact routes. |
| Paid trial | Play Billing and StoreKit for an approved digital offer, receipts, expiry, support and refunds. Add a review booking queue if staffed. | Duplicate payments do not duplicate entitlements. Refunds remove paid access. |
| Later releases | Joint search, destination-based commute ranges, multilingual screens and opt-in check-ins. | Each addition improves an observed failure in the pilot. |

### The first week of engineering

Build one working path from a room’s cost breakdown to three independent answers and a proposed rule. Test the same link on Android, iOS and mobile web. Use fictional homes until privacy, moderation and deletion work. Add general discovery only after households use that path.

### Features to defer deliberately

Skip escrow, rent collection, public tenant scores, automated lease signing and personality predictions. An optional later assistant could turn a resident’s own listing text into draft cost fields. It must show the source phrase and ask for confirmation before publishing.

<a id="s18"></a>

## 18  One backend for Android, iOS and web

*Technical design*

Create both platform targets in one Flutter project from the first commit. Use FastAPI and PostgreSQL for one shared backend so Android, iOS and mobile web see the same permitted facts. Keep each person’s permissions on the server.

#### Android and iOS

Use Flutter with Riverpod for state and local draft storage. Use [Android App Links](https://docs.flutter.dev/cookbook/navigation/set-up-app-links) and [iOS Universal Links](https://docs.flutter.dev/cookbook/navigation/set-up-universal-links) for the same HTTPS invitation. Keep browser fallback available. Respect Android back and iPhone swipe gestures, safe areas, dynamic text and platform sharing. Offer a text-first view, compress photos and retry safely after a lost connection. Clear sensitive local state on logout.

#### Web guest

Serve responsive pages from FastAPI with lightweight HTML and JavaScript. Use a single-use invitation, adult check and host approval. Store only a token digest. Do not put answers or addresses in URLs, analytics or link previews.

#### Backend

Use FastAPI and managed PostgreSQL. Store rupees as integer paise, dates in local calendar form and events in UTC. Link locality IDs to city and state IDs. Add PostGIS when distance searches justify it. Use one worker for expiry, reminders and deletion.

#### Chat and photos

Persist messages before delivery. Use WebSockets for active chats and generic push alerts through Firebase Cloud Messaging with the Apple Push Notification service configured for iOS. Use private object storage with expiring links and separate reviewer access. Avoid raw message text in logs.

### Data relationships to get right

| Records | Rule enforced by the server |
| --- | --- |
| Household, member, vacancy, cost item | Each vacancy belongs to a household. Version costs and approvals. A material price edit invalidates old confirmations and alerts people with visits. |
| Invite, round, answer, rule, vote | Only a participant can submit their own answers. Reveal the agreed snapshot in one transaction. Reopen votes when wording or group membership changes. |
| Introduction, chat, visit, block, report | Check membership and blocks on every read and write. Keep the report accessible to support when a chat closes. |
| Purchase, entitlement, audit event | Verify purchases on the server and process each transaction once. Record refunds, expiry and staff actions without storing payment credentials. |

<a id="s19"></a>

## 19  Before the Android and iOS launch

*Google Play and the Apple App Store*

Use both store listings to explain shared housing clearly. Recheck current requirements in Play Console and App Store Connect before submission. Track both releases from the first commit.

### Android and Google Play

#### Account

Choose the correct developer account type, budget Google’s one-time US$25 fee and complete identity and device checks as prompted. Confirm the product name, trademark, domain and package ID before committing. [Source 10](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en)

#### Testing

Personal developer accounts created after 13 November 2023 need at least 12 testers opted into a closed test continuously for at least 14 days before applying for production access. Invite extra testers, record feedback and document fixes. [Source 11](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)

#### Age and scope

Use an 18+ product and enable Play’s minor restrictions. Confirm how the core matchmaking policy applies to housing. If covered by Child Safety Standards, publish anti-exploitation rules, provide in-app reporting, handle and escalate confirmed abuse material appropriately, and designate a safety contact. [Source 12](https://support.google.com/googleplay/android-developer/answer/16302250?hl=en) [Source 13](https://support.google.com/googleplay/android-developer/answer/9878809?hl=en)

#### User content

Require agreement to community rules before posting. Provide report actions for profiles, photos, listings and messages, plus user blocking. Test ongoing moderation and appeals with seeded cases. [Source 14](https://support.google.com/googleplay/android-developer/answer/9876937?hl=en)

#### Data and access

Publish a public privacy policy on the web and in the app. Test app and web deletion. Reconcile Data safety with all SDKs. Provide reusable reviewer credentials with sample rooms and chats, independent of a live phone code. [Source 15](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) [Source 16](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) [Source 17](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) [Source 18](https://support.google.com/googleplay/android-developer/answer/15748846?hl=en)

#### Release

Declare target audience, ads and content rating accurately. Check the required target API, submit a signed Android App Bundle and configure Play App Signing. Test purchases and refunds if enabled. Monitor crashes and reports before widening access. [Source 9](https://support.google.com/googleplay/android-developer/answer/9858738?hl=en) [Source 19](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en) [Source 20](https://support.google.com/googleplay/android-developer/answer/16561298?hl=en) [Source 21](https://developer.android.com/guide/app-bundle) [Source 22](https://developer.android.com/studio/publish/app-signing)

### iOS and the App Store

#### Build and distribution

Provision a Mac or macOS CI runner with Xcode at M0. Run the iOS simulator build from the first change. For distribution, confirm final bundle ID, team, signing, capabilities and App Store Connect record with the owner. Test on real iPhones, then use TestFlight before requesting App Review. See [Flutter’s iOS release guide](https://docs.flutter.dev/deployment/ios).

#### Account, content and review access

Implement report, block, filtering, timely responses, support contact and in-app account deletion before inviting real users. If social sign-in becomes the primary login, evaluate the equivalent sign-in requirements and exceptions in section 4.8. Provide a functioning review session with fictional homes and active guest links. See [App Review Guidelines, sections 1.2, 2.1 and 4.8](https://developer.apple.com/app-store/review/guidelines/) and [Apple’s account deletion guidance](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion).

#### Apple privacy and billing

Map actual SDKs, collection, sharing and retention to the [App Store privacy disclosures](https://developer.apple.com/app-store/app-privacy-details/). Review purpose strings, privacy manifests, permission denials and tracking rules where applicable. If selling digital access, test StoreKit purchases in the sandbox, restore eligible purchases and reconcile entitlements server-side. Do not double-charge someone who already has access on the same account. Review both store policies for each proposed offer before enabling it.

#### What counts as complete

Keep a separate build, smoke-test and device status for each platform. A release candidate needs both. Branding, privacy disclosures, developer accounts, certificates and public deployment remain under the owner’s control.

> **Draft store listing for both platforms**
>
> Find Rooms & Flatmates  
> Find flatmates across India. Compare routines, house rules and move-in costs.  
> Show the room, total cost, private answers, comparison and visit plan in that order. Only advertise features in the submitted build.

<a id="s20"></a>

## 20  Did the arrangement last?

*Founder scorecard*

Ask both sides independently 30 days after move-in whether the arrangement still works. A respectful early rejection can also save someone a bad year.

| Measure | Definition | Pilot signal |
| --- | --- | --- |
| Useful choice | Share of new active seekers who see three eligible, freshly confirmed rooms within 48 hours. | Aim for 60% or more. |
| First reply | Share of valid introductions that get a human response within 24 hours, including a decline. | Aim for 50% or more. |
| Decision value | Share of finished comparisons where someone identifies a specific issue that changed a question, rule or decision. | Interview at least 10 households. Aim for half. |
| Completed visit | Count unique seeker and vacancy pairs with independent confirmation from both sides. | 12 visits and four agreed moves in the pilot. |
| 30-day outcome | Both sides still satisfied, divided by all confirmed move-ins due for follow-up. Show nonresponses separately. | Read each early case. Never treat silence as success. |
| Safety and revenue | Track urgent cases waiting, losses reported, refunds and contribution by channel. Review every serious incident. | Pause growth if urgent cases are unattended. |

### What to change when the numbers disappoint

Low choice means recruit more suitable rooms. Good choice with few replies means check stale listings or vague requests. Visits without decisions call for better cost or household details. Move-ins followed by surprises mean the questions missed something.

> **First action this week**
>
> Find a Bengaluru household replacing someone. Ask the two people staying and one candidate to complete the next page separately. Watch which answer makes someone say, “Wait, I thought we meant something else.” Build around that moment.

<a id="s21"></a>

## 21  Before we share a flat

*Reusable field sheet*

Make a copy for each person. Answer privately, then compare only what you agree to share. Leave unknowns open and write down who will check them. Use a separate written rental agreement.

- City, area and room type  __________
- Move-in window and minimum stay  __________

- My monthly ceiling  __________
- Cash available for move-in  __________

### What am I actually paying?

- Rent + maintenance + shared bills  __________
- Deposit, current holder and return terms  __________

- Furniture, brokerage and setup  __________
- Total due, payee and date  __________

### What happens on an ordinary weeknight?

- When must the kitchen be clear?  __________
- How do we handle overnight guests?  __________

- Quiet hours and late calls  __________
- What if the cleaner cancels?  __________

- What happens if one person leaves early?  __________
- Pets, smoke or other firm boundaries  __________

### What do we still need to check?

- Owner approval, notice and deductions  __________
- Water, power, locks and pending repairs  __________

- One rule we agree on  __________
- One open question, owner and deadline  __________

- Next step together  __________
- My private decision and reason  __________

<a id="s22"></a>

## 22  One account, any destination

*India rollout*

Someone in Kochi may be comparing jobs in Hyderabad and Chennai. Let them save both searches, receive separate alerts and switch cities without changing their profile.

### What the user can do from the first release

| Service | Anywhere in India | Bengaluru team |
| --- | --- | --- |
| Find a flatmate | Search, post a room, connect by mutual consent and share a private comparison link. | Recruit residents, check stale listings and run local partnerships. |
| Trust and support | Offer phone checks, resident confirmation, reporting, blocking and central moderation. | Pilot scheduled room walkthroughs. Show availability by service area. |
| Pricing | Keep core tools free. Offer a search pass only where a person has enough current options. | Test paid listing assistance only when a reviewer can fulfil the booking. |

### Design for people moving across states

#### Location

Ask where the user wants to live. Accept city, locality or PIN code and show the state for similar place names. Support common aliases, such as Bengaluru and Bangalore. Never require GPS for a search.

#### Language

Let users choose the interface and chat languages independently. Start with a localisation-ready interface, test English, Hindi and Kannada first and add languages using demand and support capacity. Preserve original terms next to translations.

#### Local variation

Make deposits, notice periods, brokerage and utility arrangements editable. Do not assume an 11-month term or a uniform deposit. Have local terms reviewed before offering any state-specific legal templates.

> **When to add the next team**
>
> Compare fresh vacancies, active searches, confirmed visits, service requests and support capacity by city. Test a local partnership where demand is strongest. Continue to accept listings and support reports everywhere.

<a id="s23"></a>

## 23  Which name would you share?

*Naming shortlist*

Try each name in a real message. “I found a room on ___.” “Send me your ___ link.” A good candidate should be easy to say, remember and type after hearing it once.

| Candidate | Why it could work | A line to test |
| --- | --- | --- |
| BothIn | Captures mutual choice. Add “Rooms & Flatmates” in the store so the purpose is clear. | “You like the room. Are you both in?” |
| Jamega | A conversational choice for Hinglish ads. Test recall with people who do not speak Hindi. | “Rent set. Deposit set. Par saath mein jamega?” |
| FlatKind | Connects housing with personal fit. Easy to explain in a search result. | “Find your kind of flatmate.” |
| SameSink | A playful reminder of the everyday mess that comes with sharing a flat. | “Same sink. Same standards?” |
| EkChhat | A warm name for an entire household. Test alternate spellings by ear. | “Three routines. One roof.” |
| RoomRaag | Brings daily rhythm into the name. Check whether people mistake it for a music app. | “Find people who live at your pace.” |
| GharGang | A social option for friends and students looking for a place together. | “Find the gang. Then find the flat.” |
| RoomRaazi | Puts every resident’s agreement at the centre. Try it with both seekers and hosts. | “One room. Everyone gets a say.” |

### Test before buying the domain

Show the same room card under three names in random order to renters in different language groups. Ask what each app does. The next day, ask which name they remember and how they would type it into Google Play or the App Store.

> **Shortlist, pending clearance**
>
> Try BothIn, Jamega and FlatKind first. A preliminary web search cannot confirm ownership or availability. Check Indian trademarks, spelling variants, app stores, domains and social handles before choosing a name.

<a id="s24"></a>

## 24  Sources and notes

Competitor features come from public descriptions. Pricing, costs and pilot targets are assumptions pending real sales and field trials. Sources 9 through 20 are Google Play Console Help articles.

1. [Magicbricks Research](https://property.magicbricks.com/microsite/research-insights/src/pdf/Rental-Index-Report-JFM26-Updated.pdf#page=11)  
   Rental Index, January to March 2026. Bengaluru locality table on report page 7.
2. [Dwelo on Google Play](https://play.google.com/store/apps/details?id=in.dwelo.app)  
   Bengaluru coverage, profiles, rooms, verification and chat.
3. [FlatBuddie](https://flatbuddie.com/)  
   Swipes, mutual chat, price and location preferences, and group searches.
4. [matchpod.](https://matchpod.in/)  
   Bengaluru lifestyle questionnaire, fit breakdown and discussion prompts.
5. [The Times of India, 6 October 2026](https://timesofindia.indiatimes.com/city/bengaluru/rental-scam-online-property-enquiry-leaves-bengaluru-woman-rs-21-lakh-poorer/articleshow/134747590.cms)  
   Banaswadi complaint involving a visiting pass and repeated payment demands.
6. [Ministry of Home Affairs, I4C](https://mrm-ncrp.mha.gov.in/restoration/)  
   Financial cyber fraud reporting through 1930 and cybercrime.gov.in.
7. [MeitY, Gazette notification G.S.R. 843(E)](https://www.meity.gov.in/static/uploads/2025/11/c56ceae6c383460ca69577428d36828b.pdf#page=2)  
   Phased commencement of the Digital Personal Data Protection Act.
8. [MeitY, Digital Personal Data Protection Rules, 2025](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf#page=24)  
   Final rules, including commencement, notice and safeguards.
9. [Payments](https://support.google.com/googleplay/android-developer/answer/9858738?hl=en)  
   Billing for digital features, exceptions and pricing disclosures.
10. [Get started with Play Console](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en)  
   Account registration, one-time fee and verification.
11. [App testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)  
   Closed testing and production access for newer personal accounts.
12. [Age-restricted content and functionality](https://support.google.com/googleplay/android-developer/answer/16302250?hl=en)  
   When Play Console tools must restrict access by minors.
13. [Child endangerment](https://support.google.com/googleplay/android-developer/answer/9878809?hl=en)  
   Child safety standards and reporting responsibilities for covered categories.
14. [User-generated content](https://support.google.com/googleplay/android-developer/answer/9876937?hl=en)  
   Terms, ongoing moderation, reports and blocking.
15. [User data](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en)  
   Public privacy policy, consent and data handling.
16. [Account deletion](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en)  
   In-app and web paths for account and associated data deletion.
17. [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)  
   Collection and sharing disclosures, including third-party SDKs.
18. [App access for reviewers](https://support.google.com/googleplay/android-developer/answer/15748846?hl=en)  
   Reusable credentials and instructions for gated features.
19. [Prepare your app for review](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)  
   App content, ads, target audience and content rating.
20. [Target API level policy](https://support.google.com/googleplay/android-developer/answer/16561298?hl=en)  
   Check the submission requirement again on release day.
21. [Android Developers, App Bundle](https://developer.android.com/guide/app-bundle)  
   Publishing format for new Google Play apps.
22. [Android Developers, app signing](https://developer.android.com/studio/publish/app-signing)  
   Signing keys, upload keys and Play App Signing.

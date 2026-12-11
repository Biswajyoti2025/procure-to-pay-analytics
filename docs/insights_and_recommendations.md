# Insights and Recommendations

All figures come from the synthetic dataset. Amounts are in INR. 1 crore = 10 million. "Committed spend" excludes Cancelled and Draft POs (see [methodology](methodology.md)). The reference date for overdue calculations is 2026-04-01.

## Headline numbers

| Metric | Value |
|---|---|
| Committed spend | INR 515.2 crore (1,849 of 2,000 POs) |
| Average committed PO | INR 27.9 lakh |
| On-time delivery | 39.4% of 3,500 receipts |
| Total invoiced | INR 555.5 crore |
| Total paid | INR 351.4 crore |
| Outstanding | INR 204.0 crore |
| Paid invoices settled after due date | 67.3% |
| Average days from invoice to final payment | 42.0 |

## 1. Spend

**Spend is spread thinly across vendors and categories.**
- The largest vendor takes about 1.8% of committed spend. The top 10 vendors together take about 15%.
- Category shares range from 6.9% (Cloud and Data Centre) to 11.7% (Telecom and Connectivity). No category dominates.
- Customer Support is the largest department at INR 82.5 crore (16.0%). Administration has no POs at all, which fits its Inactive status.
- Monthly committed spend ranges from INR 34.8 crore (February) to INR 49.5 crore (April), with no clear upward or downward trend over 2025.

**About a third of spend goes to High-risk vendors.** 33 High-risk vendors received INR 166.6 crore (32.3%), almost as much as the 34 Low-risk vendors (INR 179.4 crore, 34.8%). Spend is not tilted towards safer suppliers.

*Recommendation:* with spend this fragmented, consolidating purchases with fewer vendors per category could improve negotiating power. Review whether High-risk vendors that receive large orders are justified, and set a policy cap on spend with High-risk vendors.

## 2. Delivery performance

**Fewer than 4 in 10 deliveries arrive on time (39.4%).** Among vendors with at least 10 receipts, the worst performers deliver on average 4 to 7 days after the required date.

**Some vendors deliver only a fraction of what is ordered.** Among POs that have started receiving goods, the lowest vendor fulfilment is 15.6% of ordered quantity, and several others are below 40%.

*Recommendation:* build a vendor scorecard review (the `vendor_scorecard.csv` file supports this) and tie late or short deliveries to formal vendor reviews. Start with the vendors that combine high spend with low on-time rates.

## 3. Payables

**Outstanding payables are INR 204.0 crore, and all of it is past its due date at the reference date:**

| Invoice status | Invoices | Outstanding |
|---|---|---|
| Unpaid | 500 | INR 138.9 crore |
| Partially Paid | 360 | INR 34.4 crore |
| Disputed | 100 | INR 30.7 crore |

**Payments do not follow agreed terms.** The average time to pay is about 37 to 40 days whether the vendor's terms are 15, 30, 45 or 60 days, and 56% to 63% of payments fall after the due date in every terms group. Paying a 15-day-terms vendor in about 40 days suggests payment timing is not driven by the contract.

*Recommendation:* schedule payments from the due date rather than in batches, prioritise vendors with short terms, and resolve the 100 disputed invoices, which hold INR 30.7 crore.

## 4. Control and data-quality findings

| Finding | Detail |
|---|---|
| Invoices on unapproved or cancelled POs | 254 invoices worth INR 67.9 crore sit on POs that are Draft (63), Pending Approval (103) or Cancelled (88). These should not exist in a controlled process |
| Invoiced amounts exceed received value | In the top 10 gaps, invoices exceed the value of goods received by INR 63 lakh to INR 92 lakh per PO. Paying these without a goods-receipt match would pay for goods not yet delivered |
| PO prices far from the price list | PO unit prices differ greatly from product estimates. For example, ballpoint pens average about 2,100 times their estimated price. In real data this would point to a stale price list or entry errors. Here it is most likely an artefact of the synthetic data |
| Segregation of duties | No PO was approved by the same employee who requested it. This control is working |
| Other integrity checks | No duplicate invoice numbers, no payments above invoice amounts, and every `line_total` equals quantity x price |

*Recommendation:* enforce a three-way match (PO, goods receipt, invoice) before payment, block invoices against POs that are not approved, and refresh the price list.

## 5. Suggested next steps

1. Investigate the 254 invoices on unapproved POs and confirm whether any were paid.
2. Add a monthly vendor scorecard review (spend, on-time %, fulfilment %, payment status).
3. Define a payment run schedule linked to due dates.
4. Repeat the analysis on real data and with several years of history to test whether these patterns hold.

## 6. Limitations

See [methodology](methodology.md#6-limitations). The main caveats are synthetic data, a single year of POs, a broad definition of committed spend and a chosen reference date.

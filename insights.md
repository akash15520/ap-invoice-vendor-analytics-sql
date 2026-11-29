# Insights

Fill in each section after running the query in SSMS. Replace the text in [brackets] with your own numbers and screenshots. Keep each "So what?" to one or two sentences a finance manager can act on.

Save screenshots in a folder named `screenshots/` and link them like this: `![Query 01](screenshots/01.png)`

---

## 01. Spend by vendor
**Question:** Who takes most of our spend?

![Query 01](screenshots/01.png)

**What I found:** [Top N vendors account for X% of total spend.]

**So what?** [Which vendors to negotiate with first.]

---

## 02. Invoice aging
**Question:** How much is overdue and for how long?

![Query 02](screenshots/02.png)

**What I found:** [X% of outstanding money is 90+ days overdue, across N invoices.]

**So what?** [Which vendors to chase, and what the delay may signal.]

---

## 03. Duplicate invoices
**Question:** Which invoices were entered twice?

![Query 03](screenshots/03.png)

**What I found:** [N duplicates worth Rs X, of which Rs Y is already paid.]

**So what?** [Block the open ones, recover the paid ones.]

---

## 04. Late payments
**Question:** Which vendors do we pay late?

![Query 04](screenshots/04.png)

**What I found:** [X% of invoices were paid late. The worst vendor is ... at Y%.]

**So what?** [Process problem or vendor-specific problem?]

---

## 05. Monthly spend variance
**Question:** Which months swing sharply?

![Query 05](screenshots/05.png)

**What I found:** [Months flagged as Investigate, and the size of the swing.]

**So what?** [What would need explaining before month-end close.]

---

## 06. Top 3 vendors per category
**Question:** Who are the biggest vendors in each category?

![Query 06](screenshots/06.png)

**What I found:** [Which category is most concentrated.]

**So what?** [Where vendor consolidation could help.]

---

## 07. Missed early-payment discounts
**Question:** How much discount did we leave on the table?

![Query 07](screenshots/07.png)

**What I found:** [N invoices were paid inside the window but with no discount, worth Rs X.]

**So what?** [A fix in the payment process that would capture this.]

---

## 08. Running total and trend
**Question:** How is spend building through the year?

![Query 08](screenshots/08.png)

**What I found:** [YTD spend, and the direction of the 3-month average.]

**So what?** [How this would be compared with budget.]

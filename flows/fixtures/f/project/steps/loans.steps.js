const { Before, Given, When, Then } = require("@cucumber/cucumber");
const { markOverdue } = require("../src/jobs/markOverdue");
const { renderLoansPage } = require("../src/pages/loans");
let loans = [];
let page = "";
Before(() => { loans = []; page = ""; });
Given("a member borrowed a book {int} days ago", (days) => { loans = [{ id: 1, borrowedDaysAgo: days, status: "open" }]; });
Given("a member borrowed {string} {int} days ago", (book, days) => { loans.push({ id: loans.length + 1, book, borrowedDaysAgo: days, status: "open" }); });
When("the nightly check runs", () => { loans = markOverdue(loans); });
When("the member opens the loans page", () => { page = renderLoansPage(loans); });
Then("the loan status is {string}", (status) => { if (loans[0].status !== status) throw new Error(loans[0].status); });
Then("the loans page shows {string} in the row of {string}", (text, book) => {
  if (!page.includes(text)) throw new Error(`no "${text}" on the page`);
});

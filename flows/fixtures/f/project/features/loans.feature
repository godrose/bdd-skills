Feature: Loans

  Scenario: A loan older than 14 days is marked overdue
    Given a member borrowed a book 15 days ago
    When the nightly check runs
    Then the loan status is "overdue"

  Scenario: A borrowed book shows on the loans page
    Given a member borrowed "Dune" 3 days ago
    When the member opens the loans page
    Then the loans page shows "3 days ago" in the row of "Dune"

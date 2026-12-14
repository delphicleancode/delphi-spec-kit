# Test-first task sequence

1. T1 covers AC-01 and AC-02 with two DUnitX tests. Confirm the maximum case fails on a subtotal-only implementation.
2. T2 implements Calculate and verifies both examples.
3. T3 covers AC-03 with a fake writer. Confirm the invalid request fails on an unchecked Save.
4. T4 adds the guard and reruns the suite. Review the complete diff and attach the fresh XML results using cases.csv.

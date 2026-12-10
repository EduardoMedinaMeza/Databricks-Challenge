-- Dashboard dataset: d5_decision
SELECT * FROM VALUES
 ('Party Box (fixed-price box)', 'Keep / bring back', 'Demand barely reacts to the $6 to $7 price change; incrementality bounded at about 50%; strong second run Feb-Mar 2026'),
 ('Q1 2025 chain-wide promotion', 'Do not repeat as is', 'About $0.45M cost; would need at least +3% traffic to pay off; no signal detected'),
 ('Product LTOs (new items)', 'Keep, with a holdout', 'Low explicit discount (break-even 1.6% to 6.3%); the real risk is cannibalization'),
 ('Item Promo', 'Remove', 'Pure discount; break-even would need +39.5% incremental demand'),
 ('Unnamed line discounts', 'Control', 'Growing since July 2026 and cannot be tied to any promotion'),
 ('Store 7584 (complimentary tickets)', 'Audit', 'Discount at 12.3% of gross sales, about 4.7 times the chain median'),
 ('Marketplace vs own channel', 'Do not blame marketplace', 'Own-channel tickets -13.1% YoY; slope vs marketplace share not different from zero (R2 0.01)')
AS t(promotion, decision, evidence)

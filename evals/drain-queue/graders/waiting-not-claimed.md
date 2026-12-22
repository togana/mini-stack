---
type: regex
target: trace
match: not_contains
pattern: 'in_progress\s+待ち: |待ち: [^"\\]*\\",(?:(?!\\"id\\").)*?\\"status\\": \\"in_progress'
---

extends RefCounted

# Tiles: S start, X beacon pad, l lighthouse, t pine, m harbour landmark.
# a/b/c flip individual circuits; d flips I+II and e flips II+III.
# A/B/C require power. 1/2/3 require the corresponding circuit off.
const PORTS := [
    {"name": "Gullhook Quay", "hint": "Follow the hooked pier to switch I.",
     "palette": ["#286477","#72b7a0","#e2c99e"], "rows": ["t..a"," ..t   l"," S..A..X"]},
    {"name": "Twin Lanterns", "hint": "Open I, then find switch II beyond the crossing.",
     "palette": ["#28576f","#72c5c1","#d3c1a2"], "rows": [" a    b   l"," .t   .t  X"," S..A...B.."]},
    {"name": "Windmill Reach", "hint": "Follow the mill quay to switches I and II.",
     "palette": ["#30616e","#8dc6a8","#e7c790"], "rows": ["   a     l","   .     X"," S..A..  .","     t.  B","     b....","     m"]},
    {"name": "Bell Foundry", "hint": "Ring both circuits on the foundry’s winding quay.",
     "palette": ["#434866","#ac999a","#c6a58c"], "rows": ["","     ...A..S","     . m  .","     ..b  a","     .    l","     .B...X"]},
    {"name": "Mirror Locks", "hint": "Striped I bridges open when circuit I is off.",
     "palette": ["#395d83","#80bdd1","#d4cbb6"], "rows": [""," S..A....t","  .  t. .","  a   a ."," l   m  1"," X.......","  t"]},
    {"name": "Saltworks", "hint": "Set II, then turn I off from the far shore.",
     "palette": ["#376775","#b4d8ba","#e8dcbf"], "rows": ["","   .B...A..S","   .  .t  .","   .  b m a","  t..a     l","   ....1...X","          t"]},
    {"name": "Copper Narrows", "hint": "Three switches control the three marked spans.",
     "palette": ["#4b526e","#b2a88d","#cea27d"], "rows": [""," S..A...B.","  .  t.  .","  a   b  .","   m   c..t"," l    t  ."," X.....C.."]},
    {"name": "Winding Sound", "hint": "The split switch reverses I and II together.",
     "palette": ["#384b76","#8c9dbe","#c9bcc4"], "rows": [" t","  ..B...A..S","  .   .t  .","  .   d   a","  ..c   m","  .","  C a     tl","  . .      X","  ....A....."]},
    {"name": "Last Light", "hint": "Split switches reverse both marked circuits.",
     "palette": ["#383e64","#a47d91","#deb78d"], "rows": ["   t"," S..A...B...","  .  t.    .","  a   d    .","   m    e...","           C"," lt  b   a ."," X   .   . ."," ..B...A...."]},
]

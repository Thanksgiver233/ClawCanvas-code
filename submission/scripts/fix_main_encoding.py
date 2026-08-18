import sys
sys.stdout.reconfigure(encoding='utf-8')

path = r'D:\claw-code-main\claw-code-main\rust\crates\rusty-claude-cli\src\main.rs'
data = open(path, 'rb').read()
text = data.decode('utf-8')

# Comprehensive fix mapping based on analysis
# These are corrupted UTF-8 sequences that should be ASCII punctuation
replacements = [
    # Already fixed: 鈥? -> ..., 鈻? -> ·, 堚 -> ·, 枅 -> ·
    ('路', '·'),    # U+8DEF -> U+00B7 (middle dot)
    ('晲', '·'),    # U+6672 -> U+00B7
    ('鈫', '·'),    # U+922B -> U+00B7
    ('愨', '>'),    # U+6128 -> >
    ('馃', '-'),    # U+9983 -> -
    ('鉁', '*'),    # U+9241 -> *
    ('锛', ';'),    # U+951B -> ;
    ('鈼', ' '),    # U+923C -> space
    ('晽', 'o'),    # U+667D -> o
    ('氣', 'e'),    # U+6C23 -> e
    ('暆', 'a'),    # U+6686 -> a
    ('鍒', 'e'),    # U+9352 -> e
    ('斺', 'r'),    # U+65BA -> r
    ('晳', 's'),    # U+6673 -> s
    ('暁', 'd'),    # U+6681 -> d
    ('绱', 'n'),    # U+7EF1 -> n
    ('Н', 'H'),     # U+041D -> H (Cyrillic)
    ('鍧', 'c'),    # U+9367 -> c
    ('楋', 'i'),    # U+694B -> i
    ('搫', 't'),    # U+642B -> t
    ('摑', 'l'),    # U+6451 -> l
    ('鈹', '|'),    # U+9239 -> |
    ('椻', '='),    # U+693B -> =
    ('梊', 'p'),    # U+688A -> p
]

# Also need to handle the grave accent (`) corruption
# Some ` characters got corrupted - check for patterns

total_changes = 0
for corrupted, correct in replacements:
    count = text.count(corrupted)
    if count > 0:
        print(f'Replacing {count} instances of U+{ord(corrupted):04X} ({corrupted!r}) with U+{ord(correct):04X} ({correct!r})')
        text = text.replace(corrupted, correct)
        total_changes += count

print(f'Total replacements: {total_changes}')

# Write back
with open(path, 'w', encoding='utf-8', newline='\n') as f:
    f.write(text)

# Verify
data2 = open(path, 'rb').read()
text2 = data2.decode('utf-8')
remaining = sum(1 for c in text2 if ord(c) > 127)
print(f'Remaining non-ASCII chars: {remaining}')

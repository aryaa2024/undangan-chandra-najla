import re

input_path = r"c:\Users\Axioo\Documents\chandra\index.html"

# Read with UTF-8
with open(input_path, "r", encoding="utf-8") as f:
    content = f.read()

original_len = len(content)

# Fix mojibake (UTF-8 bytes misread as Latin-1/Windows-1252 then re-encoded as UTF-8)
replacements = [
    ("\u00e2\u20ac\u009d", "\u2014"),   # â€" → em dash —
    ("\u00e2\u20ac\u0098", "\u2018"),   # â€˜ → left single quote '
    ("\u00e2\u20ac\u2122", "\u2019"),   # â€™ → right single quote '
    ("\u00e2\u20ac\u0153", "\u201c"),   # â€œ → left double quote "
    ("\u00e2\u20ac\u009c", "\u201c"),   # â€œ variant
    ("\u00e2\u20ac", "\u201d"),         # â€ → right double quote " (must be last of this group)
]

for bad, good in replacements:
    before = content.count(bad)
    content = content.replace(bad, good)
    if before > 0:
        print(f"Replaced {before}x: {repr(bad)} → {repr(good)}")

# Fix theme-color
content = re.sub(r'name="theme-color" content="[^"]*"', 'name="theme-color" content="#fff8f0"', content)

# Remove lines that only contain box-drawing unicode garbage
lines = content.split("\n")
cleaned_lines = []
for line in lines:
    # Remove lines that are purely garbage box-drawing chars (â• and similar)
    stripped = line.strip()
    if stripped and all(ord(c) in (0xe2, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0x9b, 0x9c, 0x9d, 0x9e, 0x9f,
                                    0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8) or c == ' '
                       for c in stripped):
        print(f"Removed garbage line: {repr(line[:60])}")
        continue
    cleaned_lines.append(line)
content = "\n".join(cleaned_lines)

# CSS override to inject
css_override = """
/* FORCE BLACK TEXT - SEMUA TEKS HITAM JELAS */
body, p, div, span, h1, h2, h3, h4, h5, h6,
.sec-ttl, .sec-lbl, .gr-basmallah, .gr-salam, .gr-txt,
.cp-name, .cp-full, .cp-par, .cp-role,
.hist-ttl, .hist-detail, .ev-name, .ev-type, .ev-row-val, .ev-row-lbl,
.cd-num, .cd-lbl, .cd-label,
.cl-names, .cl-msg, .cl-family, .cl-tag,
.cvr-name, .cvr-guest, .cvr-to, .cvr-date, .cvr-event,
.w-nm, .w-mg, .q-txt, .q-src,
.kado-title, .kado-sub, .kado-norek, .kado-atasnama, .kado-note,
.btn-copy, .btn-maps, .btn-send, .btn-open,
.w-item, .wish-wrap {
  color: #111111 !important;
}

/* Khusus yang perlu warna berbeda */
.sec-lbl { color: #2e7d32 !important; }
.gr-basmallah { color: #a85f00 !important; }
.cvr-event, .cvr-to { color: #a85f00 !important; }
.cp-role, .ev-type, .ev-row-lbl { color: #2e7d32 !important; }
.hist-tag, .w-st { color: #2e7d32 !important; }
.w-nm { color: #2e7d32 !important; }
.cd-lbl { color: #555555 !important; }

/* Font lebih besar buat lansia */
body { font-size: 16px !important; line-height: 1.9 !important; }
.sec-ttl { font-size: clamp(1.8rem, 5vw, 2.8rem) !important; }
.cp-name { font-size: clamp(2.2rem, 6vw, 3rem) !important; }
.cp-par { font-size: clamp(0.9rem, 2.5vw, 1rem) !important; }
.hist-ttl { font-size: clamp(1.3rem, 3.5vw, 1.7rem) !important; }
.hist-detail { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.ev-row-val { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; color: #111111 !important; }
.ev-row-lbl { font-size: clamp(0.75rem, 2vw, 0.85rem) !important; }
.ev-name { font-size: clamp(1.6rem, 4.5vw, 2.2rem) !important; }
.cd-num { font-size: clamp(2.2rem, 7vw, 3.5rem) !important; }
.gr-txt { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.gr-salam { font-size: clamp(1.1rem, 3vw, 1.4rem) !important; }
.cl-msg { font-size: clamp(1rem, 2.8vw, 1.2rem) !important; }
.cl-family { font-size: clamp(1rem, 2.5vw, 1.1rem) !important; }
.cl-names { font-size: clamp(3rem, 9vw, 5.5rem) !important; }
.cvr-name { font-size: clamp(3rem, 10vw, 5.5rem) !important; }
.cvr-guest { font-size: clamp(1.1rem, 3vw, 1.4rem) !important; }
.cvr-date { font-size: clamp(0.8rem, 2.2vw, 1rem) !important; }
.btn-open { font-size: clamp(0.8rem, 2.2vw, 1rem) !important; letter-spacing: 0.2em !important; }
.kado-title { font-size: clamp(1.6rem, 4vw, 2.2rem) !important; }
.kado-norek { font-size: clamp(1.5rem, 4vw, 2rem) !important; }
.kado-atasnama { font-size: clamp(1rem, 2.5vw, 1.2rem) !important; }
.w-mg { font-size: clamp(1rem, 2.5vw, 1.1rem) !important; }
.w-nm { font-size: clamp(0.95rem, 2.5vw, 1.1rem) !important; }
"""

# Inject CSS before last </style>
if "</style>" in content:
    idx = content.rfind("</style>")
    content = content[:idx] + css_override + "\n</style>" + content[idx+8:]
    print("CSS injected before </style>")
else:
    print("WARNING: </style> not found!")

fixed_len = len(content)
print(f"Original length: {original_len}")
print(f"Fixed length: {fixed_len}")
print(f"Net change: {fixed_len - original_len:+d} chars")

with open(input_path, "w", encoding="utf-8") as f:
    f.write(content)
print("File written successfully with UTF-8 encoding.")

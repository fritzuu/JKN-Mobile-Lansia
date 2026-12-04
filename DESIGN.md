# DESIGN.md — Mobile JKN "Mode Lansia" v3.0 Visual System

## 1. Visual Identity & Aesthetic Philosophy
- **Clean Mobile JKN Familiarity + Senior Ergonomics:** Combines the recognizable Mobile JKN identity (sky-blue wave hero banner, smiling senior family illustration, featured blue JKN card, pastel quick-action tiles, and crisp 4-tab bottom navigation) with W3C WAI-AGE & WCAG AAA readability.
- **No Confusing Walls of Text:** Replaces heavy dark-bordered monochrome text boxes with **Pictorial Hierarchy**: every primary function has a dedicated pastel surface (`#DCFCE7`, `#EDE9FE`, `#FEF3C7`, `#D1FAE5`), high-contrast icon badge, 2–4 word bold title (`#0F172A`), concise 1-line subtitle (`#334155`), and explicit chevron affordance (`>`).

## 2. Color Tokens (High-Contrast Blue Wave & Pastel Surface System)
| Role | Hex | Usage & Contrast |
| --- | --- | --- |
| Showcase Backdrop | `#E6EEF8` | Desktop comparison shell around mobile frames |
| App Canvas | `#F2F6FC` | Soft glare-reduced off-white phone surface |
| Card Surface | `#FFFFFF` | Elevated cards with `border-[#CBD5E1]` or `#94A3B8` |
| JKN Brand Blue | `#0A56B3` → `#0284C7` | Hero wave accent, Featured Digital JKN Card, active controls (white text ≥ 7:1 on `#0A56B3`) |
| Primary Ink | `#0F172A` | Headings & card titles (`~17:1` contrast on `#FFFFFF` / `#F2F6FC`) |
| Secondary Ink | `#334155` | Subtitles & metadata (`~9:1` contrast, `≥ 15px`) |
| Pastel — Faskes | `#DCFCE7` / `#047857` | Cari Fasilitas Kesehatan tile |
| Pastel — Info & Obat | `#EDE9FE` / `#6D28D9` | Informasi Peserta & Pengingat Obat tile |
| Pastel — Riwayat | `#FEF3C7` / `#B45309` | Riwayat Pelayanan tile |
| Pastel — Bantuan | `#D1FAE5` / `#03543F` | Bantuan & Pengaduan tile |
| Safe Medical Green | `#03543F` | Active KIS badge, check-in confirmation, medication checked |
| Emergency Crimson | `#B91C1C` | SOS 119 badge, notification counter badge, destructive confirmation |

## 3. Typography & Layout Rules
- **Font:** `"Atkinson Hyperlegible Next", "Plus Jakarta Sans", system-ui, sans-serif` with `tabular-nums` for BPJS card numbers, queue numbers, and phone numbers.
- **Dynamic Type Scaling:** Pill toggle **`Mode Lansia >`** toggles seamlessly between `Besar` (`16–18px` body) and `Ekstra` (`19–22px` body), alongside `Panduan Suara` and `Umpan Balik Taktil`.
- **Touch Targets:** Minimum button height `56px` (`min-h-[56px]`), Hero/CTA `64px+`, 2x2 grid cards `min-h-[112px]` with `12px` spacing (`gap-3`).

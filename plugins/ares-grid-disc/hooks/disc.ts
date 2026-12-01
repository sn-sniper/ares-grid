// Identity disc drawn with half blocks: each cell holds two vertical pixels,
// which makes pixels square on a ~1:2 terminal cell, so circles stay round.
// Pure, so it can be previewed outside Claude Code with plain node.

export const DISC_PX = 10
export const REZ_FRAMES = 12

export const ARES = '#ff0000'
export const INNER = '#5a5a5a'

export type Span = { text: string; color?: string; backgroundColor?: string }

type Pixel = string | null

function pixel(x: number, y: number, reveal: number): Pixel {
  const c = (DISC_PX - 1) / 2
  const r = Math.hypot(x - c, y - c) / (DISC_PX / 2)
  // Rez in from the rim toward the dot.
  if (r < 1 - reveal) return null
  if (r >= 0.78 && r <= 1.0) return ARES
  if (r >= 0.42 && r <= 0.6) return INNER
  if (r < 0.2) return ARES
  return null
}

function cell(top: Pixel, bottom: Pixel): Span {
  if (top === null && bottom === null) return { text: ' ' }
  if (top === bottom) return { text: '█', color: top ?? undefined }
  if (bottom === null) return { text: '▀', color: top ?? undefined }
  if (top === null) return { text: '▄', color: bottom }
  return { text: '▀', color: top, backgroundColor: bottom }
}

export function discRows(frame: number): Span[][] {
  const reveal = Math.min(frame / REZ_FRAMES, 1) * 1.05
  const rows: Span[][] = []
  for (let y = 0; y < DISC_PX; y += 2) {
    const spans: Span[] = []
    for (let x = 0; x < DISC_PX; x++) {
      const next = cell(pixel(x, y, reveal), pixel(x, y + 1, reveal))
      const last = spans[spans.length - 1]
      if (last && last.color === next.color && last.backgroundColor === next.backgroundColor) {
        last.text += next.text
      } else {
        spans.push(next)
      }
    }
    rows.push(spans)
  }
  return rows
}

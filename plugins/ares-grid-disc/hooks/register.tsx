import { atom, read, update } from 'claude-code'
import type { Register, Timer } from 'claude-code'

import { ARES, REZ_FRAMES, discRows } from './disc'

const FRAME_MS = 60
const CYAN = '#19e6ff'

const frame = atom({ plugin: 'ares-grid-disc', key: 'frame' } as const, REZ_FRAMES)

export const register: Register = on => {
  let spinner: Timer | undefined

  on('session.start', async ($, e, next) => {
    spinner?.cancel()
    await update($, frame, () => 0)
    spinner = $.clock.every(FRAME_MS, async () => {
      const at = await read($, frame)
      if (at >= REZ_FRAMES) {
        spinner?.cancel()
        return
      }
      await update($, frame, n => n + 1)
    })

    return next(e)
  })

  on('ui.render', { component: 'Welcome' }, async ($, e) => {
    const { Box, Text } = $.ui.resolve(e)
    const at = e.props.isLive ? await read($, frame) : REZ_FRAMES
    const { version, model, plan, cwd, agent } = e.props

    return (
      <Box flexDirection="row" alignItems="center" marginY={1}>
        <Box flexDirection="column">
          {discRows(at).map(row => (
            <Text>
              {row.map(span => (
                <Text color={span.color} backgroundColor={span.backgroundColor}>
                  {span.text}
                </Text>
              ))}
            </Text>
          ))}
        </Box>
        <Box flexDirection="column" marginLeft={3}>
          <Text color={ARES} weight="bold">
            A R E S  //  C L A U D E   C O D E
          </Text>
          <Text dimColor>v{version}</Text>
          <Text color={CYAN}>{model}</Text>
          {plan !== '' && <Text dimColor>{plan}</Text>}
          {agent !== null && <Text color={ARES}>program: {agent}</Text>}
          {cwd !== '' && <Text dimColor wrap="truncate-start">{cwd}</Text>}
        </Box>
      </Box>
    )
  })
}

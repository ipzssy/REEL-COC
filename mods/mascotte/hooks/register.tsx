import { atom, read, update } from 'claude-code'
import type { Register } from 'claude-code'

import type { Fenetre } from '../types'

const fenetres = atom({ plugin: 'mascotte', key: 'fenetres' } as const, null as Fenetre[] | null)
const masque = atom({ plugin: 'mascotte', key: 'masque' } as const, false)

const NOMS: Record<string, string> = { five_hour: '5h', seven_day: 'Semaine' }

const barre = (p: number) => {
  const n = Math.max(0, Math.min(10, Math.round(p / 10)))
  return '▰'.repeat(n) + '▱'.repeat(10 - n)
}

const reste = (iso: string | undefined, now: number) => {
  if (!iso) return ''
  const min = Math.max(0, Math.round((Date.parse(iso) - now) / 60000))
  if (min >= 1440) return ` · reset ${Math.floor(min / 1440)}j${Math.floor((min % 1440) / 60)}h`
  if (min >= 60) return ` · reset ${Math.floor(min / 60)}h${String(min % 60).padStart(2, '0')}`
  return ` · reset ${min}min`
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const u = await $.session.usage()
    if (u.rateLimits.length > 0) await update($, fenetres, () => u.rateLimits)
    return next(e)
  })

  on('session.measure', async ($, e, next) => {
    if (e.rateLimits.length > 0) await update($, fenetres, () => e.rateLimits)
    return next(e)
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (e.props.hasSurvey || (await read($, masque))) return next(e)
    const liste = await read($, fenetres)
    const now = await $.clock.now()
    const { Box, Button, Text } = $.ui.resolve(e)

    return (
      <Box>
        <Text color="orange">{'(◕‿◕)✦ '}</Text>
        {liste === null ? (
          <Text dimColor>Limite : en attente d'une première réponse </Text>
        ) : (
          liste.map(f => (
            <Text color={f.percentUsed >= 90 ? 'red' : f.percentUsed >= 70 ? 'yellow' : undefined}>
              {`${NOMS[f.kind] ?? f.kind} ${barre(f.percentUsed)} ${f.percentUsed}%${reste(f.resetsAt, now)}   `}
            </Text>
          ))
        )}
        <Button label="Masquer" onPress={() => update($, masque, () => true)} />
      </Box>
    )
  })
}

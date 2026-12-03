import { expect, test } from 'claude-code/testing'

const BAND = {
  plugin: 'mascotte',
  component: 'AbovePrompt',
  props: { hasSurvey: false, isCollapsed: false, isWorking: false, rows: 8 },
} as const

test('le bandeau se dessine sur toutes les surfaces', async ($, on) => {
  on('state.get', (_, e: any) => ({
    value: e.key === 'masque'
      ? { value: false, version: 1 }
      : { value: [{ kind: 'five_hour', percentUsed: 32 }], version: 1 },
  }))
  on('clock.now', () => ({ value: 0 }))

  for (const surface of ['mobile', 'desktop', 'terminal'] as const) {
    const ui = await $.ui.mount({ ...BAND, surface } as any)
    const t = await ui.find({ type: 'Text', text: /5h/ })
    expect(t?.text).toMatch(/32%/)
    await ui.unmount()
  }
})
